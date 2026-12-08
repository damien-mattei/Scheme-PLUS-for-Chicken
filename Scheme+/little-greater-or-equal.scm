;; Translated from Scheme+ for Guile (little-greater-or-equal.scm) for CHICKEN.

;; Translated from Scheme+ for Racket (little-greater-or-equal.rkt) for Guile.



(define-library (Scheme+ little-greater-or-equal)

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
	≤
	≥)

  (begin


  

  ;; {3 ≤ 4}
  ;; #t

  ;; {3 ≤ 4 ≤ 5}
  ;; #t
  (define ≤ <=)

  (define ≥ >=)

  ) ; end begin
) ; end library
