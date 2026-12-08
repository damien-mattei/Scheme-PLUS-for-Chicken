;; chicken-writer.scm

;; CHICKEN Scheme version

;; The writer of the converted code , shared by the converters of Scheme+ for CHICKEN (curly-infix2prefix4chicken.scm ,
;; SRFI 105 , and sweet-infix2prefix4chicken.scm , SRFI 110) : pretty-print of CHICKEN , with the shortest flonums.
;; CHICKEN writes a flonum with 15 digits (flonum-print-precision) : -3.331703861009889e-8 would be written
;; -3.33170386100989e-08 , another number ; with 17 digits 0.1 would be written 0.10000000000000001. A flonum is written
;; as Racket and Guile do : the shortest text that is read as the same number.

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


(define-library (SRFI-105 chicken-writer)

  (import (scheme base)
	  (scheme inexact)
	  (scheme write)
	  (only (chicken base) flonum?)
	  (only (chicken flonum) flonum-print-precision)
	  (only (chicken port) with-output-to-string)
	  (only (chicken pretty-print) pretty-print)
	  (only (srfi 13) string-contains))

  (export write-form)

  (begin

    (define (shortest-flonum-string x)
      (let ((saved (flonum-print-precision)))
	(let loop ((p 1))
	  (flonum-print-precision p)
	  (let ((s (number->string x)))
	    (if (or (>= p 17) (eqv? (string->number s) x))
		(begin (flonum-print-precision saved) s)
		(loop (+ p 1)))))))

    ;; the flonums of a form are replaced by symbols , marker + the text of the flonum , then the marker is removed from
    ;; the text written by pretty-print
    (define flonum-marker "SCHEMEPLUSFLONUM")

    (define (mark-flonums x)
      (cond ((and (flonum? x) (finite? x)) (string->symbol (string-append flonum-marker (shortest-flonum-string x))))
	    ((pair? x) (cons (mark-flonums (car x)) (mark-flonums (cdr x))))
	    ((vector? x) (vector-map mark-flonums x))
	    (else x)))

    (define (remove-marker s)
      (let ((i (string-contains s flonum-marker)))
	(if i
	    (string-append (substring s 0 i) (remove-marker (substring s (+ i (string-length flonum-marker)))))
	    s)))

    ;; write a form of the converted code on the port
    (define (write-form expr port)
      (display (remove-marker (with-output-to-string (lambda () (pretty-print (mark-flonums expr)))))
	       port))

    ))
