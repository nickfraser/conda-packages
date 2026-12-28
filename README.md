# Conda Overlay Recipes

This repository contains custom conda recipes that augment `conda-forge` with packages that are missing there or that we want to maintain ourselves.

Current scope:

- target platform: `linux-64`
- focus: building and validating packages locally first
- publishing/indexing/uploading: handled separately later

## Layout

Each recipe lives under `recipes/<package>/`.

Examples:

- `recipes/ctop/`
- `recipes/git-credential-gopass/`
- `recipes/herdr/`
- `recipes/opencode/`
- `recipes/screen/`
- `recipes/tuxedo/`
- `recipes/tuxedo-hooks/`

Typical files:

- `meta.yaml`: package metadata, source, dependencies, tests
- `build.sh`: Linux build/install script

## Build Environment Setup

Install Miniforge first if you do not already have a conda distribution available:

- Miniforge releases and install instructions: <https://github.com/conda-forge/miniforge>

After Miniforge is installed, create a dedicated build environment and install `conda-build` there:

```bash
conda create -n cb -c conda-forge conda-build
conda activate cb
```

All build and installation commands below assume this build environment is active.

## Local Build Workflow

Build a recipe from the repository root with:

```bash
conda-build -c conda-forge -m conda_build_config.yaml recipes/<package>
```

An optional helper script creates a dedicated per-recipe build environment and writes
successful artifacts under `build/`. It applies the repository's build configuration automatically:

```bash
./utils/build-recipe.sh herdr
./utils/build-recipe.sh herdr --delete-env
```

Pass `-c conda-forge` explicitly when building. Some recipes need build dependencies such as `go`, and `conda-build` does not always inherit the channel configuration you used when creating the `cb` environment.

Examples:

```bash
conda-build -c conda-forge -m conda_build_config.yaml recipes/ctop
conda-build -c conda-forge -m conda_build_config.yaml recipes/disktui
conda-build -c conda-forge -m conda_build_config.yaml recipes/git-credential-gopass
conda-build -c conda-forge -m conda_build_config.yaml recipes/herdr
conda-build -c conda-forge -m conda_build_config.yaml recipes/nix
conda-build -c conda-forge -m conda_build_config.yaml recipes/opencode
conda-build --override-channels -c "file://$PWD/build" -c conda-forge \
  -m conda_build_config.yaml --output-folder build recipes/nix-home-bootstrap
conda-build -c conda-forge -m conda_build_config.yaml recipes/screen
conda-build -c conda-forge -m conda_build_config.yaml recipes/tuxedo
conda-build -c conda-forge -m conda_build_config.yaml recipes/tuxedo-hooks
```

The `tuxedo-hooks` tests read the user's configuration from
`${XDG_CONFIG_HOME:-$HOME/.config}/tuxedo-hooks/config.toml`. If that configuration
contains hooks that depend on local tools, isolate it during builds:

```bash
mkdir -p "$PWD/test-home"
XDG_CONFIG_HOME="$PWD/test-home" \
  ./utils/build-recipe.sh tuxedo-hooks 2>&1 | tee tuxedo-hooks.log
```

Use an exported or inline environment variable as shown above; assigning
`XDG_CONFIG_HOME=./test-home` without exporting it will not pass the setting to
the build process.

If a recipe ever needs to consume another package you already built locally, add `--use-local`:

```bash
conda-build --use-local -c conda-forge -m conda_build_config.yaml recipes/<package>
```

`conda-build` writes the resulting package to your local build cache, typically under a path like:

```text
$CONDA_PREFIX/envs/<build-env>/conda-bld/linux-64/
```

or, for a Miniforge-style install:

```text
~/miniforge3/envs/<build-env>/conda-bld/linux-64/
```

In this repository's current setup, built packages have been written under paths like:

```text
~/.local/miniforge3/envs/cb/conda-bld/linux-64/
```

## Installing Built Packages

Install built packages from the local `conda-bld` directory as a channel so that conda can resolve runtime dependencies correctly:

```bash
conda create -n test-env \
  -c "file://$CONDA_PREFIX/conda-bld" \
  -c conda-forge \
  --override-channels \
  screen
```

You can also install into an existing environment:

```bash
conda install -n my-env \
  -c "file://$CONDA_PREFIX/conda-bld" \
  -c conda-forge \
  --override-channels \
  screen
```

These examples assume the `cb` build environment is active, so `CONDA_PREFIX` points at that environment. If your build environment or Miniforge installation lives somewhere else, replace the channel path with the actual location of its `conda-bld` directory.

Avoid installing a built package by pointing `conda install` directly at the `.tar.bz2` artifact. Installing from the local channel is more reliable because it allows conda to solve and install the package's dependencies.

After installation, run a quick smoke test for the package you built when appropriate.

## Current Packages

- `ctop`: Top-like interface for container metrics
- `disktui`: Terminal-based disk management utility
- `git-credential-gopass`: Git credential helper backed by `gopass`
- `herdr`: Terminal workspace manager for AI coding agents; current recipe builds from source with Rust and Zig
- `opencode`: Open source AI coding agent; current package builds the CLI from source with Bun and installs the generated JSON schema
- `chawan`: Text-mode web browser; current package includes `cha` and the required runtime helper tree, but omits `mancha` and man pages for now
- `nix`: Static Nix 2.36.1 release binary with the standard command-name aliases, for `linux-64`
- `nix-home-bootstrap`: Meta-package pinning Nix and the helper tools used by `nix-home` helper releases
- `screen`: GNU Screen terminal multiplexer; current package installs the runtime binary and encoding data, but omits man and info docs
- `tex-lint`: Semantic source wrapping for LaTeX using `latexindent`; runtime dependencies are user-managed
- `tuxedo`: Fast, keyboard-driven terminal UI for `todo.txt`
- `tuxedo-hooks`: Keyboard-driven terminal UI and CLI for `todo.txt` with post-mutation hooks

## Notes

- `conda-forge` should remain the primary dependency source.
- These recipes are intended to be small and pragmatic.
- `herdr` currently builds from source, but the recipe does not yet vendor Cargo crates or the Zig dependency cache used by `libghostty-vt`, so network access is still required during build.
- `opencode` currently builds from source with vendored `node_modules` and a pinned `models.dev` API snapshot, so the conda recipe itself does not fetch npm dependencies during the build.
- `opencode` still requires a separate dependency-refresh step when upstream changes: the vendored `node_modules` source artifact must be regenerated from the pinned lockfile before bumping the recipe.
- `opencode` runtime dependencies are pinned to the Bun-linked shared library ABI used by the built binary, so avoid casually widening those version ranges without re-testing the package in a clean env.
- Runtime integration for some packages may still depend on tools outside conda. For example, `git-credential-gopass` still requires a working `gopass` setup.
- `tex-lint` declares no runtime dependencies and uses `perl` from `PATH`. After installation, run `tex-lint --doctor` to check Perl (5.32 or newer), the `latexindent` Perl-script distribution, and its Perl modules. Select a backend explicitly with `tex-lint --doctor --latexindent /path/to/latexindent.pl` if needed.
- `screen` currently builds and passes detached-session smoke tests without packaging setuid installation bits.
- `screen` intentionally skips upstream doc installation, so `man screen` and `info screen` are not provided by this package.
- Native Linux builds target conda-forge's GLIBC 2.17 baseline through `conda_build_config.yaml` and `{{ stdlib('c') }}`. Repackaged binaries declare their inspected minimum GLIBC version explicitly. Verify both the package metadata and ELF symbol versions after a build.

## Future Work

- add `linux-aarch64` builds
- publish packages to a private/self-hosted channel
- upstream suitable recipes to `conda-forge`
