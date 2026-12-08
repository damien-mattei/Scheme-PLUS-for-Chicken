;; Translated from Scheme+ for Guile (increment.scm) for CHICKEN.

;; Translated from Scheme+ for Racket (increment.rkt) for Guile.



(define-library (Scheme+ increment)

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
	(except (chicken base) add1 foldl unless when)
	(chicken syntax)
	(Scheme+ chicken-compat))

  (export
	incf
	add1)

  (begin

  
    


;; increment variable
;; this is different than add1 in DrRacket
(define-syntax incf
  (syntax-rules ()
    ((_ x)   (begin (set! x (+ x 1))
		    x))))

(define-syntax add1
  (syntax-rules ()
    ((_ x)   (+ x 1))))




 ; end library

  ) ; end begin
) ; end library
