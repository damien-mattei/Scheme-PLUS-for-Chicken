;; Translated from Scheme+ for Guile (int.scm) for CHICKEN.

;; Translated from Scheme+ for Racket (int.rkt) for Guile.

(define-library (Scheme+ int)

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
	int)

  (begin


  


;; (int -3.7)
;; -3
(define (int x)
  (inexact->exact (truncate x)))

  ) ; end begin
) ; end library
