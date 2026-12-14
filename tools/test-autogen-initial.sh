#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
script="$root/autogen.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
cd "$work"
cat > seed <<'SEED'
#!/bin/sh
set -eu
[ "$#" = 1 ] && [ "$1" = -i ] || exit 9
[ "${FAIL:-0}" = 0 ] || exit 42
mkdir -p doc src tests tune tools/bench
for i in configure aclocal.m4 config.guess config.sub ltmain.sh \
    Makefile.in doc/Makefile.in src/Makefile.in tests/Makefile.in \
    tune/Makefile.in tools/bench/Makefile.in; do
    [ "$i" = "${OMIT:-}" ] || printf '# generated\n' > "$i"
done
[ "${NOEXEC:-0}" = 1 ] || chmod +x configure
SEED
chmod +x seed
export AUTORECONF="$work/seed"
if FAIL=1 sh "$script" --initial; then exit 1; else [ "$?" = 42 ]; fi
if OMIT=src/Makefile.in sh "$script" --initial; then exit 1; fi
rm -f configure
if NOEXEC=1 sh "$script" --initial; then exit 1; fi
printf 'tracked documentation\n' > INSTALL
sh "$script" --initial
[ "$(cat INSTALL)" = 'tracked documentation' ]
printf 'MPFR initial generation regression passed\n'
