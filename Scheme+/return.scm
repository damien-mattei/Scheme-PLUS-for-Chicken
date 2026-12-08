;; Translated from Scheme+ for Guile (return.scm) for CHICKEN , then edited by hand (hand-edited.txt).

;; Translated from Scheme+ for Racket (return.rkt) for Guile.

(define-library (Scheme+ return)

  (import
	(except (scheme base) case cond do unless when)
	(scheme write)
	(except (chicken base) foldl unless when)
	(Scheme+ chicken-compat))

  (export
	return
	return-rec
	current-return ; the continuations of the innermost def or lambda+ being called (used by def , def-function , lambda+)
	current-return-rec
	uses-symbol? ; used by def , def-function , lambda+ and for-next-step at expansion time
	escape-syntax)

  (begin

(define err-string "can only be used inside def or lambda+")

;; CHICKEN has no syntax parameters (Racket and Guile make return and return-rec with them). def and lambda+ bind return
;; and return-rec with inject (ir-macro-transformer) on their body : a return written in the body is this binding (a
;; local macro that calls the continuation , escape-syntax). But a return written in the template of another macro used in the body is this global one : so
;; def and lambda+ also put their continuation in the parameters current-return and current-return-rec , and the global
;; return calls it , as the syntax parameter of Racket and Guile would do (the same results on the cases of def , nested
;; def and macros). Out of def and lambda+ the parameter is #f : an error , when the return is called (as in Racket and
;; Guile).

(define current-return (make-parameter #f))
(define current-return-rec (make-parameter #f))

(define-syntax return-rec
  (syntax-rules ()
     ((_) (return-rec (if #f #f))) ; a continuation of CHICKEN takes one value at least
     ((_ v ...)
      (let ((k (current-return-rec)))
	(if k
	    (k v ...)
	    (error "return-rec: can only be used inside def")))))) ; def+ and rec+ are deprecated

(define-syntax return
  (syntax-rules ()
     ((_) (return (if #f #f))) ; a continuation of CHICKEN takes one value at least
     ((_ v ...)
      (let ((k (current-return)))
	(if k
	    (k v ...)
	    (error (string-append "return: " err-string)))))))

;; (escape-syntax name k) , at expansion time : the binding of let-syntax that makes (name v ...) the call of the
;; continuation k , and (name) its call with an unspecified value : CHICKEN does not accept a continuation of call/cc
;; called without value (Guile does). The name is a macro , as the return of Racket and Guile (a syntax parameter).
(define (escape-syntax name k)
  `(,name (syntax-rules ()
	    ((x) (,k (if #f #f)))
	    ((x . vs) (,k . vs)))))

;; is the symbol sym in the datum d (the body of a def , with the names of the identifiers : strip-syntax) ?
(define (uses-symbol? sym d)
  (cond ((eq? d sym) #t)
	((pair? d) (or (uses-symbol? sym (car d))
		       (uses-symbol? sym (cdr d))))
	((vector? d) (uses-symbol? sym (vector->list d)))
	(else #f)))

  ) ; end begin
) ; end library
