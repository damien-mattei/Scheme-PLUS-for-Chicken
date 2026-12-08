;; Translated from Scheme+ for Guile (modulo.scm) for CHICKEN.

;; Translated from Scheme+ for Racket (modulo.rkt) for Guile.



(define-library (Scheme+ modulo)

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
	%
	orig-%)

  (begin


  


  (define % modulo)
  (define orig-% modulo)
  




 ;  end library

  ) ; end begin
) ; end library
