;; Translated from Scheme+ for Guile (conjunction.scm) for CHICKEN.

;; Translated from Scheme+ for Racket (conjunction.rkt) for Guile.

(define-library (Scheme+ conjunction)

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
	(Scheme+ chicken-compat))

  (export
	&&)

  (begin

	

	(define (&& f . r)
	     
	   (cond ((null? r) f)
		 (f (apply && r))
		 (else #f)))
	



 ;  end library

  ) ; end begin
) ; end library
