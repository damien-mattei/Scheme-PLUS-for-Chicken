;; run.scm : the tests of the egg of Scheme+ for CHICKEN , run by chicken-install -test (by csi , in the directory tests ,
;; after the installation of the egg) : tests/run-tests.sh --egg , the installed libraries and parsers.
;; 724 checks : 721 pass , the 3 others are known differences of CHICKEN with Racket (README : 2 inexact results , 1 set!
;; that defines a name). The tests succeed (exit code 0) when the failed checks are exactly among these 3 , every failed
;; check is printed , no test failed to be converted , compiled or run , and the test suite of the sweet-expression reader
;; gives its known counts ; else the exit code is 1.

(import (scheme base)
	(scheme write)
	(scheme file)
	(only (chicken base) exit)
	(only (chicken process) system)
	(only (chicken file) create-temporary-file delete-file*)
	(only (chicken io) read-lines)
	(only (srfi 1) every any filter)
	(only (srfi 13) string-prefix? string-contains))

;; the known differences of CHICKEN : the failed checks printed by tests/rackunit.scm
(define known-failures
  '("FAIL : (* (+ 3 1) (- (* 2 (+ 2 1)) (sin 0)))" ; basic : (sin 0) is 0.0
    "FAIL : (p28-generic -4.0 0)" ; test-curly-infix : an inexact result
    "FAIL : ((lambda () (|:=>| p30-new 1)))")) ; test-curly-infix : set! of a name never defined defines it

;; the counts of the test suite of the sweet-expression reader (README)
(define sweet-counts '("455 passed , 0 failed" "448 passed , 7 failed"))

(define output (create-temporary-file "txt"))

(system (string-append "bash run-tests.sh --egg > " output " 2>&1"))

(define lines (call-with-input-file output read-lines))
(delete-file* output)
(for-each (lambda (l) (display l) (newline)) lines)

;; the number of failed checks of a line "name : N checks passed , M failed" , or #f
(define (failed-count line)
  (let ((i (string-contains line " checks passed , ")))
    (and i
	 (let* ((rest (substring line (+ i (string-length " checks passed , ")) (string-length line)))
		(n (string->number (car (string-split rest)))))
	   n))))

(define (string-split s)
  (let loop ((chars (string->list s)) (word '()) (words '()))
    (cond ((null? chars) (reverse (if (null? word) words (cons (list->string (reverse word)) words))))
	  ((char=? (car chars) #\space) (loop (cdr chars) '() (if (null? word) words (cons (list->string (reverse word)) words))))
	  (else (loop (cdr chars) (cons (car chars) word) words)))))

(define fail-lines (filter (lambda (l) (string-prefix? "FAIL : " l)) lines))
(define counted (apply + (filter number? (map failed-count lines))))
(define unknown (filter (lambda (l) (not (member l known-failures))) fail-lines))
(define broken (filter (lambda (l) (or (string-prefix? "Error" l)
				       (string-contains l ": conversion failed")
				       (string-contains l ": compilation failed")
				       (string-contains l "not found in the PATH")))
		       lines))
(define sweet-ok (every (lambda (c) (any (lambda (l) (string-contains l c)) lines)) sweet-counts))

(define ok (and (null? unknown) (null? broken) (= counted (length fail-lines)) sweet-ok))

(newline)
(display (if ok
	     "the tests of Scheme+ pass (the failed checks are the 3 known differences of CHICKEN)"
	     "the tests of Scheme+ FAIL"))
(newline)
(unless ok
  (for-each (lambda (l) (display "  unknown failure : ") (display l) (newline)) unknown)
  (for-each (lambda (l) (display "  error : ") (display l) (newline)) broken)
  (unless (= counted (length fail-lines))
    (display "  ") (display counted) (display " failed checks counted , ") (display (length fail-lines))
    (display " printed") (newline))
  (unless sweet-ok (display "  the test suite of the sweet-expression reader : other counts than expected") (newline)))
(exit (if ok 0 1))
