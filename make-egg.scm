;; make-egg.scm : writes on stdout scheme-plus.egg , the description of the egg of Scheme+ for CHICKEN (read by
;; chicken-install) , from the libraries of the Makefile and the imports of each source file : make egg-file (or make).
;; Usage : csi -s make-egg.scm ORDER ... -- PARSER_ORDER ...
;;   ORDER : the libraries (Scheme+ NAME) , in Scheme+/NAME.scm ; PARSER_ORDER : the libraries (SRFI-105 NAME) , in
;;   SRFI-105/NAME.scm ; then (Scheme+) in Scheme+.scm , (SRFI-110 kernel) in SRFI-110/kernel.scm and the two parsers.
;; Each library is a component (extension Scheme+.NAME ...) , with the components it imports (component-dependencies) :
;; the libraries named in the import declarations of its define-library , and in the import and import-for-syntax forms
;; at the top level of the file or of the begin of its define-library. A library imported before it is built (not in the
;; order of the Makefile) , or a file that defines another library than expected , is an error. The version is the one
;; of (Scheme+) (the definition of version in Scheme+.scm).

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

(import (scheme base)
	(scheme write)
	(scheme file)
	(scheme read)
	(scheme process-context)
	(only (chicken base) exit)
	(only (chicken process-context) command-line-arguments)
	(only (chicken pretty-print) pp)
	(only (chicken string) string-intersperse)
	(only (srfi 1) filter delete-duplicates append-map last))

;; the options of csc : the ones of the Makefile (the default of csc , -O2 -d2 ; csc-options given in an egg replace its
;; defaults -O2 -d1) ; the linkage : dynamic only (the shared libraries , as make builds them)
(define csc-options '("-O2" "-d2"))

;; the eggs used by Scheme+ for CHICKEN
(define egg-dependencies '((chicken "6.0.0") srfi-1 srfi-13 srfi-69 matchable))

(define (fail . args)
  (let ((err (current-error-port)))
    (display "make-egg.scm : " err)
    (for-each (lambda (a) (display a err)) args)
    (newline err)
    (exit 1)))

(define (read-forms file)
  (call-with-input-file file
    (lambda (in)
      (let loop ((forms '()))
	(let ((f (read in)))
	  (if (eof-object? f) (reverse forms) (loop (cons f forms))))))))

(define (head? f name) (and (pair? f) (eq? (car f) name)))

;; the library of an import set : (only (srfi 1) first) -> (srfi 1)
(define (import-set-library s)
  (cond ((and (pair? s) (memq (car s) '(only except rename prefix)) (pair? (cdr s))) (import-set-library (cadr s)))
	((symbol? s) (list s))
	(else s)))

;; the import sets of the import and import-for-syntax forms among forms
(define (import-sets forms)
  (append-map (lambda (f) (if (or (head? f 'import) (head? f 'import-for-syntax)) (cdr f) '())) forms))

;; the name of the library defined in a file (or #f) , and the libraries it imports
(define (library-and-imports file)
  (let* ((forms (read-forms file))
	 (lib (find-library forms)))
    (values (and lib (cadr lib))
	    (map import-set-library
		 (append (import-sets forms)
			 (if lib
			     (append (import-sets (cddr lib))
				     (import-sets (append-map cdr (filter (lambda (d) (head? d 'begin)) (cddr lib)))))
			     '()))))))

(define (find-library forms)
  (cond ((null? forms) #f)
	((head? (car forms) 'define-library) (car forms))
	(else (find-library (cdr forms)))))

;; (Scheme+ assignment) -> Scheme+.assignment
(define (component-name lib)
  (string->symbol (string-intersperse (map symbol->string lib) ".")))

;; the version of Scheme+ : (define version "21.1") in the begin of the define-library of Scheme+.scm
(define (scheme-plus-version)
  (let* ((lib (find-library (read-forms "Scheme+.scm")))
	 (defs (append-map cdr (filter (lambda (d) (head? d 'begin)) (cddr lib))))
	 (v (filter (lambda (d) (and (head? d 'define) (pair? (cdr d)) (eq? (cadr d) 'version)
				     (pair? (cddr d)) (string? (caddr d))))
		    defs)))
    (if (null? v) (fail "no (define version \"...\") in Scheme+.scm") (caddr (car v)))))

(define (main args)
  (define order (let loop ((a args) (acc '()))
		  (cond ((null? a) (fail "usage : csi -s make-egg.scm ORDER ... -- PARSER_ORDER ..."))
			((string=? (car a) "--") (reverse acc))
			(else (loop (cdr a) (cons (car a) acc))))))
  (define parser-order (cdr (member "--" args)))
  ;; the libraries in the order of the Makefile : (library . source)
  (define libraries
    (append (map (lambda (n) (cons (list 'Scheme+ (string->symbol n)) (string-append "Scheme+/" n ".scm"))) order)
	    (list (cons '(Scheme+) "Scheme+.scm"))
	    (map (lambda (n) (cons (list 'SRFI-105 (string->symbol n)) (string-append "SRFI-105/" n ".scm")))
		 parser-order)
	    (list (cons '(SRFI-110 kernel) "SRFI-110/kernel.scm"))))
  (define known (map car libraries))
  ;; the libraries of the egg imported by a file , in their order , without the library itself
  (define (dependencies file self before)
    (call-with-values (lambda () (library-and-imports file))
      (lambda (lib imported)
	(when (and self (not (equal? lib self)))
	  (fail file " defines the library " lib " , expected " self))
	(let ((deps (delete-duplicates (filter (lambda (l) (and (member l known) (not (equal? l self)))) imported))))
	  (for-each (lambda (d) (unless (member d before)
				  (fail file " imports " d " , that the Makefile builds after it")))
		    deps)
	  (map component-name deps)))))
  (define (with-dependencies deps rest) (if (null? deps) rest (cons (cons 'component-dependencies deps) rest)))
  (define extensions
    (let loop ((libs libraries) (before '()) (acc '()))
      (if (null? libs)
	  (reverse acc)
	  (let* ((lib (caar libs)) (src (cdar libs)))
	    (loop (cdr libs) (cons lib before)
		  (cons `(extension ,(component-name lib)
				    (source ,src)
				    ,@(with-dependencies (dependencies src lib before) '()))
			acc))))))
  (define programs
    (map (lambda (p)
	   `(program ,(string->symbol p)
		     ,@(with-dependencies (dependencies (string-append p ".scm") #f known) '())))
	 '("curly-infix2prefix4chicken" "sweet-infix2prefix4chicken")))
  (display ";; scheme-plus.egg : the egg of Scheme+ for CHICKEN , for chicken-install.\n")
  (display ";; Written by make egg-file (make-egg.scm) from the Makefile and the imports of the files : do not edit.\n\n")
  (pp `((synopsis "Scheme+ : curly infix with precedence , square brackets , assignment and definition operators , overloading , type annotation")
	(version ,(scheme-plus-version))
	(author "Damien Mattei")
	(license "GPL-3")
	(category lang-exts)
	(dependencies ,@egg-dependencies)
	(component-options (linkage dynamic) (csc-options ,@csc-options))
	(components ,@extensions ,@programs))))

(main (command-line-arguments))
