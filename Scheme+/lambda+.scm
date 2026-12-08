;; Translated from Scheme+ for Guile (lambda+.scm) for CHICKEN , then edited by hand (hand-edited.txt).

;; Translated from Scheme+ for Racket (lambda+.rkt) for Guile.

;; lambda+ : a lambda with return. The infix is written as everywhere between { } and converted by the reader at the
;; reading (lambda-x , the lambda+ of before , converts also its body at the expansion with $nfx$-rec).

(define-library (Scheme+ lambda+)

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
	(Scheme+ return))

  (export
	lambda+)

  (begin

	

	


	;; (define foo (lambda+ () 7))
	;; (foo)
	;; 7

	;; > (define foo (lambda+ () (return {3 * 5 + 2})
	;;                        'not_good))
	;; > (foo)
	;; 17

	;; the symbol sym is written in the datum d (the body of a lambda+) : the call/cc of return is made only when
	;; return is used (a return produced by another macro of the body is not seen)
;; uses-symbol? (of (Scheme+ return)) runs at expansion time
	(import-for-syntax (only (Scheme+ return) uses-symbol? escape-syntax))

	(define-syntax lambda+
	  (ir-macro-transformer
	   (lambda (form inject compare)
	     (let ((formals (cadr form))
		   (body (cddr form)))
	       (if (not (uses-symbol? 'return (strip-syntax body)))
		   ;; without return in its body : a lambda , no call/cc
		   `(lambda ,formals ,@body)
		   ;; formals can be a list of arguments, a list with a rest argument or only a rest argument
		   ;; (lambda+ (a b . L) ...)  (lambda+ L ...)  (lambda+ () ...)
		   ;; return is the continuation (inject : the return written in the body) , and the parameter
		   ;; current-return for a return written in the template of another macro of the body
		   (let ((ret (inject 'return)))
		     `(lambda ,formals
			(call/cc
			 (lambda (ret-id)
			   (parameterize ((current-return ret-id))
			     (let-syntax (,(escape-syntax ret 'ret-id))
			       ,@body)))))))))))

 ; end module

  ) ; end begin
) ; end library
