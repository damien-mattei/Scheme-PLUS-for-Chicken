#!/bin/bash
# run-benchmarks.sh : the benchmarks of Scheme+ for CHICKEN (translated from examples/benchmarks of Scheme+ for Racket) :
# the four programs written five times (bench-scheme.scm , bench-scheme+.scm , bench-annotated+.scm , bench-infix+.scm ,
# bench-infix-annotated+.scm) , the files of Scheme+ converted by curly-infix2prefix4chicken , each program
# compiled by csc -O3 -no-trace and run ; a table of the times (the median of 3 elapsed times in ms , bench-common.scm) by benchmark
# and version , and the check that all the versions give the same results.
# -no-trace : without it csc writes an instruction (C_trace) at each call , a turn of a loop included , for the call
# history printed with an error ; the checks of the types stay.
# Usage : ./run-benchmarks.sh [version ...]   (default : the five versions ; ex. : ./run-benchmarks.sh bench-annotated+)
#         BENCH=matrices ./run-benchmarks.sh  : only one benchmark (floats , matrices , integers , trapezoids)
# To run on a machine at rest ; on a processor with performance and efficiency cores , on the performance cores
# (taskset -c 0-11 ./run-benchmarks.sh , see lscpu -e).
# the libraries of Scheme+ must be compiled (make) ; csc and chicken-install of CHICKEN 6
# in the PATH , or CSC=... CHICKEN_INSTALL=...
B=$(cd "$(dirname "$0")" && pwd)
R=$(cd "$B/../.." && pwd)                 # the directory of Scheme+ for CHICKEN
T=$(mktemp -d)
trap 'rm -rf $T' EXIT
CSC=${CSC:-csc}
CHICKEN_INSTALL=${CHICKEN_INSTALL:-chicken-install}
export CHICKEN_REPOSITORY_PATH=$T:$R/lib:$("$CHICKEN_INSTALL" -repository)
VERSIONS=${*:-bench-scheme bench-scheme+ bench-annotated+ bench-infix+ bench-infix-annotated+}
convert() { "$R/curly-infix2prefix4chicken" "$B/$1.scm" > "$T/$1.scm" 2> "$T/$1.log"; }
compile() { (cd $T && "$CSC" -O3 -no-trace "$1.scm" -o "$1.exe" > "$1.compile" 2>&1); }
run() { (cd $T && "./$1.exe" 2>> run.log); }
cp "$B/bench-common.scm" "$B/bench-scheme.scm" $T/
(cd $T && "$CSC" -O3 -s -J bench-common.scm > common.log 2>&1) || { cat $T/common.log; exit 1; }
for v in $VERSIONS; do
  case $v in *+) convert $v || { echo "$v : the conversion failed"; cat "$T/$v.log"; exit 1; } ;; esac
  compile $v || { echo "$v : the compilation failed"; cat "$T/$v.compile"; exit 1; }
done
for v in $VERSIONS; do run $v >> $T/times.txt || { echo "$v failed"; cat $T/run.log; exit 1; }; done
echo "times in ms :"
awk -F' ; ' '
  { if (!($2 in seen)) { seen[$2] = 1; b[++nb] = $2 }
    if (!($1 in seenv)) { seenv[$1] = 1; v[++nv] = $1 }
    t[$2, $1] = $3 ; r[$2, $1] = $4 }
  END {
    for (i = 1; i <= nb; i++) {
      printf "  %s :\n", b[i]; same = "#t"
      for (j = 1; j <= nv; j++) { printf "    %-26s %6d\n", v[j], t[b[i], v[j]]; if (r[b[i], v[j]] != r[b[i], v[1]]) same = "#f" }
      printf "    same results : %s (%s)\n", same, r[b[i], v[1]]
    } }' $T/times.txt
