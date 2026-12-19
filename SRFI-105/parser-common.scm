;; Translated from Scheme+ for Guile (parser-common.scm) for CHICKEN , then edited by hand (hand-edited.txt).

;; parser-common.scm

;; What the two parsers of Scheme+ for Guile share : curly-infix2prefix4guile.scm (SRFI 105 , curly infix) and
;; sweet-infix2prefix4guile.scm (SRFI 110 , sweet-expressions) : the type annotation , the generic arithmetic of Guile
;; in the annotated code , the check of the assignments , the header of the file.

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


(define-library (SRFI-105 parser-common)

  (import
	(except (scheme base) case cond do unless when)
	(scheme case-lambda)
	(scheme char)
	(scheme complex)
	(scheme cxr)
	(scheme eval)
	(scheme file)
	(scheme inexact)
	(scheme lazy)
	(scheme process-context)
	(scheme read)
	(scheme write)
	(except (chicken base) foldl unless when)
	(chicken syntax)
	(Scheme+ chicken-compat)
	(only (SRFI-105 annot+) annot-and-loops init-annot-data remove-types-and-annotation-markers insert-top-level-markers-in-module)
	(only (srfi 13) string-contains string-index string-index-right string-prefix?)
	(only (srfi 69) make-hash-table)
	(only (srfi 1) filter any every last-pair)
	(SRFI-105 chicken-types))

  (export
	annotate-or-remove-types
	check-assignments
	skip-header
	count-lines)

  (begin


(define stderr (current-error-port))
(define stdout (current-output-port))

;; the tables of the type annotation , created by init-annot-data
(define ovrld-ht #f)
(define ovrld-ht-n-arity #f)
(define ovrld-ht-proc #f)
(define annot-ht-lst #f)


;; CHICKEN : the flonum and fixnum operations written by the type annotation (fl+ , fx* ...) are given to the final
;; pass of CHICKEN (SRFI-105/chicken-types.scm) : the operations of (chicken flonum) and (chicken fixnum) , with a test
;; of the type of each argument whose type CHICKEN can not know (the macros flonums and fixnums of Scheme+) ; the
;; converter imports the names of CHICKEN used. The environment variable SCHEME_PLUS_CHICKEN_NO_FINAL set : the
;; annotated code as the annotation writes it (the code of Racket : for the oracle of the annotation).


;; the type annotation when a pragma ANNOTATION-ON has been read in the file (annot-on-read? : get-annot-on-read of the
;; reader) , otherwise only the removal of the type forms and of the markers of the pragmas.
;; The annotation gets a module (module name chicken form ...) : the forms of a program , or the forms of the body of
;; a library (define-library name (import ...) (export ...) form ... (begin form ...)) ; the library is made again with
;; its declarations , the import of the names of CHICKEN used by the final pass , and the forms annotated in a begin.
;; A program gets the import of these names as its first form. A file that is a single (module name lang form ...)
;; (the modules of Racket of the tests of the converter) is given to the annotation as it is , as in Guile.
(define (annotate-or-remove-types forms-read annot-on-read?)
  (define forms (insert-top-level-markers-in-module forms-read))
  (define no-final? (get-environment-variable "SCHEME_PLUS_CHICKEN_NO_FINAL"))
  (define (library-form? f) (and (pair? f) (eq? (car f) 'define-library) (pair? (cdr f))))
  (define (declaration? d) (and (pair? d) (memq (car d) '(import export include include-ci include-library-declarations
							       cond-expand))))
  (define (final-pass body) (if no-final? body (chicken-final-pass body)))
  (define (imports) (if no-final? '() (chicken-imports))) ; after the final pass
  (define (annotate body-forms)
    (init-annot-data ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)
    (let ((annotated (annot-and-loops `(module aschemeplusprogram chicken ,@body-forms)
			    ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)))
      (final-pass (cdddr annotated)))) ; remove the envelope : keep the forms
  (define (module-form? f) (and (list? f) (pair? f) (eq? (car f) 'module) (pair? (cdr f)) (pair? (cddr f))))
  (define (converted)
  (cond ((null? forms) '()) ; only pragmas , no code
	((and annot-on-read? (null? (cdr forms)) (module-form? (car forms)))
	 (init-annot-data ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)
	 (let ((annotated (annot-and-loops (car forms) ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)))
	   (list `(,(car annotated) ,(cadr annotated) ,(caddr annotated) ,@(final-pass (cdddr annotated))))))
	(annot-on-read?
	 (if (and (null? (cdr forms)) (library-form? (car forms)))
	     (let* ((lib (car forms))
		    (decls (filter declaration? (cddr lib)))
		    ;; the forms of the body : the elements of the begin forms , the other forms (markers of pragmas)
		    (body (apply append (map (lambda (d) (cond ((declaration? d) '())
							       ((and (pair? d) (eq? (car d) 'begin)) (cdr d))
							       (else (list d))))
					     (cddr lib))))
		    (annotated (annotate body))
		    (more (imports)))
	       (list `(define-library ,(cadr lib) ,@decls ,@(if (null? more) '() (list `(import ,@more)))
		       (begin ,@annotated))))
	     (let* ((annotated (annotate forms))
		    (more (imports)))
	       (if (null? more)
		   annotated
		   (cons `(import ,@more) annotated)))))
	(else
	 (remove-types-and-annotation-markers forms))))
  (if no-final? (converted) (module-for-overloads (converted)))) ; the code of Racket for the oracles : no module


;; CHICKEN : the overload of an imported name in a program ((overload-operator + ...) , + imported from scheme) defines
;; that name again ((define + ...) in the expansion) , which assigns the variable of the library (scheme#+) : csc -O5
;; (-block) takes it for a variable of the program , the declaration (not standard-bindings +) makes every + of the
;; program a call of the overloaded procedure , and csc -O3 (-specialize) replaces a unary overload ((- v) of a vector)
;; by the operation of CHICKEN on numbers (types.db). The converted program is then put in a module :
;;   (module scheme-plus-program () (import <what csc gives to a program , without the overloaded names>) form ...)
;; with the overloaded names excluded from the imports of the program too ; the overload then defines a new variable of
;; the program (scheme-plus-program#+) , as an overload in Racket or Guile defines a + of the module of the user : the
;; other + of the program stay the + of CHICKEN , the + written by the macros of the libraries are not overloaded (as in
;; Racket and Guile) , and each overload form gets the library of the original name ((overload-operator + (scheme) ...)).
;; In a module , eval does not see the definitions of the program (as with csc -block).
;; Unchanged : a file with a library or a module , a program without overload of an imported name , or an overload of a
;; name renamed by its import (rename , prefix : the original name differs).

;; what csc gives to a program (default-imports of CHICKEN : internal.scm)
(define default-import-sets '(scheme (chicken base) (chicken syntax)))

;; the forms that define the overloaded name , with the library of the original name after it : (form proc funct preds) ,
;; (form proc (ret ...) funct preds)
(define overload-forms '(overload-operator overload-unary-operator overload-procedure))
;; the forms of the previous versions : (form proc) or (form proc library)
(define overload-forms-previous
  '(define-overloaded-operator define-overload-existing-operator define-overload-existing-n-ary-associative-operator
    define-overload-existing-procedure define-overload-existing-n-arity-operator))
;; (form proc) only (a new name) : the form of an existing name , with the library
(define overload-forms-new
  '((define-overload-operator . define-overload-existing-operator)
    (define-overload-n-ary-associative-operator . define-overload-existing-n-ary-associative-operator)
    (define-overload-procedure . define-overload-existing-procedure)
    (define-overload-n-arity-operator . define-overload-existing-n-arity-operator)))
;; (form proc orig-proc) or (form proc orig-proc library)
(define overload-forms-annot
  '(define-overload-existing-operator-annot define-overload-existing-n-ary-associative-operator-annot))

(define (overload-form? f)
  (and (pair? f) (pair? (cdr f)) (symbol? (cadr f))
       (or (memq (car f) overload-forms) (memq (car f) overload-forms-previous) (assq (car f) overload-forms-new)
	   (memq (car f) overload-forms-annot))
       #t))

;; the value bindings of an import set ((name . qualified-name) ...) , as CHICKEN imports them , or #f (a library not
;; found , as a library of the program not compiled yet)
(define (import-set-values s)
  (guard (e (#t #f))
    (call-with-values (lambda () (##sys#decompose-import s (lambda (x) x) eq? 'import))
      (lambda (name lib spec v s i) v))))

;; the library of an import set : (scheme) , (srfi 1) ...
(define (import-set-library s)
  (cond ((and (pair? s) (memq (car s) '(only except rename prefix)) (pair? (cdr s))) (import-set-library (cadr s)))
	((symbol? s) (list s))
	(else s)))

(define (library-name? x)
  (and (list? x) (pair? x) (every symbol? x) (import-set-values x) #t))

;; the name after the module in a qualified name : + of scheme#+
(define (unqualified q)
  (let* ((s (symbol->string q))
	 (i (string-index-right s #\#)))
    (if i (string->symbol (substring s (+ i 1) (string-length s))) q)))

(define (module-for-overloads forms)
  ;; the forms of the top level , with those of the begin forms
  (define (top-forms fs)
    (apply append (map (lambda (f) (if (and (pair? f) (eq? (car f) 'begin)) (top-forms (cdr f)) (list f))) fs)))
  (define tops (top-forms forms))
  (define (head? f names) (and (pair? f) (memq (car f) names)))
  (define overloaded (let loop ((fs tops) (names '()))
		       (cond ((null? fs) (reverse names))
			     ((and (overload-form? (car fs)) (not (memq (cadr (car fs)) names)))
			      (loop (cdr fs) (cons (cadr (car fs)) names)))
			     (else (loop (cdr fs) names)))))
  (if (or (null? overloaded) (any (lambda (f) (head? f '(define-library module functor))) tops))
      forms
      (let* ((program-sets (apply append (map cdr (filter (lambda (f) (head? f '(import))) tops))))
	     ;; each import set with its value bindings , in the order of the imports (the last one wins)
	     (sets (map (lambda (s) (cons s (or (import-set-values s) '())))
			(append default-import-sets program-sets)))
	     (providers (lambda (n) (filter (lambda (sv) (assq n (cdr sv))) sets)))
	     (imported (filter (lambda (n) (pair? (providers n))) overloaded))
	     (renamed (filter (lambda (n) (any (lambda (sv) (not (eq? n (unqualified (cdr (assq n (cdr sv)))))))
					       (providers n)))
			      imported)))
	(cond ((null? imported) forms)
	      ((pair? renamed)
	       (display "overload of an imported name renamed by its import , not put in a module : " stderr)
	       (write renamed stderr) (newline stderr)
	       forms)
	      (else
	       (let ()
		 ;; the library of the original name : the last import set that gives it
		 (define (library-of n) (import-set-library (car (car (last-pair (providers n))))))
		 (define (rewrite-set s)
		   (let* ((v (cdr (or (assoc s sets) (cons s '()))))
			  (excluded (filter (lambda (n) (assq n v)) imported)))
		     (if (null? excluded) s `(except ,s ,@excluded))))
		 (define (rewrite-overload f)
		   (let ((k (car f)) (n (cadr f)) (args (cddr f)))
		     (if (not (memq n imported))
			 f
			 (let ((lib (library-of n)))
			   (cond ((memq k overload-forms)
				  (if (or (= (length args) 2)
					  (and (= (length args) 3) (not (library-name? (car args)))))
				      `(,k ,n ,lib ,@args)
				      f))
				 ((memq k overload-forms-previous) (if (null? args) `(,k ,n ,lib) f))
				 ((assq k overload-forms-new) => (lambda (p) (if (null? args) `(,(cdr p) ,n ,lib) f)))
				 ((memq k overload-forms-annot) (if (= (length args) 1) `(,k ,n ,@args ,lib) f))
				 (else f))))))
		 (define (rewrite f)
		   (cond ((head? f '(import)) `(import ,@(map rewrite-set (cdr f))))
			 ((head? f '(begin)) `(begin ,@(map rewrite (cdr f))))
			 ((overload-form? f) (rewrite-overload f))
			 (else f)))
		 (list `(module scheme-plus-program ()
			  (import ,@(map rewrite-set default-import-sets))
			  ,@(map rewrite forms)))))))))


;; In Guile <- and := only assign (in Racket they define a name not yet bound) : an assignment to a name that is
;; defined nowhere in the program (nor in Guile , nor in Scheme+) is reported on stderr , the definition is written
;; with <+ (or define , declare). The test is made on the whole file : a name bound anywhere in it (definition ,
;; parameter , variable of a let or a do ...) is accepted , and a variable of an imported module of the program can not be
;; known : it is a warning , the conversion is made.

(define assignment-operators-first '(<- ← := :=> <v ⇜)) ; (<- target ... expr)
(define assignment-operators-last '(-> → |=:| v> ⇝)) ; (-> expr target ...)

(define (formals->names f) ; the names of formal parameters , with #:optional #:key #:rest and (name default)
  (cond ((symbol? f) (list f))
	((pair? f) (append (formals->names (car f)) (formals->names (cdr f))))
	(else '())))

(define (bound-names forms)
  (define names (make-hash-table))
  (define (add! l) (for-each (lambda (n) (when (symbol? n) (hash-set! names n #t))) l))
  (define (bindings->names bs) ; ((x e) ...) or (((a b) e) ...)
    (if (list? bs)
	(apply append (map (lambda (b) (if (pair? b) (formals->names (car b)) (formals->names b))) bs))
	'()))
  (let walk ((x forms))
    (when (pair? x)
      (let ((head (car x)) (args (cdr x)))
	(when (and (symbol? head) (pair? args))
	  (case head
	    ((define define* define-values define-syntax define-public define-macro def defvar <+ ⥆ :+ declare
	      define-syntax-rule define-record-type define-inline)
	     (add! (formals->names (if (memq head '(declare)) args (car args)))))
	    ((+> |+:| ⥅) (add! (formals->names (cdr args))))
	    ((lambda lambda* λ lambda+ case-lambda)
	     (if (eq? head 'case-lambda)
		 (for-each (lambda (c) (when (pair? c) (add! (formals->names (car c))))) args)
		 (add! (formals->names (car args)))))
	    ((let let* letrec letrec* let-values let*-values letrec-values do)
	     (if (symbol? (car args)) ; named let
		 (begin (add! (list (car args)))
			(when (pair? (cdr args)) (add! (bindings->names (cadr args)))))
		 (add! (bindings->names (car args)))))
	    (else #f))))
      (walk (car x))
      (walk (cdr x))))
  names)

;; the names of the libraries of CHICKEN that a program has (R7RS and (chicken base)) and of (Scheme+) , in a table made
;; at the first call : CHICKEN has no module introspection as Guile ((module-variable (resolve-module '(guile)) name)) ;
;; (environment lib) loads the import library of lib , then its exports are read
(define known-names #f)

(define known-libraries
  '((scheme base) (scheme case-lambda) (scheme char) (scheme complex) (scheme cxr) (scheme eval) (scheme file)
    (scheme inexact) (scheme lazy) (scheme process-context) (scheme read) (scheme write) (chicken base) (Scheme+)))

(define (known-binding? name)
  (unless known-names
    (set! known-names (make-hash-table))
    (for-each (lambda (lib)
		(guard (e (#t #f))
		  (environment lib)
		  (let ((m (##sys#find-module (##sys#resolve-module-name lib #f) #f)))
		    (when m
		      (call-with-values (lambda () (##sys#module-exports m))
			(lambda (e value-exports syntax-exports)
			  (for-each (lambda (b) (hash-set! known-names (car b) #t))
				    (append value-exports syntax-exports))))))))
	      known-libraries))
  (hash-ref known-names name #f))

(define (check-assignments forms parser)
  (define names (bound-names forms))
  (define reported (make-hash-table))
  (define (check! target form)
    (for-each (lambda (n)
		(when (and (symbol? n)
			   (not (hash-ref names n #f))
			   (not (known-binding? n))
			   (not (hash-ref reported n #f)))
		  (hash-set! reported n #t)
		  (display parser stderr)
		  (display " : warning : " stderr)
		  (write n stderr)
		  (display " is assigned but defined nowhere in the program , in : " stderr)
		  (write form stderr) (newline stderr)
		  (display "  (in CHICKEN <- and := only assign : define it with <+ , define or declare)" stderr)
		  (newline stderr)))
	      (cond ((symbol? target) (list target))
		    ((and (list? target) (pair? target) (not (eq? (car target) '$bracket-apply$))
			  (and-map symbol? target))
		     target) ; (a b ...) of values
		    (else '()))))
  (let walk ((x forms))
    (when (pair? x)
      (when (and (symbol? (car x)) (list? x) (>= (length x) 3))
	(cond ((memq (car x) assignment-operators-first)
	       (for-each (lambda (t) (check! t x)) (reverse (cdr (reverse (cdr x))))))
	      ((memq (car x) assignment-operators-last)
	       (for-each (lambda (t) (check! t x)) (cddr x)))))
      (unless (memq (car x) '(quote quasiquote syntax quasisyntax))
	(walk (car x))
	(walk (cdr x))))))


;; the header of the file : spaces and comments , a shebang (#!...guile... !#) kept in the output , the directives
;; #!curly-infix , #lang reader SRFI-105 (or SRFI-110) , #reader SRFI-105 (or SRFI-110) (a file written for Racket)
;; skipped (as by curly-infix2prefix4racket.rkt of SRFI 105 and of SRFI 110 : at the beginning of the file ,
;; #!curly-infix does not change the reading of the sweet-expressions) , #!r6rs.
;; Returns two values : the text after the header , and #t when the directive #!r6rs has been read.
(define (skip-header text)
  (define header-line
    (make-regexp (string-append "^([[:space:]]+|;[^\n]*\n"
				"|#!curly-infix[[:blank:]]*\n"
				"|#lang reader SRFI-1(05|10)[^\n]*\n"
				"|#reader SRFI-1(05|10)[^\n]*\n)")))
  (define r6rs (make-regexp "^#!r6rs[[:blank:]]*\n"))
  (define racket-shebang (make-regexp "^#![^\n]*racket[^\n]*\n"))
  (define directive (make-regexp "^#!(curly-infix|sweet|no-sweet|fold-case|no-fold-case)[[:blank:]\n;]"))
  (let loop ((t text) (r6rs? #f))
    (cond ((regexp-exec header-line t)
	   => (lambda (m) (loop (substring t (match:end m 0)) r6rs?)))
	  ((regexp-exec racket-shebang t) ; a file written for Racket : the line is kept as a comment
	   => (lambda (m)
		(display ";; " stdout)
		(display (match:substring m 0) stdout)
		(loop (substring t (match:end m 0)) r6rs?)))
	  ((and (string-prefix? "#!" t) ; the first line of a CHICKEN script (#!/usr/bin/env csi -s) is kept ; CHICKEN
		(not (regexp-exec directive t)) ; reads #! followed by a space or a / as a line comment
		(not (string-prefix? "#!r6rs" t)))
	   (let ((end (or (string-index t #\newline) (- (string-length t) 1))))
	     (display (substring t 0 (+ end 1)) stdout)
	     (loop (substring t (+ end 1)) r6rs?)))
	  ((regexp-exec r6rs t)
	   => (lambda (m)
		(display "Detected R6RS code: #!r6rs" stderr) (newline stderr) (newline stderr)
		(loop (substring t (match:end m 0)) #t)))
	  (else (values t r6rs?)))))


(define (count-lines s)
  (let loop ((i 0) (n 0))
    (cond ((= i (string-length s)) n)
	  ((char=? (string-ref s i) #\newline) (loop (+ i 1) (+ n 1)))
	  (else (loop (+ i 1) n)))))

  ) ; end begin
) ; end library
