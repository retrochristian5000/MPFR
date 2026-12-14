#!/bin/sh

# Bootstrap a Git export without replacing tracked documentation.
if [ "${1-}" = --initial ]; then
  "${AUTORECONF:-autoreconf}" -i || exit $?
  for i in configure aclocal.m4 config.guess config.sub ltmain.sh \
      Makefile.in doc/Makefile.in src/Makefile.in tests/Makefile.in \
      tune/Makefile.in tools/bench/Makefile.in; do
    if [ ! -s "$i" ]; then
      echo "$0: missing generated file: $i" >&2
      exit 1
    fi
  done
  if [ ! -x configure ]; then
    echo "$0: generated configure is not executable" >&2
    exit 1
  fi
  exit 0
fi

# "autoreconf -f" will clobber some of our files with generic ones if we
# don't move them out of the way (see $files below).

# EXIT and signals that correspond to SIGHUP, SIGINT, SIGQUIT and SIGTERM.
signals="0 1 2 3 15"

# We do not want the generic INSTALL file (which is added by -f due to
# "AUTOMAKE_OPTIONS = gnu" in Makefile.am). And doc/texinfo.tex is in
# the repository because the one provided by the system may be obsolete
# or have regressions; we need to control it in order to make sure that
# the MPFR manual generated in various formats is OK.
files="INSTALL doc/texinfo.tex"

cleanup()
{
  trap '' $signals
  for i in $files
  do
    if [ -f "$i.$$.tmp" ]; then
      echo "$0: restoring the $i file" >&2
      mv -f "$i.$$.tmp" "$i"
    fi
  done
}

for i in $files; do rm -f -- "$i.$$.tmp"; done
trap cleanup $signals
for i in $files; do mv -f -- "$i" "$i.$$.tmp"; done

autoreconf -v -f -i --warnings=all,error
status=$?

rm -rf autom4te.cache

exit $status
