#!/usr/bin/env bash
set -euxo pipefail

perl -0pi -e "s@int   AddXChars \(char \*, int, char \*\);\n@int   AddXChars (char *, int, char *);\nstatic inline int xatoi (const char *str)\n{\n\tint sign, value;\n\n\twhile (*str == ' ' || ((unsigned char)*str >= 9 && (unsigned char)*str <= 13))\n\t\tstr++;\n\tsign = 1;\n\tif (*str == '-' || *str == '+')\n\t\tsign = *str++ == '-' ? -1 : 1;\n\tvalue = 0;\n\twhile (*str >= '0' && *str <= '9') {\n\t\tvalue = value * 10 + (*str - '0');\n\t\tstr++;\n\t}\n\treturn sign < 0 ? -value : value;\n}\nstatic inline size_t strlcpy (char *dst, const char *src, size_t size)\n{\n\tsize_t len = 0, i;\n\n\twhile (src[len])\n\t\tlen++;\n\tif (size) {\n\t\tfor (i = 0; i < len && i < size - 1; i++)\n\t\t\tdst[i] = src[i];\n\t\tdst[i] = 0;\n\t}\n\treturn len;\n}\nstatic inline size_t strlcat (char *dst, const char *src, size_t size)\n{\n\tsize_t dlen = 0, slen = 0, i;\n\n\twhile (dst[dlen] && dlen < size)\n\t\tdlen++;\n\twhile (src[slen])\n\t\tslen++;\n\tif (dlen == size)\n\t\treturn size + slen;\n\tfor (i = 0; slen && i < slen && dlen + i < size - 1; i++)\n\t\tdst[dlen + i] = src[i];\n\tdst[dlen + i] = 0;\n\treturn dlen + slen;\n}\nstatic inline void explicit_bzero (void *ptr, size_t len)\n{\n\tvolatile unsigned char *p = (volatile unsigned char *)ptr;\n\n\twhile (len--)\n\t\t*p++ = 0;\n}\n@" misc.h

perl -0pi -e 's/\batoi\(/xatoi(/g' ansi.c attacher.c fileio.c process.c screen.c socket.c termcap.c tty.c

./configure \
  --prefix="${PREFIX}" \
  --disable-pam \
  --disable-utmp \
  --disable-telnet

make -j"${CPU_COUNT}"

install -d "${PREFIX}/bin" "${PREFIX}/share/screen/utf8encodings"
install -m 755 "screen" "${PREFIX}/bin/screen-${PKG_VERSION}"
ln -s "screen-${PKG_VERSION}" "${PREFIX}/bin/screen"
install -m 644 utf8encodings/?? "${PREFIX}/share/screen/utf8encodings/"
