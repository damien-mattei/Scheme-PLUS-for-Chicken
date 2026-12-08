; Deep Learning : back propagation, gradient descent, neural network with N hidden layers

; L'algorithme de rétro-propagation du gradient dans un
; réseau de neurones avec N couches cachées.

;  D. Mattei

; CHICKEN version , translated from examples/racket/exo_retropropagationNhidden_layers_matrix_v3_by_vectors+.rkt of
; Scheme+ for Racket (by the way of the version of Scheme+ for Kawa).
; how to run it (Scheme+ for CHICKEN) , in the directory examples/retropropagation-v3/ of Scheme+ for CHICKEN , the
; libraries of Scheme+ compiled (make in the directory of Scheme+ for CHICKEN) :
;   make
;     converts this program and the library (matrix-by-vectors) of matrix-by-vectors+.scm in output_files_directory/ ,
;     compiles the library in libraries_directory/ and the program (csc) in this directory
;   make retro
;     runs the compiled program , as by hand (the libraries of Scheme+ and the library of matrices in
;     CHICKEN_REPOSITORY_PATH) :
;       CHICKEN_REPOSITORY_PATH=../../lib:libraries_directory:$(chicken-install -repository) ./exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chicken
;   make retro-script
;     runs it as a script :
;       CHICKEN_REPOSITORY_PATH=../../lib:libraries_directory:$(chicken-install -repository) csi -s output_files_directory/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chicken+.scm
; Differences with Racket :
;   - the class of Racket (class object% , init-field , define/public , new , send) is a record : the network is built
;     by make-ReseauRetroPropagation , with keywords (nbiter: 5000 , #!key of CHICKEN) , and a method is a procedure
;     that takes the network as its first argument : (apprentissage r1 Lexemples1) ;
;   - a new variable is defined by <+ (in Racket <- defines it when it is not yet defined) ;
;   - the loops of Racket (for , for/sum , for/vector) are loops of Scheme+ (for-each-in , in-range , reversed) and the
;     comprehensions of SRFI 42 (vector-ec , list-ec) are map and vector-map ;
;   - random of Racket is written below with the procedures of (chicken random) , and current-inexact-milliseconds with
;     the jiffies of R7RS ;
;   - no plot : the Harmonic Oscillator of the Racket version (learning drawn by plot) is not here ;
;   - the types of the fields of the record are written again in each procedure that uses them.

(import (except (Scheme+) ·) ; · is overloaded by (matrix-by-vectors) for the matrices
	(only (scheme base) vector-map vector-append make-bytevector) ; R7RS : not all in a program of CHICKEN
	(only (scheme time) current-jiffy jiffies-per-second)
	(only (chicken format) format)
	(only (chicken random) set-pseudo-random-seed! pseudo-random-real pseudo-random-integer)
	(only (chicken flonum) fptanh) ; tanh (not in R7RS)
	(matrix-by-vectors))

ANNOTATION-ON

;; the overloading of Scheme+ : + of two vectors appends them (binary overload , returns a vector)
(overload-operator + (vector?) vector-append (vector? vector?))

;; the overloads of the library (matrix-by-vectors) , restated for the type annotation as in Racket (nothing at run time :
;; the library makes them) : M[i j] is a flonum (matrix-vect-ref) , M[i] a vector , M · v a vector
(require-overload-square-brackets (ℝ) matrix-vect-ref matrix-vect-set! (matrix-vect? number? number?))
(require-overload-square-brackets (vector?) matrix-vect-line-ref matrix-vect-line-set! (matrix-vect? number?))
(require-overload-operator · multiply-matrix-vector (matrix-vect? vector?))

(type ℝ pi)
(define pi {4.0 * atan(1.0)})

;; random of Racket , with a fixed seed (random-seed 7 in Racket) : (random) a real in [0 , 1[ , (random k) an integer in
;; [0 , k[ ; the seed of CHICKEN is a bytevector of the size of the state of its generator (64 bytes) : shorter , the
;; rest of the state would be random
(set-pseudo-random-seed! (make-bytevector 64 7))

(overload-procedure random (ℝ) pseudo-random-real ())
(overload-procedure random (ℕ) pseudo-random-integer (ℕ))

(define (current-inexact-milliseconds)
  {1000.0 * current-jiffy() / jiffies-per-second()})

;; tanh of Racket : fptanh of CHICKEN , on reals (the arguments are reals here)
(define (tanh x)
  (type ℝ x)
  (fptanh x))

(define (uniform-dummy dummy1 dummy2) {-1.0 + random() * 2.0}) ; flonums

; return a random number between [inf, sup]
(define (uniform-interval inf sup)
  (type ℝ inf sup)
  {gap <+ sup - inf}
  {inf + gap · random()})

(overload-procedure uniform uniform-interval (real? real?))

; sigmoïde
(define (σ z̃)
  (type ℝ z̃)
  {1.0 / (1.0 + (exp (- z̃)))})

; some derivatives
(define (der_tanh z z̃)
  (type ℝ z)
  {1.0 - z ²})

(define (der_σ z z̃)
  (type ℝ z)
  {z · {1.0 - z}})

(define (der_atan z z̃)
  (type ℝ z̃)
  {1.0 / (1.0 + z̃ ²)})

#| this is a Scheme multi line comment (just to test the parser)
|#


(define-record-type ReseauRetroPropagation ; network back propagation
  (new-ReseauRetroPropagation nc nbiter ηₛ
			      activation_function_hidden_layer activation_function_output_layer
			      activation_function_hidden_layer_derivative activation_function_output_layer_derivative
			      mesure-temps z z̃ M ᐁ)
  ReseauRetroPropagation?
  (nc nbp-get-nc) ; le tableau des couches du réseau
  (nbiter nbp-get-nbiter)
  (ηₛ nbp-get-ηₛ)
  (activation_function_hidden_layer nbp-get-activation_function_hidden_layer)
  (activation_function_output_layer nbp-get-activation_function_output_layer)
  (activation_function_hidden_layer_derivative nbp-get-activation_function_hidden_layer_derivative)
  (activation_function_output_layer_derivative nbp-get-activation_function_output_layer_derivative)
  (mesure-temps nbp-get-mesure-temps) ;; active la mesure du temps écoulé toutes les 1000 itérations dans apprentissage
  (z nbp-get-z)
  (z̃ nbp-get-z̃)
  (M nbp-get-M)
  (ᐁ nbp-get-ᐁ)) ; end record


;; the constructor with keywords , as the init-field of the class of Racket :
;; (make-ReseauRetroPropagation nc: #(1 2 1) nbiter: 5000 ...) ; the layers z , z̃ , ᐁ and the matrices M are created
;; from nc
(define (make-ReseauRetroPropagation #!key
				     (nc #(2 3 1))
				     (nbiter 10000)
				     (ηₛ 1.0)
				     (activation_function_hidden_layer tanh)
				     (activation_function_output_layer tanh)
				     (activation_function_hidden_layer_derivative der_tanh)
				     (activation_function_output_layer_derivative der_tanh)
				     (mesure-temps #f))

  (type #() nc)
  (type ℕ {nc[]})

  {lnc <+ (vector-length nc)}

  ;; les entrées concrètes seront fournies avec la procédure accepte_et_propage
  {z <+ (vector-map (lambda (lg) (make-vector lg 0.0))
		    nc)}
  (display "z=") (display z) (newline)

  ;; z̃[0] is not used as z[0] is x, the initial data
  {z̃ <+ (vector-map (lambda (lg) (make-vector lg 0.0))
		     nc)}
  (display "z̃=") (display z̃) (newline)

  (type vector? M) ; M is a vector
  (type matrix-vect? {M[]}) ; elements of M are matrix-vect
  {M <+ (make-vector {lnc - 1})} ;; Matrix-vect
  (for-each-in (n (in-range {lnc - 1}))
	       {M[n] <- create-matrix-vect-by-function(uniform-dummy nc[n + 1] {nc[n] + 1})})
  (display "M=") (display M) (newline)
  (newline)

  {ᐁ <+ (vector-map (lambda (lg) (make-vector lg 0.0))
		    nc)}
  (display "ᐁ=") (display ᐁ) (newline)

  (display "nbiter=") (display nbiter) (newline)

  (new-ReseauRetroPropagation nc nbiter ηₛ
			      activation_function_hidden_layer activation_function_output_layer
			      activation_function_hidden_layer_derivative activation_function_output_layer_derivative
			      mesure-temps z z̃ M ᐁ))


(define (accepte_et_propage nbp x) ; on entre des entrées et on les propage
  ;; the fields of the network , with their types (written at the level of the class in Racket)
  {z <+ (nbp-get-z nbp)}
  {z̃ <+ (nbp-get-z̃ nbp)}
  {M <+ (nbp-get-M nbp)}
  {activation_function_hidden_layer <+ (nbp-get-activation_function_hidden_layer nbp)}
  {activation_function_output_layer <+ (nbp-get-activation_function_output_layer nbp)}
  (type vector? z {z[]} z̃ {z̃[]} M)
  (type ℝ {z[][]} {z̃[][]})
  (type matrix-vect? {M[]}) ; M[i] · z_1 calls multiply-matrix-vector directly
  (type vector? x)
  (when {vector-length(x) ≠ vector-length(z[0])}
    (display "accepte_et_propage : Mauvais nombre d'entrées !") (newline)
    (exit #f))

  {z[0] <- x} ; on ne touche pas au biais

  {n <+ vector-length(z)}
  (type vector? z_1)
  (declare z_1)

  (declare i) ; because the variable will be used outside the 'for' loop too
  (type ℕ i)
  (for ({i <- 0} {i < n - 2} {i <- i + 1}) ; personnal 'for' definition as in Javascript,C,C++,Java
       {z_1 <- #(1.0) + z[i]} ; + operator has been overloaded to append scheme vectors
       {z̃[i + 1] <- M[i] · z_1} ; z̃ = matrix * vector , return a vector
       #| calcul des réponses des neurones cachés
       i also use Neoteric Expression :https://sourceforge.net/p/readable/wiki/Rationale-neoteric/
       example: {map(sin '(0.2 0.7 0.3))}
       '(0.19866933079506122 0.644217687237691 0.29552020666133955)
       i also use Neoteric Expression to easily port Python code to Scheme+
       the original Python code was:
       z[i+1] = list(map(self.activation_function_hidden_layer,z̃[i+1]))
       the Scheme+ port is below: |#
       {z[i + 1] <- vector-map(activation_function_hidden_layer z̃[i + 1])}
       ) ; end for

  ;; calcul des réponses des neurones de la couche de sortie
  {z_1 <- #(1.0) + z[i]}
  {z̃[i + 1] <- M[i] · z_1} ; z̃ = matrix * vector , return a vector
  {z[i + 1] <- vector-map(activation_function_output_layer z̃[i + 1])})


;; modify coefficients layer
(define (modification_des_poids M_i_o η z_input z_output z̃_output ᐁ_i_o მzⳆმz̃) ; derivative of activation function of the layer
  (type matrix-vect? M_i_o) ; M_i_o[j (i + 1)] calls matrix-vect-ref / matrix-vect-set! directly
  (type ℝ η)
  (type #(ℝ) ᐁ_i_o z_input z_output z̃_output)
  (type ((ℝ) procedure? (ℝ ℝ)) მzⳆმz̃) ; the derivative : 2 reals , returns a real

  {(len_layer_output len_layer_input_plus1forBias) <+ (dim-matrix-vect M_i_o)} ; use values and define-values to create bindings
  {len_layer_input <+ len_layer_input_plus1forBias - 1}

  (type ℕ j)
  (for-each-in (j (in-range len_layer_output)) ; line
	       (type ℕ i)
	       (for-each-in (i (in-range len_layer_input)) ; column , parcours les colonnes de la ligne sauf le bias
			    {M_i_o[j (i + 1)]  <-  M_i_o[j (i + 1)] + η · z_input[i] · მzⳆმz̃(z_output[j] z̃_output[j]) · ᐁ_i_o[j]})
	       ;; and update the bias
	       {M_i_o[j 0]  <-  M_i_o[j 0] + η * 1.0 * მzⳆმz̃(z_output[j] z̃_output[j]) * ᐁ_i_o[j]}))


(define (apprentissage nbp Lexemples) ; apprentissage des poids par une liste d'exemples
  ;; the fields of the network , with their types (written at the level of the class in Racket)
  {z <+ (nbp-get-z nbp)}
  {z̃ <+ (nbp-get-z̃ nbp)}
  {M <+ (nbp-get-M nbp)}
  {ᐁ <+ (nbp-get-ᐁ nbp)}
  {nbiter <+ (nbp-get-nbiter nbp)}
  {ηₛ <+ (nbp-get-ηₛ nbp)}
  {mesure-temps <+ (nbp-get-mesure-temps nbp)}
  (type ℕ nbiter)
  (type ℝ ηₛ)
  (type vector? z {z[]} z̃ {z̃[]} M ᐁ {ᐁ[]})
  (type ℝ {z[][]} {z̃[][]} {ᐁ[][]})
  (type matrix-vect? {M[]}) ; M[i][k j] calls matrix-vect-ref directly
  (type vector? Lexemples)
  {ip <+ 0} ; numéro de l'exemple courant
  (type ℕ ip)
  (declare x y)
  (type vector? y)
  (declare temps-debut temps-fin) ; pour la mesure du temps écoulé toutes les 1000 itérations
  (type ℝ temps-debut temps-fin)
  (when mesure-temps
    {temps-debut <- current-inexact-milliseconds()})

  (type ℕ it)
  (for-each-in (it (in-range nbiter)) ; le nombre d'itérations est fixé !
	       (when {it % 1000 = 0}
		 (display "it=") (display it) (newline)
		 (when {mesure-temps and it > 0}
		   {temps-fin <- current-inexact-milliseconds()}
		   (display "temps écoulé pour les 1000 dernières itérations (ms) : ")
		   (display {temps-fin - temps-debut})
		   (newline)
		   {temps-debut <- temps-fin}))

	       {x <- (car Lexemples[ip])}         ; un nouvel exemple à apprendre
	       {y <- (cdr Lexemples[ip])}

	       (accepte_et_propage nbp x)       ; sorties obtenues sur l'exemple courant, z_k et z_j sont mis à jour

	       ;; vecteur des gradients de la couche de sortie
	       {i <+ i_output_layer <+ vector-length(z) - 1} ; start at index i of the ouput layer
	       (type ℕ i k)
	       {ns <+ vector-length(z[i])}
	       (for-each-in (k (in-range ns))
			    {ᐁ[i][k] <- y[k] - z[i][k]})

	       {მzⳆმz̃ <+ (nbp-get-activation_function_output_layer_derivative nbp)}
	       (type ((ℝ) procedure? (ℝ ℝ)) მzⳆმz̃) ; the derivative : 2 reals , returns a real
	       {modification_des_poids(M[i - 1] ηₛ z[i - 1] z[i] z̃[i] ᐁ[i] მzⳆმz̃)}

	       ;; rétro-propagation dans les couches cachées
	       {მzⳆმz̃ <- (nbp-get-activation_function_hidden_layer_derivative nbp)}
	       (for-each-in (i (reversed (in-range 1 i_output_layer)))
			    {nc1 <+ vector-length(z[i])}
			    {ns1 <+ vector-length(z[i + 1])}
			    (type ℕ j)
			    (for-each-in (j (in-range nc1))
					 ;; the for/sum of Racket
					 {sum <+ 0.0}
					 (for-each-in (k (in-range ns1))
						      {sum <- sum + მzⳆმz̃(z[i + 1][k] z̃[i + 1][k]) · M[i][k (j + 1)] · ᐁ[i + 1][k]})
					 {ᐁ[i][j] <- sum})
			    {modification_des_poids(M[i - 1] ηₛ  z[i - 1] z[i] z̃[i] ᐁ[i] მzⳆმz̃)})

	       ;; choix d'un nouvel exemple au hasard
	       {ip <- random(vector-length(Lexemples))}
	       )) ; end for it , end apprentissage


(define (test nbp Lexemples)
  ;; the fields of the network , with their types (written at the level of the class in Racket)
  {z <+ (nbp-get-z nbp)}
  (type vector? z {z[]})
  (type ℝ {z[][]})
  (display "Test des exemples :") (newline)
  {err <+ 0.0}
  (declare entree sortie_attendue ᐁ1)
  (type ℝ ᐁ1 err)
  (type vector? sortie_attendue)
  (for-each-in (entree-sortie_attendue (vector->list Lexemples))
	       {entree <- (car entree-sortie_attendue)}
	       {sortie_attendue <- (cdr entree-sortie_attendue)}
	       (accepte_et_propage nbp entree)
	       (format #t "~a --> ~a : on attendait ~a~%" entree {z[vector-length(z) - 1]} sortie_attendue)
	       {ᐁ1 <- sortie_attendue[0] - z[vector-length(z) - 1][0]} ; erreur sur un element
	       {err <- err + ᐁ1 ²})                             ; l'erreur quadratique totale
  {err <- err * 0.5}
  (display "Error on examples=") (display err) (newline))


(newline)
(display "################## NOT ##################")
(newline)

{r1 <+ (make-ReseauRetroPropagation nc: #(1 2 1)
				    nbiter: 5000
				    ηₛ: 10.0
				    activation_function_hidden_layer: σ
				    activation_function_output_layer: σ
				    activation_function_hidden_layer_derivative: der_σ
				    activation_function_output_layer_derivative: der_σ)}

{Lexemples1 <+ #((#(1.0) . #(0.0))
		 (#(0.0) . #(1.0)))}  ; use pairs in Scheme instead of vectors in Python

(apprentissage r1 Lexemples1)

(test r1 Lexemples1)

(newline)


(display "################## XOR ##################")
(newline)

{r2 <+ (make-ReseauRetroPropagation nc: #(2 8 1)
				    nbiter: 250000
				    ηₛ: 0.1
				    activation_function_hidden_layer: σ
				    activation_function_output_layer: σ
				    activation_function_hidden_layer_derivative: der_σ
				    activation_function_output_layer_derivative: der_σ)}

{Lexemples2 <+ #( (#(1.0 0.0) . #(1.0))
		  (#(0.0 0.0) . #(0.0))
		  (#(0.0 1.0) . #(1.0))
		  (#(1.0 1.0) . #(0.0)) )}  ; use pairs in Scheme instead of vectors in Python

(apprentissage r2 Lexemples2)

(test r2 Lexemples2)

(newline)


(display "################## SINUS - SINE ##################")
(newline)

{r3 <+ (make-ReseauRetroPropagation nc: #(1 70 70 1)
				    nbiter: 50000
				    ηₛ: 0.01
				    activation_function_hidden_layer: atan
				    activation_function_output_layer: tanh
				    activation_function_hidden_layer_derivative: der_atan
				    activation_function_output_layer_derivative: der_tanh
				    mesure-temps: #t)}

;; vectors by map (the vector-ec and list-ec of SRFI 42 in Racket)
{Llearning <+ (vector-map (lambda (x) (cons (vector x) (vector (sin x)))) ; use pairs in Scheme instead of vectors in Python
			  (list->vector (map (lambda (n) (uniform (- pi) pi))
					     (in-range 10000))))}

{Ltest <+ (vector-map (lambda (x) (cons (vector x) (vector (sin x)))) ; use pairs in Scheme instead of vectors in Python
		      (list->vector (map (lambda (n) (uniform {(- pi) / 2} {pi / 2}))
					 (in-range 10))))}

(apprentissage r3 Llearning)

(test r3 Ltest)

(newline)
