;; chicken-compat.scm
;; CHICKEN Scheme version (CHICKEN 6)
;; The modules of Scheme+ for CHICKEN are translated from Scheme+ for Guile , itself translated from Scheme+ for Racket.
;; This library gives them the forms and procedures of racket/base and of Guile they use and that CHICKEN does not have ,
;; or has with another meaning :
;;
;; - when , unless , cond , case and do with internal definitions in their bodies (as in Racket and Guile : CHICKEN
;;   refuses a define in their bodies) ;
;; - foldl with the order of the arguments of Racket : the procedure receives the element then the accumulator (the foldl
;;   of CHICKEN gives the accumulator first) ;
;; - the procedures of racket/base missing in CHICKEN (rest , empty? , displayln , eprintf , list* , andmap , ...) ;
;; - exact->inexact and inexact->exact (R5RS , no more in CHICKEN 6) ;
;; - the hash tables with the Racket names (make-hash , hash-ref with a default that can be a procedure , hash-set! ,
;;   hash-has-key? , hash-keys) and with the Guile names (hashq-ref , hashq-set! , make-weak-key-hash-table) , on the
;;   hash tables of SRFI 69 ;
;; - the exceptions of Racket (with-handlers , exn:fail? , exn-message) , on guard , and raise-exception of Guile ;
;; - the syntax procedures of Racket used by the parser (syntax? , syntax-e , syntax->list , raise-syntax-error) : the
;;   macros of CHICKEN receive plain data , the identifiers are symbols ;
;; - the regular expressions of Racket (regexp , regexp-match) and of Guile (make-regexp , regexp-exec ,
;;   match:substring , match:end , match:count) , on irregex ;
;; - the flonum and fixnum operations with their Racket names (fl+ , fxquotient , ...) : CHICKEN names them fp+ , fx/ ...
;;   and its fp+ takes two arguments , the fl+ of Racket any number ;
;; - the arrays of SRFI 25 (no egg for CHICKEN 6) : shape , make-array , array? , array-rank , array-start , array-end ,
;;   array-ref and array-set! , the indexes given one by one or in a vector ;
;; - the bitwise operations of Guile (logand , logior , logxor , lognot , ash) , and getenv , force-output of Guile ;
;; - λ and define-syntax-rule (in Racket and Guile , not in CHICKEN) , quote-syntax (Racket , Guile).
;;
;; CHICKEN has already (not given here) : add1 , sub1 , void , rec , format (a string as first argument or #f : it
;; returns a string) , printf , fprintf , the bitwise operations of Racket , string->keyword , let-values , foldr , sort ,
;; flatten , and the names of SRFI 1 (first ... , last , every , any , fold) , imported from (srfi 1) by the modules that
;; use them.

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


(define-library (Scheme+ chicken-compat)

  (import (except (scheme base) when unless cond case do)
	  (rename (only (scheme base) cond case do) (cond base-cond) (case base-case) (do base-do))
	  (scheme case-lambda)
	  (scheme char)
	  (scheme inexact)
	  (scheme write)
	  (scheme process-context)
	  (except (chicken base) when unless foldl)
	  (only (chicken syntax) strip-syntax)
	  (only (chicken format) format fprintf)
	  (only (chicken port) make-output-port port-position)
	  (only (chicken bitwise) bitwise-and bitwise-ior bitwise-xor bitwise-not arithmetic-shift)
	  (only (chicken flonum) fp+ fp- fp* fp/ fp< fp> fp<= fp>= fp= fpabs fpsqrt fpexp fplog fpsin fpcos fptan fpasin
		fpacos fpatan fpfloor fpceiling fptruncate fpexpt fpmin fpmax fpneg)
	  (only (chicken fixnum) fx/ fxrem fxmod)
	  (only (chicken irregex) irregex irregex? irregex-search irregex-match-substring irregex-match-end-index
		irregex-match-num-submatches)
	  (only (srfi 1) fold every any cons*)
	  (srfi 69))

  (export when unless cond case do
	  foldl for/fold
	  rest empty empty? displayln eprintf list* andmap ormap and-map void? open-output-nowhere bytes?
	  exact->inexact inexact->exact
	  make-hash hash? hash-ref hash-set! hash-has-key? hash-keys hashq-ref hashq-set! make-weak-key-hash-table
	  with-handlers exn:fail? exn-message raise-exception
	  syntax? syntax-e syntax->list syntax->datum raise-syntax-error quote-syntax
	  procedure-name
	  regexp regexp-match make-regexp regexp-exec match:substring match:end match:count
	  port-next-location raise-read-error raise-read-eof-error
	  fl+ fl- fl* fl/ fl< fl> fl<= fl>= fl= flabs flsqrt flexp fllog flsin flcos fltan flasin flacos flatan flexpt
	  flmin flmax flfloor flceiling flround fltruncate ->fl fx->fl
	  fxabs fxquotient fxremainder fxmodulo
	  shape make-array array? array-rank array-start array-end array-ref array-set!
	  logand logior logxor lognot ash getenv force-output
	  λ define-syntax-rule)

  (begin

;; ---------- forms with internal definitions in their bodies

(define-syntax when
  (syntax-rules ()
    ((_ test body ...) (if test (let () body ...)))))

(define-syntax unless
  (syntax-rules ()
    ((_ test body ...) (if test #f (let () body ...)))))

(define-syntax cond
  (syntax-rules (else =>)
    ((_) (if #f #f))
    ((_ (else body ...)) (let () body ...))
    ((_ (test => receiver) clause ...)
     (let ((t test)) (if t (receiver t) (cond clause ...))))
    ((_ (test) clause ...)
     (or test (cond clause ...)))
    ((_ (test body ...) clause ...)
     (if test (let () body ...) (cond clause ...)))))

(define-syntax case
  (syntax-rules (else =>)
    ((_ key clause ...)
     (let ((k key)) (case-key k clause ...)))))

(define-syntax case-key
  (syntax-rules (else =>)
    ((_ k) (if #f #f))
    ((_ k (else => receiver)) (receiver k))
    ((_ k (else body ...)) (let () body ...))
    ((_ k ((datum ...) => receiver) clause ...)
     (if (memv k '(datum ...)) (receiver k) (case-key k clause ...)))
    ((_ k ((datum ...) body ...) clause ...)
     (if (memv k '(datum ...)) (let () body ...) (case-key k clause ...)))))

(define-syntax do
  (syntax-rules ()
    ((_ ((var init step ...) ...) (test expr ...) command ...)
     (let loop ((var init) ...)
       (if test
	   (let () (if #f #f) expr ...)
	   (begin
	     (let () (if #f #f) command ...)
	     (loop (do-step var step ...) ...)))))))

(define-syntax do-step
  (syntax-rules ()
    ((_ var) var)
    ((_ var step) step)))


;; ---------- lists

;; (foldl proc init lst ...) of Racket : proc receives the elements then the accumulator , as fold of SRFI 1
(define foldl fold)

;; (for/fold ((acc init)) ((e lst)) body ...) : the only form of for/fold used , one accumulator and one list
(define-syntax for/fold
  (syntax-rules ()
    ((_ ((acc init)) ((e lst)) body ...)
     (fold (lambda (e acc) body ...) init lst))))

(define (rest lst) (cdr lst))
(define empty '())
(define (empty? x) (null? x))
(define list* cons*)
(define andmap every)
(define ormap any)
(define and-map every) ; Guile


;; ---------- output

(define (displayln x . port) (apply display x port) (apply newline port))
(define (eprintf form . args) (display (apply format #f form args) (current-error-port)))
(define (open-output-nowhere) (make-output-port (lambda (s) #t) (lambda () #t)))
(define (void? x) (eq? x (void)))
(define (bytes? x) (bytevector? x))
(define (force-output . port) (apply flush-output port)) ; Guile


;; ---------- numbers

(define (exact->inexact x) (inexact x))
(define (inexact->exact x) (exact x))


;; ---------- hash tables : make-hash is an equal?-based mutable table as in Racket ; the default of hash-ref is called
;; when it is a procedure

(define (make-hash . assocs)
  (define h (make-hash-table equal?))
  (when (pair? assocs)
    (for-each (lambda (p) (hash-table-set! h (car p) (cdr p))) (car assocs)))
  h)

(define (hash? x) (hash-table? x))

(define no-value (list 'no-value)) ; a unique object

(define (hash-ref h key . default)
  (define v (hash-table-ref/default h key no-value))
  (cond ((not (eq? v no-value)) v)
	((null? default) (error "hash-ref: no value found for key" key))
	((procedure? (car default)) ((car default)))
	(else (car default))))

(define (hash-set! h key v) (hash-table-set! h key v))
(define (hash-has-key? h key) (hash-table-exists? h key))
(define (hash-keys h) (hash-table-keys h))

;; the hash tables of Guile used by Scheme+ : hashq-ref gives #f (or the default) for a missing key
(define (hashq-ref h key . default) (hash-table-ref/default h key (if (pair? default) (car default) #f)))
(define (hashq-set! h key v) (hash-table-set! h key v))
(define (make-weak-key-hash-table . size) (make-hash-table eq?)) ; not weak : SRFI 69 has no weak tables


;; ---------- exceptions : (with-handlers ((predicate handler) ...) body ...) of Racket

(define-syntax with-handlers
  (syntax-rules ()
    ((_ ((pred handler) ...) body ...)
     (call-with-handlers (list (cons pred handler) ...) (lambda () body ...)))))

(define (handler-of handlers e) ; the handler of the first predicate true for e , or #f
  (let loop ((hs handlers))
    (base-cond ((null? hs) #f)
	       (((caar hs) e) (cdar hs))
	       (else (loop (cdr hs))))))

(define (call-with-handlers handlers thunk)
  (guard (e ((handler-of handlers e) => (lambda (handler) (handler e))))
    (thunk)))

;; every error of CHICKEN is an exn:fail of Racket
(define (exn:fail? e) #t)
(define (exn-message e)
  (if (error-object? e) (error-object-message e) (format #f "~a" e)))

(define (raise-exception e) (raise e)) ; Guile


;; ---------- syntax : a macro of CHICKEN (er-macro-transformer , ir-macro-transformer) receives plain data , the
;; identifiers are symbols ; ir-macro-transformer gives the identifiers of the user renamed (an alias : (eq? x '+) is
;; false , (strip-syntax x) is +) , they must be given back as they are in the expansion (stripped , a local variable of
;; the user is not found any more). A renamed symbol plays the part of a syntax object of Racket , strip-syntax the part
;; of syntax->datum.
;; In Racket , all that a macro receives is a syntax object (a number too) , and the parser converts it with
;; (if (syntax? x) (syntax->datum x) x) : here syntax? is true for all but the procedures , and syntax->datum of a plain
;; datum is the datum itself.

(define (syntax? x) (not (procedure? x)))

;; syntax-e : the name of an identifier , the datum of a literal (the parser uses it only on them)
(define (syntax-e s) (if (symbol? s) (strip-syntax s) s))

;; syntax->datum : the datum , the renamed identifiers back to their names
(define (syntax->datum s) (strip-syntax s))

;; syntax->list : the list itself , #f when it is not a list
(define (syntax->list s) (and (list? s) s))

;; (raise-syntax-error name message [expr [sub-expr]])
(define (raise-syntax-error name message . exprs)
  (apply error (string-append (if name (format #f "~a: " name) "") message) exprs))

;; (quote-syntax datum) : the datum itself
(define-syntax quote-syntax
  (syntax-rules ()
    ((_ datum) 'datum)))


;; ---------- (procedure-name p) of Guile : the name of a procedure (a symbol) , #f when it is anonymous
;; CHICKEN keeps the name in the lambda-info of the procedure : "(foo x)" , "(scheme#car x)" ; the primitives written in C
;; have the name of their C function ("C_plus" for +) : a table gives their Scheme name ; an anonymous procedure is
;; "(? x)" when interpreted , "(a123 x)" when compiled

(define primitive-names ; the procedure itself , its name
  (list (cons + '+) (cons - '-) (cons * '*) (cons / '/) (cons = '=) (cons < '<) (cons > '>) (cons <= '<=) (cons >= '>=)
	(cons expt 'expt) (cons quotient 'quotient) (cons remainder 'remainder) (cons modulo 'modulo)
	(cons abs 'abs) (cons min 'min) (cons max 'max) (cons not 'not) (cons eq? 'eq?) (cons eqv? 'eqv?)
	(cons equal? 'equal?) (cons sqrt 'sqrt) (cons exp 'exp) (cons log 'log) (cons sin 'sin) (cons cos 'cos)
	(cons tan 'tan) (cons atan 'atan) (cons exact 'exact) (cons inexact 'inexact) (cons floor 'floor)
	(cons ceiling 'ceiling) (cons round 'round) (cons truncate 'truncate)
	(cons bitwise-and 'bitwise-and) (cons bitwise-ior 'bitwise-ior) (cons bitwise-xor 'bitwise-xor)
	(cons bitwise-not 'bitwise-not) (cons arithmetic-shift 'arithmetic-shift)))

(define (anonymous-name? s) ; ? , or a123 (a name made by the compiler)
  (or (string=? s "?")
      (and (> (string-length s) 1) (char=? (string-ref s 0) #\a)
	   (let loop ((i 1))
	     (or (= i (string-length s))
		 (and (char-numeric? (string-ref s i)) (loop (+ i 1))))))))

(define (procedure-name p)
  (let ((known (assq p primitive-names)))
    (if known
	(cdr known)
	(let ((info (##sys#lambda-info p)))
	  (and info
	       (let* ((str (##sys#lambda-info->string info))
		      (n (string-length str)))
		 (and (> n 1) (char=? (string-ref str 0) #\()
		      (let* ((end (let loop ((i 1)) ; the end of the first word
				    (if (or (= i n) (memv (string-ref str i) '(#\space #\)))) i (loop (+ i 1)))))
			     (word (substring str 1 end))
			     (sharp (let loop ((i (- (string-length word) 1))) ; after module# : the name
				      (cond ((< i 0) #f) ((char=? (string-ref word i) #\#) i) (else (loop (- i 1))))))
			     (name (if sharp (substring word (+ sharp 1)) word)))
			(and (not (anonymous-name? name)) (> (string-length name) 0)
			     (string->symbol name))))))))))


;; ---------- regular expressions , on irregex

;; Racket : (regexp-match (regexp str) s) gives the list of the matched strings (#f for a group not matched) or #f
(define (regexp str) (irregex str))
(define (regexp-match rx s)
  (let ((m (irregex-search (if (string? rx) (irregex rx) rx) s)))
    (and m
	 (let loop ((i (irregex-match-num-submatches m)) (acc '()))
	   (if (< i 0) acc (loop (- i 1) (cons (irregex-match-substring m i) acc)))))))

;; Guile : (regexp-exec rx str [start]) gives a match or #f
(define (make-regexp str . flags) (irregex str))
(define (regexp-exec rx str . start)
  (if (pair? start)
      (irregex-search rx str (car start))
      (irregex-search rx str)))
(define (match:substring m . n) (irregex-match-substring m (if (pair? n) (car n) 0)))
(define (match:end m . n) (irregex-match-end-index m (if (pair? n) (car n) 0)))
(define (match:count m) (+ 1 (irregex-match-num-submatches m)))


;; ---------- ports : (port-next-location port) gives the line (from 1) , the column (from 0) and the position (from 1)
;; as in Racket ; CHICKEN does not count the position : #f

(define (port-next-location port)
  (call-with-values (lambda () (port-position port))
    (lambda (line column) (values line column #f))))

;; errors of the reader (syntax/readerr of Racket)
(define (raise-read-error message source line column position span . rest)
  (error (string-append (if source (format #f "~a:~a:~a: " source line column) "") message)))
(define (raise-read-eof-error message source line column position span)
  (error (string-append (if source (format #f "~a:~a:~a: " source line column) "") message)))


;; ---------- flonums with the names of racket/flonum : the arithmetic and the comparisons take any number of arguments ,
;; as in Racket ; two arguments go straight to the operation of CHICKEN

(define fl+
  (case-lambda
    ((a b) (fp+ a b))
    ((a) a)
    (() 0.0)
    ((a b . r) (apply fl+ (fp+ a b) r))))

(define fl*
  (case-lambda
    ((a b) (fp* a b))
    ((a) a)
    (() 1.0)
    ((a b . r) (apply fl* (fp* a b) r))))

(define fl-
  (case-lambda
    ((a b) (fp- a b))
    ((a) (fpneg a))
    ((a b . r) (apply fl- (fp- a b) r))))

(define fl/
  (case-lambda
    ((a b) (fp/ a b))
    ((a) (fp/ 1.0 a))
    ((a b . r) (apply fl/ (fp/ a b) r))))

(define (comparison fp-op) ; (op a b c ...) : (op a b) and (op b c) ...
  (case-lambda
    ((a b) (fp-op a b))
    ((a) #t)
    ((a b . r) (and (fp-op a b) (apply (comparison fp-op) b r)))))

(define fl< (comparison fp<))
(define fl> (comparison fp>))
(define fl<= (comparison fp<=))
(define fl>= (comparison fp>=))
(define fl= (comparison fp=))

(define flmin
  (case-lambda
    ((a b) (fpmin a b))
    ((a) a)
    ((a b . r) (apply flmin (fpmin a b) r))))

(define flmax
  (case-lambda
    ((a b) (fpmax a b))
    ((a) a)
    ((a b . r) (apply flmax (fpmax a b) r))))

(define flabs fpabs)
(define flsqrt fpsqrt)
(define flexp fpexp)
(define fllog fplog)
(define flsin fpsin)
(define flcos fpcos)
(define fltan fptan)
(define flasin fpasin)
(define flacos fpacos)
(define flatan fpatan)
(define flexpt fpexpt)
(define flfloor fpfloor)
(define flceiling fpceiling)
;; the fpround of CHICKEN rounds 2.5 to 3.0 , the flround of Racket to the even number 2.0 , as round of R7RS
(define (flround x) (round x))
(define fltruncate fptruncate)
(define (->fl x) (inexact x))
(define (fx->fl x) (inexact x))

;; ---------- fixnums : the names of racket/fixnum that CHICKEN does not have (fx+ , fx< ... are in (chicken fixnum))
(define (fxabs x) (abs x))
(define fxquotient fx/)
(define fxremainder fxrem)
(define fxmodulo fxmod)


;; ---------- bitwise operations of Guile
(define logand bitwise-and)
(define logior bitwise-ior)
(define logxor bitwise-xor)
(define lognot bitwise-not)
(define ash arithmetic-shift)

;; the environment of Guile
(define (getenv name) (get-environment-variable name))


;; ---------- the arrays of SRFI 25 (no egg for CHICKEN 6) : a subset , the arrays of any rank stored by rows in a vector
;; (shape lo1 hi1 lo2 hi2 ...) gives the bounds ; (make-array shape [fill]) ; the indexes of array-ref and array-set!
;; are given one by one or in a vector , array-set! takes the value after the indexes as in Racket

(define-record-type <array>
  (%make-array lows highs data)
  array?
  (lows array-lows)
  (highs array-highs)
  (data array-data))

(define (shape . bounds) ; a list (lo1 hi1 lo2 hi2 ...) , checked
  (unless (even? (length bounds)) (error "shape: an even number of bounds is required" bounds))
  bounds)

(define (shape-lows s) (if (null? s) '() (cons (car s) (shape-lows (cddr s)))))
(define (shape-highs s) (if (null? s) '() (cons (cadr s) (shape-highs (cddr s)))))

(define (make-array s . fill)
  (let* ((lows (shape-lows s))
	 (highs (shape-highs s))
	 (size (apply * (map - highs lows))))
    (%make-array (list->vector lows) (list->vector highs)
		 (if (pair? fill) (make-vector size (car fill)) (make-vector size)))))

(define (array-rank a) (vector-length (array-lows a)))
(define (array-start a k) (vector-ref (array-lows a) k))
(define (array-end a k) (vector-ref (array-highs a) k))

(define (array-index a indexes) ; the position in the data vector of the indexes (a list)
  (let ((lows (array-lows a)) (highs (array-highs a)))
    (unless (= (length indexes) (vector-length lows))
      (error "array: wrong number of indexes" indexes))
    (let loop ((k 0) (is indexes) (pos 0))
      (if (null? is)
	  pos
	  (let ((i (car is)) (lo (vector-ref lows k)) (hi (vector-ref highs k)))
	    (unless (and (exact-integer? i) (<= lo i) (< i hi))
	      (error "array: index out of range" i))
	    (loop (+ k 1) (cdr is) (+ (* pos (- hi lo)) (- i lo))))))))

(define (indexes-list indexes) ; the indexes one by one or in a vector
  (if (and (= (length indexes) 1) (vector? (car indexes)))
      (vector->list (car indexes))
      indexes))

(define (array-ref a . indexes)
  (vector-ref (array-data a) (array-index a (indexes-list indexes))))

(define (array-set! a . indexes-and-value)
  (let* ((rev (reverse indexes-and-value))
	 (value (car rev))
	 (indexes (reverse (cdr rev))))
    (vector-set! (array-data a) (array-index a (indexes-list indexes)) value)))


;; ---------- forms of Racket and Guile

(define-syntax λ
  (syntax-rules ()
    ((_ . rest) (lambda . rest))))

(define-syntax define-syntax-rule
  (syntax-rules ()
    ((_ (name . pattern) template)
     (define-syntax name (syntax-rules () ((_ . pattern) template))))))

  ) ; end begin
) ; end library
