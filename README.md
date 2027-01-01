<body>
  <p>
      <br>
  </p>
  <div align="center">
    <br>
  </div>
  <div align="center"><img moz-do-not-send="true" src="Scheme+io_fichiers/Scheme+.png" title="by Damien MATTEI"
        alt="Scheme+" width="290" height="65"></div>
    <h2 style="text-align: center;"><span style="color: #00cccc;"><i>Enhancing
          Scheme (and Lisp-like) language. </i></span></h2>
    <h2 style=" text-align: center;">Damien Mattei<br>
    </h2>
    <p style="text-align: center;"><i><br>
      </i></p>
    <p style="text-align: center;"><i>"Doubts are such tiny things. A mind with
        no room for doubts must have no room for thoughts either."</i> -<a href="https://www.ics.uci.edu/%7Epattis/"
        target="_blank">R. Patti</a></p>
    <p style="text-align: center;"><br>
    </p>
    <h1 style="text-align: center;"><b><span style="color: #000099;">Scheme+</span></b><b><span
          style="color: #999999;"> <font size="+2">version 23.0 for CHICKEN Scheme<br>
          </font></span></b></h1>
    <p><br>
    </p>
    <p><b>Documentation:</b> the API of Scheme+ for CHICKEN is almost identical to the one of Scheme+ for Racket , see the
    <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html" target="_blank">documentation of Scheme+ for Racket</a>.
    The differences are listed below (mainly : &lt;- and := only assign , a variable is defined with &lt;+ , the programs
    are converted by a parser before CHICKEN runs or compiles them , and the libraries of Scheme+ must be compiled).</p>
    <p><b>Other versions:</b> Scheme+ for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Racket</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Guile</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kawa" target="_blank">Kawa</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chez" target="_blank">Chez Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gambit" target="_blank">Gambit</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-MIT" target="_blank">MIT Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Loko" target="_blank">Loko Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gauche" target="_blank">Gauche</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Larceny" target="_blank">Larceny</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-s7" target="_blank">s7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gerbil" target="_blank">Gerbil</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Cyclone" target="_blank">Cyclone</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Sagittarius" target="_blank">Sagittarius</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chibi" target="_blank">Chibi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Skint" target="_blank">Skint</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kaappi" target="_blank">Kaappi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-IronScheme" target="_blank">IronScheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Mosh" target="_blank">Mosh</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Ypsilon" target="_blank">Ypsilon</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-TR7" target="_blank">TR7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Scheme48" target="_blank">Scheme48</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Foment" target="_blank">Foment</a> and for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Picrin" target="_blank">Picrin</a>.</p>

<h2><u>Version 23.0:</u></h2>
<p>The loops for , while and do ... while of Scheme+ are faster with the type annotation : in a region ANNOTATION-ON
the parser translates them into loops whose variables are arguments , as the do of R7RS , instead of variables modified
by an assignment at each turn. The program does not change. The new pragmas <b>LOOPS-OFF</b> and <b>LOOPS-ON</b> stop and
start this translation by region. The conditions and the limits are in <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>. The same translation
is in Scheme+ for Racket version 23.0.</p>
<p>The benchmarks of Scheme+ are in examples/benchmarks.</p>

<h2><u>Version 22.0:</u></h2>
<p>The new declaration <code>(declare-literal op ...)</code> tells the parser of Scheme+ to leave <code>op</code> as it
is written in the rest of the file : <code>op</code> is no more an infix operator for it , because it belongs to the
syntax of an other macro (in Scheme+ for Racket , the <code>-&gt;</code> of <code>_fun</code> in its FFI). For example a
macro of the program whose syntax has the literal <code>-&gt;</code> : with <code>(declare-literal -&gt;)</code> ,
<code>(arrow -&gt; 5)</code> and <code>{r &lt;+ (arrow -&gt; 5)}</code> are kept as written , instead of being read
<code>(-&gt; arrow 5)</code>. The declaration concerns the guess of the infix expressions in <code>( )</code> and the
two parsers (Pratt and the old one) , also when the first element of the form is a procedure or a macro of the file ;
<code>{a -&gt; b}</code> stays <code>(-&gt; a b)</code> (the simple rule of SRFI 105) ; it holds only in the file where
it is written. The test <code>tests/test-declare-literal+.scm</code> (33 checks , with csi and compiled by csc , -O3 and -O5). The version 22.0 is the one of the five versions of
Scheme+ (Racket , Guile , Kawa , CHICKEN , Chez Scheme) , at the same level for <code>declare-literal</code>.</p>

<h2><u>Version 21.1.2:</u></h2>
<p>The reader of SRFI 110 (<code>SRFI-110/kernel.scm</code>) reads the characters of a port in a fixed order in three
more places : the digits of a number (<code>read-digits</code>) , the escape <code>\x...;</code> of a symbol
(<code>read-symbol-elements</code>) and the indentation characters (<code>accumulate-ichar</code>) , each one read before
the rest. The results are the same with CHICKEN , that evaluates the arguments of a call from left to right.</p>

<h2><u>Version 21.1.1:</u></h2>
<p>The readers of SRFI 105 and SRFI 110 read the characters of a port in a fixed order (<code>let*</code> in
<code>process-char</code> , the character read before the rest in <code>read-until-delim</code> of SRFI 105) : the order of
evaluation of the arguments of a call and of the inits of a <code>let</code> is not specified in Scheme. The results are
the same with CHICKEN , that evaluates them from left to right.</p>

<h2><u>Version 21.1:</u></h2>
<p>The first version of Scheme+ for CHICKEN Scheme , at the level of
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kawa" target="_blank">Scheme+ for Kawa</a> version 21.1 , of
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Scheme+ for Guile</a> version 21.0 and of
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Scheme+ for Racket</a>
version 21.1 : the libraries of Scheme+ and the parser are translated from the Guile version , with the same features :
infix with operator precedence (Pratt parser) , chained comparisons that evaluate a middle operand once
({0 &lt; f(x) &lt;= 3}) , superscripts , postfix , square brackets and slices , def with return , overloading , pragmas
CARE-OF-QUOTES-ON / CARE-OF-QUOTES-OFF.</p>
<p>As in Kawa 21.1 , a return written in the template of another macro used in the body of def or lambda+ returns
from it , as in Racket and Guile : CHICKEN has no syntax parameters , so def , def-function and lambda+ keep their local
binding of return and also put their continuation in the parameters current-return and current-return-rec
(Scheme+/return.scm) , that the global return and return-rec call ; out of def and lambda+ they raise an error. As in
Racket and Guile , def makes its continuation only when return (or return-rec) is written in its body.</p>
<p>The type annotation (ANNOTATION-ON) writes the operations of CHICKEN on flonums and fixnums , with a test of the
types : see <a href="#type-annotation">The type annotation</a> below. The programs can also be written with the
sweet-expressions (SRFI 110) : see <a href="#sweet-expressions">Sweet-expressions</a> below.</p>

<h3>Requirements and build</h3>
<p>CHICKEN 6.1 (developed and tested with CHICKEN 6.1.0 under <b>Linux</b>) , with the eggs srfi-1 , srfi-13 , srfi-69 and
matchable.</p>
<p><b>Installation as an egg</b> (the egg scheme-plus , described by <a href="scheme-plus.egg">scheme-plus.egg</a>) : in
the directory of Scheme+ for CHICKEN ,</p>
<pre>
chicken-install
</pre>
<p>installs the eggs it needs (srfi-1 , srfi-13 , srfi-69 , matchable) , compiles the libraries of Scheme+ , of the
parsers and of SRFI 110 , and installs them in the repository of CHICKEN , with the two parsers
curly-infix2prefix4chicken and sweet-infix2prefix4chicken beside csi and csc (2 to 3 minutes). Then
<code>(import (Scheme+))</code> works in any program , without CHICKEN_REPOSITORY_PATH , and the parsers are in the PATH
of CHICKEN. <b>chicken-install -test</b> also runs the tests with the installed egg (tests/run.scm : they pass when the
failed checks are the 3 known differences of CHICKEN , see Tests). <b>chicken-uninstall scheme-plus</b> removes it.
make egg-file writes scheme-plus.egg again from the Makefile and the imports of the files (make-egg.scm) ; make does it
when they change.</p>
<p><b>Or the build in the directory</b> , without installation , with the eggs installed before :</p>
<pre>
chicken-install srfi-1 srfi-13 srfi-69 matchable
</pre>
<p><b>The libraries of Scheme+ must be compiled</b> : CHICKEN has no syntax-case , the macros of Scheme+ are written
with the explicit and implicit renaming of CHICKEN (and a syntax-case of Scheme+ , the library (Scheme+ syntax-case)) ,
and they use at expansion time the procedures of other libraries. In the directory of Scheme+ for CHICKEN :</p>
<pre>
make
</pre>
<p>compiles the libraries (csc -s -J) in the order of their dependencies , in the directory lib/ , then the parser
curly-infix2prefix4chicken , the reader of SRFI 110 and the parser sweet-infix2prefix4chicken. <b>make clean</b> removes
them. The libraries are then found by CHICKEN with :</p>
<pre>
export CHICKEN_REPOSITORY_PATH=&lt;directory of Scheme+ for CHICKEN&gt;/lib:$(chicken-install -repository)
</pre>

<h3>Converting and running a program</h3>
<p><b>The programs are converted by the parser curly-infix2prefix4chicken</b> , then run by csi or compiled by csc ,
CHICKEN_REPOSITORY_PATH set as above (with the egg installed : the parser of the PATH , and nothing to set) :</p>
<pre>
&lt;directory of Scheme+ for CHICKEN&gt;/curly-infix2prefix4chicken program+.scm &gt; program.scm
csi -s program.scm
csc program.scm -o program ; ./program
</pre>
<p>A program begins with <code>(import (Scheme+))</code> , and imports also <code>(scheme base)</code> ,
<code>(scheme inexact)</code> ... for the procedures of R7RS that a program of CHICKEN has not by default (as
vector-map on several vectors). The options of the parser : <b>--verbose</b> , <b>--help</b>. The comments are not
copied into the converted file ; a first line #!/usr/bin/env -S csi -s is kept. The parser gives the same code as the
parser of Racket (curly-infix2prefix4racket.rkt) , checked on the 45 programs of Scheme+ in curly infix of its tests ,
and on their 20 programs with the type annotation (the code before the final pass of CHICKEN described below).</p>
<p>Example :</p>
<pre>
(import (scheme base) (Scheme+))

(def (g n)
  (when {n &gt; 2} (return 'big))
  'small)

{v &lt;+ (vector 1 2 3)}
{v[0] &lt;- 9}
(display (list {3 * 2 + 1} (g 5) v {v[1 :]} {2 ** 10}))
</pre>
<p>displays <code>(7 big #(9 2 3) #(2 3) 1024)</code>.</p>

<h3 id="type-annotation">The type annotation</h3>
<p>In a region ANNOTATION-ON , with the forms <code>(type flonum? x)</code> , <code>(type fixnum? i)</code> ... , the
annotation of Scheme+ (the same as in Racket) specializes the operations : {x * y} of two flonums , {i + 1} of a
fixnum , v[i] of a vector ... Then the parser of CHICKEN writes :</p>
<ul>
<li><b>the operations of (chicken flonum) and (chicken fixnum)</b> , with two arguments : fp+ fp* fp- fp/ fpneg fpsqrt
fpexp ... , fx+ fx* fx/ fxrem fxmod ... ; the converted program imports them (an import with the names used , as its
first form , or in the declarations of a define-library) ;</li>
<li><b>a test of the type of each argument whose type CHICKEN can not know</b> (a parameter , a variable of a loop , an
assigned variable , the result of a call or of a vector-ref) , around each expression of these operations , by the
macros flonums and fixnums of Scheme+ : a call is computed before , once , from the left. In the expression CHICKEN
knows the types : csc compiles the operations into C , without any call ;</li>
<li><b>a wrong type is an error , as in Racket</b> : compiled , <code>(x) bad argument type - not an inexact number:
3</code> ; in csi , <code>(x) flonum? expected: 3</code>. The fixnums are tested too : the fx operations of CHICKEN do not
check their arguments (a flonum or a bignum would give a wrong result , silently).</li>
</ul>
<p>For example :</p>
<pre>
(define (horner x)
  (type flonum? x)
  {1.0 + x * {2.0 + x * 3.0}})
</pre>
<p>is converted into :</p>
<pre>
(define (horner x)
  (flonums (x) (fp+ 1.0 (fp* x (fp+ 2.0 (fp* x 3.0))))))
</pre>
<p>In a region ANNOTATION-ON the parser translates also the loops for , while and do ... while of Scheme+ , whose
variables are modified by an assignment at each turn , into loops with arguments , as the do of R7RS (SRFI-105/loops) :</p>
<pre>
{sum &lt;+ 0.0}
(for ({k &lt;+ 0} {k &lt; n} {k := k + 1})
  {sum := sum + v[k]})
</pre>
<p>The variables modified in an if , a when or an inner loop , or used by a lambda , stay assigned ; a loop with break or
continue is not translated. Limit , as with the do of R7RS : a procedure called in the loop that keeps its continuation
(call/cc) and goes back to it several times finds the variables as they were at the call. The pragma <b>LOOPS-OFF</b>
stops this translation , by region as ANNOTATION-OFF , <b>LOOPS-ON</b> starts it again : see
<a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>. The test <code>tests/test-loops+.scm</code> (29 checks).</p>
<p>The times of the benchmarks of Scheme+ (<a href="examples/benchmarks">examples/benchmarks</a> , translated from Scheme+
for Racket , <b>examples/benchmarks/run-benchmarks.sh</b>) compiled by csc -O3 -no-trace , in ms (the median of 3 elapsed
times , on the performance cores of the processor) , without the annotation and with it (prefix source / infix source) :</p>
<table>
<tr><th></th><th>flonums</th><th>product of matrices</th><th>fixnums (Syracuse)</th><th>trapezoids</th></tr>
<tr><td>Scheme (without Scheme+)</td><td>2405</td><td>3546</td><td>4015</td><td>826</td></tr>
<tr><td>Scheme+ without the annotation</td><td>2490 / 2929</td><td>3460 / 7883</td><td>4161 / 5951</td><td>810 / 1356</td></tr>
<tr><td>Scheme+ with the annotation</td><td>803 / 919</td><td>2534 / 3906</td><td>1320 / 1271</td><td>582 / 680</td></tr>
</table>
<p>Without -no-trace , csc -O3 records each call , a turn of a loop included , for the call history shown after an error
: an annotated loop is then slower. The checks of the types stay with -no-trace.</p>
<p>The back propagation example (retropropagation-v2 , short version) runs in 8 s with the annotation and in 133 s
without it (compiled by csc -O3) : the square brackets of the vectors are written as vector-ref. Compiled with the options
of the examples (csc -O5 for the program , -O5 without -block for its library) the short versions of retropropagation-v2
and retropropagation-v3 run in 3.9 s. In csi the tests make the annotated code slower (1.5 to 1.8 times on the
benchmarks). The parser writes no unsafe declaration (the declarations assume , the and -strict-types of CHICKEN are
not used , on a wrong type they crash the program) : the tests of types of the annotated code are those of CHICKEN , that
csc -unsafe (in -O4 and -O5) removes : compiled so , an argument of a wrong type is no longer an error , the result is
undefined (csc -O3 keeps the checks).</p>

<h3 id="sweet-expressions">Sweet-expressions (SRFI 110)</h3>
<p>A program can be written with the indentation instead of the parenthesis , as with
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket/tree/main/SRFI-110" target="_blank">SRFI 110 for Racket</a> (its reader is
translated for CHICKEN : SRFI-110/kernel.scm) , with the curly infix and all of Scheme+ , the type annotation included.
It is converted by the parser sweet-infix2prefix4chicken , with the same options (--verbose , --help) :</p>
<pre>
&lt;directory of Scheme+ for CHICKEN&gt;/sweet-infix2prefix4chicken program-sweet+.scm &gt; program.scm
</pre>
<p>Example (examples/example-sweet+.scm) :</p>

<pre>
import (Scheme+)

define (fib n)
  if {n &lt; 2}
    n
    {fib{n - 1} + fib{n - 2}}

display fib(25)
</pre>
<p>is <code>(import (Scheme+)) (define (fib n) (if (&lt; n 2) n (+ (fib (- n 1)) (fib (- n 2))))) (display (fib 25))</code>. An
empty line ends an expression. As specified by SRFI 110 , a directive written alone at the beginning of a line changes
the reading from the next datum : <code>#!curly-infix</code> reads the rest of the file with the rules of SRFI 105 ,
<code>#!sweet</code> goes back to the sweet-expressions , <code>#!no-sweet</code> reads with the read of CHICKEN. The rules
of CHICKEN of the curly infix parser hold too (keywords name: , #!optional , #!rest , #!key). The parser gives the same
code as the one of SRFI 110 for Racket , checked on its 9 programs (and the 7 annotated ones , with the annotation). The
Makefile of examples/ converts the files named *-sweet+.scm with this parser , the other ones with
curly-infix2prefix4chicken.</p>
<p>The procedure or of Scheme+ is named || in both syntaxes : the reader of SRFI 105 reads || as the symbol of the two
characters || , the reader of SRFI 110 (as in Racket) as the empty symbol ; (Scheme+) defines both names.</p>

<h3>Differences with Scheme+ for Racket</h3>
<ul>
<li><b>&lt;- and := only assign</b> (set!) , they never define a variable : a variable is defined with <b>&lt;+</b> (or
define , declare). In Racket := and &lt;- define a name not yet bound. The parser writes a warning on stderr for an
assignment to a name defined nowhere in the program.</li>
<li>The procedures known by the infix parser (a procedure is not an operand) are those of R7RS , of (chicken base) and of
(Scheme+).</li>
<li>The overloaded operator gets its original from the current binding of its name , or from a library given by its
name : <code>(overload-operator * (scheme base) (matrix?) multiply-matrix-matrix (matrix? matrix?))</code>.</li>
<li>CHICKEN gives inexact results where Racket gives exact ones : <code>(sin 0)</code> is 0.0.</li>
<li>The arrays of SRFI 25 (make-array , shape , array-ref ...) , that the square brackets read , are given by
(Scheme+).</li>
<li>No source locations (the converted file is a new file). A datum comment #;(...) at the top level of a file is
removed by the parser.</li>
</ul>

<h3>Rules of CHICKEN</h3>
<ul>
<li><b>A library that overloads an operator excludes it from its imports</b> : the overload then defines a new binding ,
that the programs import (else it would assign the binding of R7RS , that csc compiles in the programs as the
primitive operation) :
<pre>
(define-library (matrix+)
  (import (except (scheme base) *)
          (Scheme+))
  (export * ...)
  (begin
    ...
    (overload-operator * (scheme base) (matrix?) multiply-matrix-matrix (matrix? matrix?))
    ...))
</pre></li>
<li><b>In a program , the overload of an imported name (as + , * or length) defines a new binding of the program</b> ,
as in Racket and Guile : the parser puts the converted program in a module , whose imports (what csc gives to a program ,
scheme , (chicken base) and (chicken syntax) , then the imports of the program) exclude the overloaded names , and
gives the library of the original name to the overload :
<pre>
(module scheme-plus-program ()
  (import (except scheme +) (chicken base) (chicken syntax))
  (import (Scheme+) ...)
  ...
  (overload-operator + (scheme) (vector?) vector-append (vector? vector?))
  ...)
</pre>
The other + of the program stay the + of CHICKEN , that csc compiles as the primitive operation , and a + written by a
macro of a library is not overloaded (as in Racket and Guile). The program compiles with csc -O3 and -O5 , without
warning. In the module , eval does not see the definitions of the program (as with csc -block). A program that
overloads no imported name is not changed.</li>
<li>A program written in Scheme , without the parser , that overloads an imported name assigns the binding of the
library (scheme#+) : csc warns ("assignment to imported value binding") , the overload holds for the whole program
(<code>(declare (not standard-bindings ...))</code> : every + of the program calls the overloaded procedure) , and the
overload marks that binding as exported so that csc -block (-O5) keeps it. But csc -specialize (in -O3 , -O4 and -O5)
replaces a unary overload of an operator of CHICKEN (as (- v) for a vector) by the operation of CHICKEN on numbers
(types.db) : the unary overloads of an operator of CHICKEN need the module of the parser (or csc without -O3).</li>
<li>A name that ends with a colon is a keyword of CHICKEN (<code>nbiter: 5000</code> , for the parameters
<code>#!key</code>) , except the operators =: and +: of Scheme+. <code>#!optional</code> , <code>#!rest</code> and
<code>#!key</code> are read by the parser.</li>
<li><b>CHICKEN has no syntax-case</b> : a macro of the program written with syntax-case uses the one of Scheme+ ,
<code>(import-for-syntax (Scheme+ syntax-case))</code> and <code>syntax-case-transformer</code> :
<pre>
(import-for-syntax (Scheme+ syntax-case))
(define-syntax add2 (syntax-case-transformer (lambda (stx) (syntax-case stx () ((_ a b) #'(+ a b))))))
</pre>
#' , #` , datum-&gt;syntax and syntax-&gt;datum at run time need <code>(import (Scheme+ syntax-case))</code>.</li>
<li>In CHICKEN , set! of a name never defined at the top level defines it (no error).</li>
<li><b>csc of CHICKEN 6.1 compiles wrongly a symbol literal that contains a backslash</b> (as <code>'|a\\b|</code>) :
the backslash is written into the C code without being escaped (the symbol loses a character , or the C code is not
valid). csi reads it right. The reader of SRFI 110 makes its symbol \\ (the group marker) at run time.</li>
<li>The square brackets are expanded inline with their tests of types written as nested if (not and) : the type checker
of csc narrows the type of a variable only in the branches of an if , so a branch not taken (as a string-set! when the
square brackets assign a vector) gives no warning.</li>
<li><b>csc -block (in -O5) can not compile a library</b> (it can not be combined with -J , that writes the import
library) : a library is compiled with -O5 without -block (<code>-O4 -disable-interrupts -no-trace -no-lambda-info</code>
, as the libraries of the examples).</li>
</ul>

<h3>Tests</h3>
<p><b>make test</b> (or tests/run-tests.sh) converts and runs by csi the tests of Scheme+ for Guile , translated for
CHICKEN , tests/test-return+.scm (return and return-rec written in the template of another macro) ,
tests/test-defun+.scm (defun , the old name of def , with return) and tests/test-annotation+.scm (the final pass of the type annotation : the errors on a wrong type) , the test written in
sweet-expressions tests/sweet-expressions-sweet+.scm (converted by sweet-infix2prefix4chicken) , then the test suite of
the sweet-expression reader of the <a href="https://sourceforge.net/p/readable/code" target="_blank">Readable project</a>
(tests/run-sweet-testsuite.scm , 456 tests : in the strict SRFI 105 mode 455 pass , and the test 53 is a known
difference of the read of CHICKEN , that reads the expected result (hi \\) with an escape ; in the mode of Scheme+ 448
pass , the 7 others are the curly brackets read as infix with precedence , as in Guile and Kawa) ;
<b>make test-compiled</b> (tests/run-tests.sh --compiled) compiles each converted test by csc and runs it ,
<b>make test-O3</b> and <b>make test-O5</b> (tests/run-tests.sh --O3 , --O5) compile it by csc -O3 , csc -O5 ;
tests/run-tests.sh --egg (with any of these options) uses the installed egg instead of lib/ and the parsers of the
directory.
CHICKEN 6 has no SRFI 64 in its core : the checks of rackunit are counted by tests/rackunit.scm , each failed check is
displayed with its expected and actual values. 786 checks : 783 pass , the 3 others are known differences of CHICKEN with
Racket : 2 inexact results ((sin 0) is 0.0) , 1 set! that defines a name. The same with csc -O3. With csc -O5 , 776
pass : the 7 more are checks of an error on a wrong type (an annotated procedure given an argument of another type) ,
that csc -unsafe removes.</p>

<h3>Examples</h3>
<p>In <a href="examples">examples/</a> , converted and compiled by <b>make</b> (the <a href="examples/Makefile">Makefile</a>
, the libraries of Scheme+ compiled in the parent directory ; the rules shared by the Makefiles of the examples are in
<a href="examples/common.mk">common.mk</a>) , or by <b>make examples</b> in the directory of Scheme+ for CHICKEN. In each
directory of examples the converted files are in output_files_directory/ , the compiled libraries in
libraries_directory/ and the compiled programs in the directory. The programs are compiled by csc -O5 and the libraries
by -O5 without -block (PROGRAM_CSC_OPTIONS and LIBRARY_CSC_OPTIONS in common.mk ; <code>make PROGRAM_CSC_OPTIONS=-O3
LIBRARY_CSC_OPTIONS=-O3</code> keeps the checks of types of CHICKEN ; not CSC_OPTIONS , the environment variable that
csc reads). <b>make EGG=yes</b> builds them with the installed egg (its parsers in the PATH , no lib/).</p>
<ul>
<li><a href="examples/SssDyna%2B.scm">SssDyna+.scm</a> : the subset sum problem by dynamic programming (an array of
SRFI 25) , <b>make sssdyna</b> (compiled) or <b>make sssdyna-script</b> (csi).</li>
<li><a href="examples/example-sweet%2B.scm">example-sweet+.scm</a> : a small program written with the sweet-expressions
(SRFI 110) and the type annotation (the sieve of Eratosthenes , Fibonacci , a product of matrices , Newton ...) ,
<b>make sweet</b> (compiled) or <b>make sweet-script</b> (csi).</li>
<li><a href="examples/benchmarks">benchmarks/</a> : the benchmarks of Scheme+ , <b>./run-benchmarks.sh</b>.</li>
<li>The neural network with N hidden layers and its back propagation , in two versions , each one in its directory
with its library of matrices and its Makefile (<b>make</b> in examples/ builds them too) ; both use the type annotation
(ANNOTATION-ON) and the overloading of Scheme+ (no class system) :
<ul>
<li><a href="examples/retropropagation-v2">retropropagation-v2/</a> :
<a href="examples/retropropagation-v2/exo_retropropagationNhidden_layers_matrix_v2_by_vectors4chicken%2B.scm">exo_retropropagationNhidden_layers_matrix_v2_by_vectors4chicken+.scm</a>
, translated from Scheme+ for Guile , with the library <a href="examples/retropropagation-v2/matrix%2B.scm">(matrix+)</a>
(a record type , * overloaded for the matrices) ; the network is a record built by a procedure with keywords
(<code>(make-ReseauRetroPropagation nbiter: 5000 ...)</code>) ;</li>
<li><a href="examples/retropropagation-v3">retropropagation-v3/</a> :
<a href="examples/retropropagation-v3/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chicken%2B.scm">exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chicken+.scm</a>
, translated from Scheme+ for Racket (by the way of Kawa) , with the library
<a href="examples/retropropagation-v3/matrix-by-vectors%2B.scm">(matrix-by-vectors)</a> (* and · overloaded for the
matrices , the square brackets of the matrices overloaded in the library and used by the program) : the network is a
record built by a procedure with keywords (<code>(make-ReseauRetroPropagation nc: #(1 2 1) nbiter: 5000 ...)</code>) ,
its methods are procedures , random is overloaded on the procedures of (chicken random) , with a fixed seed : the results
are the same at each run.</li>
</ul>
In the directory of the version : <b>make all</b> builds it , <b>make retro</b> builds and runs the compiled program ,
<b>make retro-script</b> runs it as a script :
<pre>
cd examples/retropropagation-v3
make retro
</pre></li>
</ul>
  </body>
