#!/bin/bash
# run-tests.sh : the tests of Scheme+ for CHICKEN
# each tests/<name>+.scm (Scheme+) is converted by curly-infix2prefix4chicken (sweet-infix2prefix4chicken for the files
# <name>-sweet+.scm , written in sweet-expressions) , then run by csi (default) or compiled by csc and run (--compiled :
# the default optimizations of csc ; --O3 , --O5 : csc -O3 , csc -O5 , the -O5 of the examples , with -block) ;
# the failed checks are printed (tests/rackunit.scm) , then the counts of each test. Then the test suite of the
# sweet-expression reader (run-sweet-testsuite.scm , by csi) when all the tests are run.
# The libraries must be built before (make in the directory of Scheme+ for CHICKEN).
# Usage : tests/run-tests.sh [--compiled | --O3 | --O5] [name ...]   (default : all the tests)
R=$(cd "$(dirname "$0")/.." && pwd)
export CHICKEN_REPOSITORY_PATH=$R/lib:$(chicken-install -repository)
compiled=no
csc_options=
case "$1" in
  --compiled) compiled=yes; shift ;;
  --O3) compiled=yes; csc_options=-O3; shift ;;
  --O5) compiled=yes; csc_options=-O5; shift ;;
esac
OUT=$(mktemp -d)
# the library (tests rackunit) , compiled in lib/ when its source is newer
if [ ! -f $R/lib/tests.rackunit.so ] || [ $R/tests/rackunit.scm -nt $R/lib/tests.rackunit.so ]; then
  (cd $R/lib && csc -s -J ../tests/rackunit.scm -o tests.rackunit.so) || exit 1
fi
names="$*"
all=no
[ -z "$names" ] && all=yes && names=$(cd $R/tests && ls *+.scm | sed 's/+\.scm$//')
status=0
for n in $names; do
  case $n in *-sweet) parser=sweet-infix2prefix4chicken ;; *) parser=curly-infix2prefix4chicken ;; esac
  if ! $R/$parser $R/tests/$n+.scm > $OUT/$n.scm 2> $OUT/$n.err; then
    echo "$n : conversion failed" ; tail -5 $OUT/$n.err ; status=1 ; continue
  fi
  if [ $compiled = yes ]; then
    if ! (cd $OUT && csc -w $csc_options $n.scm -o $n > $OUT/$n.csc 2>&1); then
      echo "$n : compilation failed" ; tail -15 $OUT/$n.csc ; status=1 ; continue
    fi
    (cd $R/tests && $OUT/$n) || status=1
  else
    (cd $R/tests && csi -s $OUT/$n.scm) || status=1
  fi
done
# the test suite of the sweet-expression reader (the Readable project) : the counts of its two modes
if [ $all = yes ]; then
  (cd $R/tests && csi -s run-sweet-testsuite.scm 2>&1 | grep "tests ,") || status=1
fi
rm -rf $OUT
exit $status
