;; Translated from Scheme+ for Guile (lambda-x.scm) for CHICKEN.

;; Translated from Scheme+ for Racket (lambda-x.rkt) for Guile.

;; DEPRECATED (Scheme+ 18.0) : lambda-x (named lambda+ before) is kept for the compatibility with old programs but it is no more documented
;; nor improved. Its infix parsing is done at expansion time ($nfx$-rec) and knows only the procedures of Racket ,
;; not those of the program. Use lambda with the curly brackets { } : (lambda (x) {x * 2 + 1})

(define-library (Scheme+ lambda-x)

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
	(Scheme+ return)
	(Scheme+ nfx))

  (export
	lambda-x)

  (begin

  (import-for-syntax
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
	(except (chicken syntax) syntax)
	(Scheme+ chicken-compat)
	(Scheme+ return)
	(Scheme+ nfx)
	(Scheme+ syntax-case))

	

	


	;; (define foo (lambda-x () 7))
	;; (foo)
	;; 7

	;; > (define foo (lambda-x () (return (3 * 5 + 2))
	;;                        'not_good))
	;; (define foo (lambda-x () (return (3 * 5 + 2)) 'not_good))
	;; #<eof>
	;; > (foo)
	;; (foo)
	;; 17
	;; #<eof>
	(define-syntax lambda-x
	  (syntax-case-transformer (lambda (stx)
  	    (syntax-case stx ()
	      ;; formals can be a list of arguments, a list with a rest argument or only a rest argument
	      ;; (lambda-x (a b . L) ...)  (lambda-x L ...)  (lambda-x () ...)
	      ((_ <formals> <body> <body>* ...)

	       (syntax (lambda <formals>
		   (call/cc
		    (lambda (ret-id) ;(#,ret-id)
		      ;; In the body we adjust the 'return' keyword so that calls
		      ;; to 'return' are replaced with calls to the escape
		      ;; continuation.
		      (syntax-parameterize
		       ([return (syntax-rules ()
				  [(return vals (... ...))
				   (ret-id vals (... ...))])])
		       ($nfx$-rec <body>)
		       ($nfx$-rec <body>*)
		       ...))))))))))

	


 ; end module


;; > (define loo (lambda-x ()
;;                        ((lambda-x () 3))))                
;; (define loo (lambda-x () ((lambda-x () 3))))
;; #<eof>
;; > (loo)
;; (loo)
;; 3

;; > (define x 3)

;; (define x 3)

;; #<eof>
;; > (define foo (rec bar (lambda-x ()
;;                     (when (< x 5)
;;                       (set! x (+ x 1))
;;                       (display "super!")(newline)
;;                       (bar))
;;                     (display "returning") (newline)
;;                     (return 17)
;;                     'not_good)))


;; (define foo
;;   (rec
;;    bar
;;    (lambda-x
;;     ()
;;     (when (< x 5) (set! x (+ x 1)) (display "super!") (newline) (bar))
;;     (display "returning")
;;     (newline)
;;     (return 17)
;;     'not_good)))


;; #<eof>
;; > (foo)


;; (foo)
;; super!
;; super!
;; returning
;; returning
;; returning
;; 17

;; #<eof>
;; >

  ) ; end begin
) ; end library
