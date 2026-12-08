;; chicken-types.scm

;; CHICKEN Scheme version

;; The final pass of the type annotation in CHICKEN. The annotation (annot+.scm , the same as in Racket) writes the
;; operations of racket/flonum and racket/fixnum : (fl+ x y) when x and y are flonums , (fx+ i 1) when i is a fixnum.
;; CHICKEN has the operations of (chicken flonum) (fp+ fp* ... , with two arguments) and of (chicken fixnum) (fx+ fx*
;; ...) : csc -O3 compiles them into C without any call , but only when it knows the types of their arguments ; and
;; the fx operations never check their arguments (a flonum gives a wrong result , silently). This pass :
;;  1. writes the operations of CHICKEN : fl+ -> fp+ with two arguments (a chain when there are more : (fl+ a b c) ->
;;     (fp+ (fp+ a b) c)) , unary fl- -> fpneg , fxquotient -> fx/ , fx->fl -> exact->inexact ... ;
;;  2. around each expression of these operations (an expression whose operations are all typed : (fl+ (fl* x x) 1.0)
;;     is one expression) , tests the type of each argument whose type CHICKEN can not know : a variable (parameter ,
;;     variable of a loop , assigned variable ...) , or an expression that is not a typed operation (a call , a
;;     vector-ref ...) , computed before , once , from the left. The tests are the macros flonums and fixnums of
;;     Scheme+ (Scheme+/flonum-fixnum.scm) : (flonums (x y) e) is (let ((x x) (y y)) (if (flonum? x) (if (flonum? y)
;;     e (error ...)) (error ...))) : in e CHICKEN knows that x and y are flonums , and compiles e without any call ; a
;;     wrong type is an error , as in Racket. A test of a variable whose type CHICKEN knows (the result of a typed
;;     operation in a let) is removed by csc.
;;  3. writes the other operations (the names used as values : (map fl+ l1 l2) , and the operations whose number of
;;     arguments is not handled above) with the generic operations : orig-+ ... (the + of CHICKEN , even when the
;;     program overloads +).
;; No assume , the nor -strict-types : on a wrong type they crash the program (segmentation violation) instead of an
;; error (measured and decided with the author , chicken-port/rapport-point-9-2.md , 2026-12-06).
;; The operations of a flonum and a fixnum (fl+/fx , fx/fl< ...) are kept : macros of Scheme+ (flonum-fixnum.scm) ,
;; except flmin/fx and fx/flmin : min.
;; chicken-final-pass also gives the names of (chicken flonum) and (chicken fixnum) that the code uses : the converter
;; imports them.

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.


(define-library (SRFI-105 chicken-types)

  (import (scheme base)
	  (scheme cxr)
	  (only (chicken base) fixnum? flonum?))

  (export chicken-final-pass
	  chicken-imports)

  (begin

    ;; ---------- the operations

    ;; the generic operations : for the names of operations used as values , and the cases not handled below
    (define generic-names
      '((fl+ . orig-+) (fl- . orig--) (fl* . orig-*) (fl/ . orig-/)
	(fl< . orig-<) (fl> . orig->) (fl<= . orig-<=) (fl>= . orig->=) (fl= . orig-=) (fl≠ . orig-≠)
	(fx+ . orig-+) (fx- . orig--) (fx* . orig-*)
	(fx< . orig-<) (fx> . orig->) (fx<= . orig-<=) (fx>= . orig->=) (fx= . orig-=) (fx≠ . orig-≠)
	(flabs . abs) (fxabs . abs) (flsqrt . sqrt) (flexp . exp) (fllog . log) (flsin . sin) (flcos . cos)
	(fltan . tan) (flatan . atan) (flexpt . orig-expt) (flmin . min) (flmax . max) (fxmin . min) (fxmax . max)
	(flfloor . floor) (flceiling . ceiling) (flround . round) (fltruncate . truncate)
	(fxquotient . quotient) (fxremainder . remainder) (fxmodulo . modulo) (fxnot . bitwise-not)
	(fx->fl . exact->inexact) (->fl . exact->inexact)
	;; the minimum of a flonum and a fixnum : the min of CHICKEN , as without the annotation ((min -0.0 0) is -0.0 ,
	;; (min 1 +nan.0) is 1 in CHICKEN ; fpmin gives 0.0 and 1.0) , as in Guile
	(flmin/fx . min) (fx/flmin . min)))

    (define (generic-name s)
      (let ((p (assq s generic-names)))
	(if p (cdr p) s)))

    ;; the typed operations : (name arguments result how) ; arguments and result : fl (a flonum) , fx (a fixnum) ,
    ;; bool , or #f (a type that CHICKEN may not know : the expression is then an argument to test) ; how :
    ;;   (chain op identity) : n arguments , op with two arguments , from the left ; no argument : identity
    ;;   (minus op neg) : one argument : (neg a) , else a chain
    ;;   (divide op one) : one argument : (op one a) , else a chain
    ;;   (unary op) , (binary op) , (unary-or-binary op op2)
    ;;   (compare op) : two arguments ; (not-equal op) : two arguments , (not (op a b))
    (define typed-operations
      '((fl+ fl fl (chain fp+ 0.0)) (fl* fl fl (chain fp* 1.0)) (fl- fl fl (minus fp- fpneg)) (fl/ fl fl (divide fp/ 1.0))
	(flmin fl fl (chain fpmin #f)) (flmax fl fl (chain fpmax #f))
	(flabs fl fl (unary fpabs)) (flsqrt fl fl (unary fpsqrt)) (flexp fl fl (unary fpexp)) (fllog fl fl (unary fplog))
	(flsin fl fl (unary fpsin)) (flcos fl fl (unary fpcos)) (fltan fl fl (unary fptan))
	(flatan fl fl (unary-or-binary fpatan fpatan2)) (flexpt fl fl (binary fpexpt))
	(flfloor fl fl (unary fpfloor)) (flceiling fl fl (unary fpceiling)) (fltruncate fl fl (unary fptruncate))
	;; fpround of CHICKEN rounds 2.5 to 3.0 , flround of Racket to 2.0 (to even) : round , compiled into C on a flonum
	(flround fl fl (unary round))
	(fl< fl bool (compare fp<)) (fl> fl bool (compare fp>)) (fl<= fl bool (compare fp<=)) (fl>= fl bool (compare fp>=))
	(fl= fl bool (compare fp=)) (fl≠ fl bool (not-equal fp=))
	(fx+ fx fx (chain fx+ 0)) (fx* fx fx (chain fx* 1)) (fx- fx fx (minus fx- fxneg))
	(fxmin fx fx (chain fxmin #f)) (fxmax fx fx (chain fxmax #f))
	(fxquotient fx fx (binary fx/)) (fxremainder fx fx (binary fxrem)) (fxmodulo fx fx (binary fxmod))
	(fxnot fx fx (unary fxnot))
	;; (chicken fixnum) has no fxabs
	(fxabs fx #f (unary abs))
	(fx< fx bool (compare fx<)) (fx> fx bool (compare fx>)) (fx<= fx bool (compare fx<=)) (fx>= fx bool (compare fx>=))
	(fx= fx bool (compare fx=)) (fx≠ fx bool (not-equal fx=))
	;; exact->inexact of a fixnum : a flonum , compiled into C
	(fx->fl fx fl (unary exact->inexact))))

    (define (operation e) ; the description of a typed operation whose number of arguments is handled , or #f
      (and (pair? e) (symbol? (car e)) (list? e)
	   (let ((d (assq (car e) typed-operations)))
	     (and d
		  (let ((how (cadddr d)) (n (length (cdr e))))
		    (and (case (car how)
			   ((chain) (or (> n 0) (cadr (cdr how))))
			   ((minus divide) (> n 0))
			   ((unary) (= n 1))
			   ((binary compare not-equal) (= n 2))
			   ((unary-or-binary) (or (= n 1) (= n 2)))
			   (else #f))
			 d))))))

    ;; the procedures whose result CHICKEN knows to be a fixnum : not tested (a test would be dead code , and csc warns
    ;; on it : Invalid argument)
    (define fixnum-results '(vector-length string-length length bytevector-length char->integer))

    (define (argument-kind d) (cadr d))
    (define (result-kind d) (caddr d))

    ;; the names of (chicken flonum) and (chicken fixnum) written in the code
    (define flonum-names '(fp+ fp- fp* fp/ fpneg fpmin fpmax fpabs fpsqrt fpexp fplog fpsin fpcos fptan fpatan fpatan2
			       fpexpt fpfloor fpceiling fptruncate fp< fp> fp<= fp>= fp=))
    (define fixnum-names '(fx+ fx- fx* fxneg fxmin fxmax fx/ fxrem fxmod fxnot fx< fx> fx<= fx>= fx=))

    (define used '()) ; the names of CHICKEN written by the pass

    (define (use! name)
      (unless (memq name used)
	(set! used (cons name used)))
      name)

    ;; the import of the names used , for the converter : a list of import sets , empty when no name is used
    (define (chicken-imports)
      (define (used-of names) (filter-names (lambda (n) (memq n used)) names))
      (let ((fp (used-of flonum-names)) (fx (used-of fixnum-names)))
	(append (if (null? fp) '() (list `(only (chicken flonum) ,@fp)))
		(if (null? fx) '() (list `(only (chicken fixnum) ,@fx)))
		(if (null? used) '() (list '(only (Scheme+ flonum-fixnum) flonums fixnums))))))

    (define (filter-names keep? l)
      (cond ((null? l) '())
	    ((keep? (car l)) (cons (car l) (filter-names keep? (cdr l))))
	    (else (filter-names keep? (cdr l)))))


    ;; ---------- the pass

    (define (chicken-final-pass forms)
      (set! used '())
      (map walk forms))

    ;; the code outside of the typed operations
    (define (walk x)
      (cond ((symbol? x) (generic-name x)) ; a name of operation used as a value
	    ((not (pair? x)) x)
	    ((memq (car x) '(quote quasiquote syntax quasisyntax)) x)
	    ((operation x) => (lambda (d) (typed-expression x d)))
	    ((and (symbol? (car x)) (assq (car x) typed-operations)) ; a number of arguments not handled : generic
	     (cons (generic-name (car x)) (walk-list (cdr x))))
	    (else (walk-list x))))

    (define (walk-list l)
      (cond ((pair? l) (cons (walk (car l)) (walk-list (cdr l))))
	    ((null? l) l)
	    (else (walk l))))

    ;; all the symbols of an expression
    (define (symbols-of x acc)
      (cond ((symbol? x) (cons x acc))
	    ((pair? x) (symbols-of (cdr x) (symbols-of (car x) acc)))
	    (else acc)))

    ;; an expression of typed operations , whose operation is described by d : the operations of CHICKEN , and around
    ;; them the tests of the arguments whose type CHICKEN can not know
    (define (typed-expression x d)
      (define names (symbols-of x '()))
      (define tests '()) ; (kind name expression) , the last one first
      (define counter 0)
      (define (fresh-name)
	(set! counter (+ counter 1))
	(let ((s (string->symbol (string-append "$t" (number->string counter) "$"))))
	  (if (memq s names) (fresh-name) s)))
      (define (test! kind name expression)
	(set! tests (cons (list kind name expression) tests))
	name)
      (define (tested-variable kind v)
	(let loop ((l tests))
	  (cond ((null? l) (test! kind v v))
		((and (eq? (car (car l)) kind) (eq? (cadr (car l)) v)) v)
		(else (loop (cdr l))))))
      ;; an argument of a typed operation , whose type must be kind
      (define (argument a kind)
	(let ((d (operation a)))
	  (cond ((and d (eq? (result-kind d) kind)) (rewrite a d))
		((and (eq? kind 'fl) (flonum? a)) a)
		((and (eq? kind 'fx) (fixnum? a)) a)
		((and (eq? kind 'fx) (pair? a) (memq (car a) fixnum-results)) (walk a))
		((symbol? a) (tested-variable kind a))
		(else (test! kind (fresh-name) (walk a)))))) ; a call , a vector-ref ... : computed before , tested
      (define (rewrite e d)
	(let* ((how (cadddr d))
	       (op (cadr how))
	       (args (map (lambda (a) (argument a (argument-kind d))) (cdr e))))
	  (case (car how)
	    ((chain)
	     (if (null? args)
		 (caddr how)
		 (let loop ((acc (car args)) (rest (cdr args)))
		   (if (null? rest)
		       acc
		       (loop (list (use! op) acc (car rest)) (cdr rest))))))
	    ((minus)
	     (if (null? (cdr args))
		 (list (use! (caddr how)) (car args))
		 (let loop ((acc (car args)) (rest (cdr args)))
		   (if (null? rest) acc (loop (list (use! op) acc (car rest)) (cdr rest))))))
	    ((divide)
	     (if (null? (cdr args))
		 (list (use! op) (caddr how) (car args))
		 (let loop ((acc (car args)) (rest (cdr args)))
		   (if (null? rest) acc (loop (list (use! op) acc (car rest)) (cdr rest))))))
	    ((unary binary compare) (cons (use! op) args))
	    ((unary-or-binary) (cons (use! (if (null? (cdr args)) op (caddr how))) args))
	    ((not-equal) (list 'not (cons (use! op) args))))))
      (let ((body (rewrite x d)))
	;; the tests in the order of the arguments , each kind of test (flonums , fixnums) for the consecutive arguments
	;; of that kind
	(let loop ((l tests) (body body))
	  (if (null? l)
	      body
	      (let ((kind (car (car l))))
		(let group ((l l) (bindings '()))
		  (if (and (pair? l) (eq? (car (car l)) kind))
		      (group (cdr l) (cons (let ((name (cadr (car l))) (expression (caddr (car l))))
					     (if (eq? name expression) name (list name expression)))
					   bindings))
		      (loop l (list (use! (if (eq? kind 'fl) 'flonums 'fixnums)) bindings body)))))))))

    ))
