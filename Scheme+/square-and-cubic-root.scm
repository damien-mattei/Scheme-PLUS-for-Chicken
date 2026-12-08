;; Translated from Scheme+ for Guile (square-and-cubic-root.scm) for CHICKEN.

;; Translated from Scheme+ for Racket (square-and-cubic-root.rkt) for Guile.

(define-library (Scheme+ square-and-cubic-root)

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
	√
	∛)

  (begin


  


  ;; (√ 2)
  ;; 1.4142135623730951
  (define √ sqrt)

  ;; (∛ 7)
  ;; 1.912931182772389
  (define ∛ (lambda (x) (expt x (/ 1 3))))

  ) ; end begin
) ; end library
