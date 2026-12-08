
; Deep Learning : back propagation, gradient descent, neural network with N hidden layers

; L'algorithme de rétro-propagation du gradient dans un
; réseau de neurones avec N couches cachées.

;  D. Mattei	  


; use MacVim to show ALL the characters of this file (not Emacs, not Aquamacs)
; jeu de couleurs: Torte ou Koehler

; how to run it (Scheme+ for CHICKEN) , in the directory examples/retropropagation-v2/ of Scheme+ for CHICKEN , the
; libraries of Scheme+ compiled (make in the directory of Scheme+ for CHICKEN) :
;   make
;     converts this program and the library (matrix+) of matrix+.scm in output_files_directory/ , compiles the
;     library in libraries_directory/ and the program (csc) in this directory
;   make retro
;     runs the compiled program , as by hand (the libraries of Scheme+ and the library of matrices in
;     CHICKEN_REPOSITORY_PATH) :
;       CHICKEN_REPOSITORY_PATH=../../lib:libraries_directory:$(chicken-install -repository) ./exo_retropropagationNhidden_layers_matrix_v2_by_vectors4chicken
;   make retro-script
;     runs it as a script :
;       CHICKEN_REPOSITORY_PATH=../../lib:libraries_directory:$(chicken-install -repository) csi -s output_files_directory/exo_retropropagationNhidden_layers_matrix_v2_by_vectors4chicken+.scm
; translated from the version of Scheme+ for Guile (by the way of the version for Kawa) : the class of GOOPS is a
; record with a constructor with keywords (nbiter: 5000 , #!key of CHICKEN) , vector-map is the one of R7RS (without the
; index of SRFI 43) , the vector of the matrices is built by a loop (no SRFI 42).

(import (Scheme+)
	(only (scheme base) vector-map vector-append exact-integer? exact floor) ; R7RS : not all in a program of CHICKEN
	(only (chicken format) format)
	(only (chicken random) pseudo-random-real pseudo-random-integer)
	(only (chicken flonum) fptanh) ; tanh (not in R7RS)
	(matrix+))


;; the type annotation (as in the version for Racket) : with the types the parser resolves the square brackets (vector-ref ,
;; matrix-ref ...) , the assignments of vectors and the overloads when it parses the program. Not yet done for CHICKEN :
;; the parser gives a warning and converts the program without it (the types are removed).
ANNOTATION-ON


;scheme@(guile-user)> {#(1 2) + #(3 4 5)}
;$1 = #(1 2 3 4 5)
;scheme@(guile-user)> {#(1 2) + #(3 4 5) + #(6 7)}
;$2 = #(1 2 3 4 5 6 7)
;; the overloading of Scheme+ : + of two vectors appends them (binary overload , returns a vector)
(overload-operator + (vector?) vector-append (vector? vector?))

;; the overload of * made in the module (matrix+) , restated for the type annotation : M[i] * z_1 calls
;; multiply-matrix-vector directly
(require-overload-operator * (vector?) multiply-matrix-vector (matrix? vector?))

;; overload [ ] , with the type of the result for the annotation : M[i j] is a real , M[i] a vector
(overload-square-brackets (ℝ) matrix-ref matrix-set!  (matrix? number? number?))
(overload-square-brackets (vector?) matrix-line-ref matrix-line-set! (matrix? number?))

;; random of Guile : (random n) an integer in [0 , n[ , (random 2.0) a real in [0 , 2.0[ ; CHICKEN has no random : the
;; procedures of (chicken random) , overloaded by the type of the argument (the annotation chooses the procedure when
;; it knows the type of the argument , else the type is tested at run time)
(define (random-real x)
  (type ℝ x)
  {x * pseudo-random-real()})

(overload-procedure random (ℕ) pseudo-random-integer (ℕ))
(overload-procedure random (ℝ) random-real (ℝ))

;; tanh of Guile and Racket : fptanh of CHICKEN , on reals (the arguments are reals here)
(define (tanh x) (fptanh (exact->inexact x)))

(define (uniform-dummy dummy1 dummy2) {-1.0 + (random 2.0)})

; return a random number between [inf, sup]
(define (uniform-interval inf sup)
  (type ℝ inf sup)
  {gap <+ sup - inf}
  {inf + (random {gap * 1.0})})

; sigmoïde
(define (σ z̃)
  (type ℝ z̃)
  {1.0 / (1.0 + (exp (- z̃)))})

; some derivatives
(define (der_tanh z z̃)
  (type ℝ z)
  {1.0 - z ** 2})

(define (der_σ z z̃)
  (type ℝ z)
  {z * {1.0 - z}})

(define (der_atan z z̃)
  (type ℝ z̃)
  {1.0 / (1.0 + z̃ ** 2)})



#| this is a Scheme multi line comment,
but will it works with all Scheme+ parser?
|#

; modify coefficients layer
(define (modification_des_poids M_i_o η z_input z_output z̃_output ᐁ_i_o მzⳆმz̃) ; derivative of activation function of the layer

	  (type matrix? M_i_o) ; M_i_o[j {i + 1}] calls matrix-ref / matrix-set! directly
	  (type ℝ η)
	  (type #(ℝ) ᐁ_i_o z_input z_output z̃_output) ; vectors of reals : z_input[i] is a vector-ref
	  (type ((ℝ) procedure? (ℝ ℝ)) მzⳆმz̃) ; the derivative : 2 reals , returns a real

	  ; the length of output and input layer with coeff. used for bias update
	  {(len_layer_output len_layer_input_plus1forBias) <+ (dim-matrix M_i_o)} ; use values and define-values to create bindings

	  ;;(display "modification_des_poids ") (newline)
	  {len_layer_input <+ len_layer_input_plus1forBias - 1}

	  (type ℕ j)
	  (for-each-in (j (in-range len_layer_output)) ; line
		(type ℕ i)
		(for-each-in (i (in-range len_layer_input)) ; column , parcours les colonnes de la ligne sauf le bias
			     {M_i_o[j (i + 1)]  <-  M_i_o[j (i + 1)] + η * z_input[i] * მzⳆმz̃(z_output[j] z̃_output[j]) * ᐁ_i_o[j]})
			      ;;(display "modification_des_poids : after M_i_o") (newline))

		; and update the bias
            	{M_i_o[j 0]  <-  M_i_o[j 0] + η * 1.0 * მzⳆმz̃(z_output[j] z̃_output[j]) * ᐁ_i_o[j]}))
	




(define-record-type ReseauRetroPropagation ; network back propagation
  (new-ReseauRetroPropagation nbiter ηₛ
			      activation_function_hidden_layer activation_function_output_layer
			      activation_function_hidden_layer_derivative activation_function_output_layer_derivative)
  ReseauRetroPropagation?
  (nbiter nbp-get-nbiter nbp-set-nbiter!)
  (ηₛ nbp-get-ηₛ)
  (activation_function_hidden_layer nbp-get-activation_function_hidden_layer)
  (activation_function_output_layer nbp-get-activation_function_output_layer)
  (activation_function_hidden_layer_derivative nbp-get-activation_function_hidden_layer_derivative)
  (activation_function_output_layer_derivative nbp-get-activation_function_output_layer_derivative)
  (z nbp-get-z nbp-set-z!)
  (z̃ nbp-get-z̃ nbp-set-z̃!)
  (M nbp-get-M nbp-set-M!)
  (ᐁ nbp-get-ᐁ nbp-set-ᐁ!)) ; end record

;; the constructor with keywords , as make of GOOPS : (make-ReseauRetroPropagation nbiter: 5000 ηₛ: 10 ...)
(define (make-ReseauRetroPropagation #!key (nbiter 3) (ηₛ 1.0)
				     activation_function_hidden_layer activation_function_output_layer
				     activation_function_hidden_layer_derivative activation_function_output_layer_derivative)
  (new-ReseauRetroPropagation nbiter ηₛ
			      activation_function_hidden_layer activation_function_output_layer
			      activation_function_hidden_layer_derivative activation_function_output_layer_derivative))


(define (init-reseau nc nbp) ; *init* in the version of Guile (a method of GOOPS)
		 (display "init-reseau : nc=") (display nc) (newline)
		 
		 {lnc <+ (vector-length nc)}

		 (define (make-vector-zero lg) (make-vector lg 0.0))

		 (declare z z̃ M ᐁ)
		 
		 {nbiter <+ (nbp-get-nbiter nbp)}

		 {z <- (vector-map make-vector-zero nc)}
   		 (display "z=") (display z) (newline)
	 	 
		 ; z̃[0] is not used as z[0] is x, the initial data
		 {z̃ <- (vector-map make-vector-zero nc)}
                 (display "z̃=") (display z̃) (newline)

		 {M <- (make-vector {lnc - 1})} ;; Matrix-vect
		 (for-each-in (n (in-range {lnc - 1}))
			      {M[n] <- create-matrix-by-function(uniform-dummy nc[n + 1] {nc[n] + 1})})

		 (display "M=") (display M) (newline)

   		 {ᐁ <- (vector-map make-vector-zero nc)}
		 (display "ᐁ=") (display ᐁ) (newline)

   		 (display "nbiter=") (display nbiter) (newline)

		 (nbp-set-z! nbp z)
		 (nbp-set-z̃! nbp z̃)
		 (nbp-set-M! nbp M)
		 (nbp-set-ᐁ! nbp ᐁ)

) ; end define init-reseau

  
(define (accepte_et_propage x nbp) ; on entre des entrées et on les propage

  (type vector? x)

  {z <+ (nbp-get-z nbp)}
  (type vector? z {z[]}) ; a vector of vectors (z[i] : the layer i)
  (type ℝ {z[][]}) ; of reals

  (when {vector-length(x) ≠ vector-length(z[0])} 
	(display "Mauvais nombre d'entrées !") (newline)
	(exit #f))

  {z[0] <- x} ; on ne touche pas au biais

  ;; propagation des entrées vers la sortie

  {n <+ vector-length(z)}
  ;;(display "n=") (display n) (newline)

  ;; hidden layers
  (declare z_1)
  (type vector? z_1)

  {z̃ <+ (nbp-get-z̃ nbp)}
  (type vector? z̃ {z̃[]})
  (type ℝ {z̃[][]})

  {M <+ (nbp-get-M nbp)}
  (type vector? M) ; M is a vector
  (type matrix? {M[]}) ; of matrices

  {activation_function_hidden_layer <+ (nbp-get-activation_function_hidden_layer nbp)}

  (define (activation_function_hidden_layer_indexed z̃)
	(activation_function_hidden_layer z̃))

  {activation_function_output_layer <+ (nbp-get-activation_function_output_layer nbp)}

  (define (activation_function_output_layer_indexed z̃)
	(activation_function_output_layer z̃))

  (declare i) ; because the variable will be used outside the 'for' loop too
  (type ℕ i)

  (for ({i <- 0} {i < n - 2} {i <- i + 1}) ; private 'for' definition as in Javascript,C,C++,Java

       ;; calcul des stimuli reçus par la couche cachée d'indice i+1 à-partir de la précedente

       ;; create an array with 1 in front for the bias coefficient
       
       {z_1 <- #(1.0) + z[i]} ; + operator has been overloaded to append scheme vectors

       ;;(display "z_1 = ") (display z_1) (newline)

       ;;(display "M=") (display M) (newline)
	
       {z̃[i + 1] <- M[i] * z_1} ; z̃ = matrix * vector , return a vector
       
       ;;(display "z̃[i + 1] = ") (display {z̃[i + 1]}) (newline)

       #| calcul des réponses des neurones cachés
       
       i also use Neoteric Expression :https://sourceforge.net/p/readable/wiki/Rationale-neoteric/
       example: {map(sin '(0.2 0.7 0.3))}
       '(0.19866933079506122 0.644217687237691 0.29552020666133955)
       
       i also use Neoteric Expression to easily port Python code to Scheme+
       
       the original Python code was:
       z[i+1] = list(map(self.activation_function_hidden_layer,z̃[i+1]))
       the Scheme+ port is below: |#
       
       {z[i + 1] <- vector-map(activation_function_hidden_layer_indexed z̃[i + 1])}

       ;;(display "in for : z[i + 1] = ") (display {z[i + 1]}) (newline)

       ) ; end for

  ;; output layer
  
  ;; calcul des stimuli reçus par la couche cachée d'indice i+1 à-partir de la précedente

  ;; create a list with 1 in front for the bias coefficient
  {z_1 <- #(1.0) + z[i]}

  {z̃[i + 1] <- M[i] * z_1} ; z̃ = matrix * vector , return a vector

  ;; calcul des réponses des neurones de la couche de sortie
  {z[i + 1] <- vector-map(activation_function_output_layer_indexed z̃[i + 1])}
  ;;(display "z[i + 1] = ") (display {z[i + 1]}) (newline)

  ; update the data
  (nbp-set-z! nbp z)
  (nbp-set-z̃! nbp z̃)
  
) ; end define


(define (apprentissage Lexemples nbp) ; apprentissage des poids par une liste d'exemples

  (type vector? Lexemples)

  {ip <+ 0} ; numéro de l'exemple courant
  (type ℕ ip)

  {z <+ (nbp-get-z nbp)}
  (type vector? z {z[]})
  (type ℝ {z[][]})
  {z̃ <+ (nbp-get-z̃ nbp)}
  (type vector? z̃ {z̃[]})
  (type ℝ {z̃[][]})
  {M <+ (nbp-get-M nbp)}
  (type vector? M)
  (type matrix? {M[]}) ; M[i][k {j + 1}] calls matrix-ref directly
  {ᐁ <+ (nbp-get-ᐁ nbp)}
  (type vector? ᐁ {ᐁ[]}) ; a vector of vectors
  (type ℝ {ᐁ[][]}) ; of reals
  {activation_function_output_layer_derivative <+ (nbp-get-activation_function_output_layer_derivative nbp)}
  {activation_function_hidden_layer_derivative <+ (nbp-get-activation_function_hidden_layer_derivative nbp)}
  {ηₛ <+ (nbp-get-ηₛ nbp)}
  (type ℝ ηₛ)
  {nbiter <+ (nbp-get-nbiter nbp)}
  (type ℕ nbiter)


  (declare x y)
  (type vector? x y)
  (type ℕ it)
  (for-each-in (it (in-range nbiter)) ; le nombre d'itérations est fixé !
		 (when {it % 1000 = 0}
		       (display it)(newline))

		 ;;(display it)(newline)
		 
		 ;{err <+ 0.0} ; l'erreur totale pour cet exemple

		 {x <- (car Lexemples[ip])}         ; un nouvel exemple à apprendre
		 {y <- (cdr Lexemples[ip])} 


		 ;; PROPAGATION VERS L'AVANT
		 (accepte_et_propage x nbp)       ; sorties obtenues sur l'exemple courant, self.z_k et z_j sont mis à jour

		 ;; RETRO_PROPAGATION VERS L'ARRIERE, EN DEUX TEMPS

		 {i <+ i_output_layer <+ vector-length(z) - 1} ; start at index i of the ouput layer
		 (type ℕ i k)

		 {ns <+ vector-length(z[i])}
		 
		 ;;(display "apprentissage : before for-each-in k") (newline)
		 
		 ;; TEMPS 1. calcul des gradients locaux sur la couche k de sortie (les erreurs commises)
		 (for-each-in (k (in-range ns))
				{ᐁ[i][k] <- y[k] - z[i][k]}  )   ; gradient sur un neurone de sortie (erreur locale)
			;	{err <- err + ᐁ[i][k] ** 2})    ; l'erreur quadratique totale

		 ;{err <- err * 0.5}

		 ;(when {it = nbiter - 1}
		  ;     {eror <- err})               ; mémorisation de l'erreur totale à la dernière itération


		 ;;(display "apprentissage : after for-each-in k") (newline)
		 
		 ;; modification des poids de la matrice de transition de la derniére couche de neurones cachés à la couche de sortie

		 {მzⳆმz̃ <+ activation_function_output_layer_derivative}
		 (type ((ℝ) procedure? (ℝ ℝ)) მzⳆმz̃) ; the derivative : 2 reals , returns a real

		 {modification_des_poids(M[i - 1] ηₛ z[i - 1] z[i] z̃[i] ᐁ[i] მzⳆმz̃)}

		 ;; TEMPS 2. calcul des gradients locaux sur les couches cachées (rétro-propagation), sauf pour le bias constant

		 {მzⳆმz̃ <- activation_function_hidden_layer_derivative}

		 ;;(display "apprentissage : before for-each-in i") (newline)
		 
		 (for-each-in (i (reversed (in-range 1 i_output_layer)))
				{nc <+ vector-length(z[i])}
				{ns <+ vector-length(z[i + 1])}
				(type ℕ j)
				(for-each-in (j (in-range nc))
					     {ᐁ[i][j] <- 0.0}
					     (for-each-in (k (in-range ns))
						{ᐁ[i][j] <- ᐁ[i][j] + მzⳆმz̃(z[i + 1][k] z̃[i + 1][k]) * M[i][k {j + 1}] * ᐁ[i + 1][k]}))
				;; modification des poids de la matrice de transition de la couche i-1 à i
				{modification_des_poids(M[i - 1] ηₛ  z[i - 1] z[i] z̃[i] ᐁ[i] მzⳆმz̃)})

		 ;; et l'on passe à l'exemple suivant
		 
		 {ip <- random(vector-length(Lexemples))}

	       ) ; end for it

  ; uodate the data
  (nbp-set-z! nbp z)
  (nbp-set-z̃! nbp z̃)
  (nbp-set-M! nbp M)
  (nbp-set-ᐁ! nbp ᐁ)

) ; end define


(define (test Lexemples nbp)

	  {z <+ (nbp-get-z nbp)}
	  (type vector? z {z[]})
	  (type ℝ {z[][]})

          (display "Test des exemples :") (newline)
          {err <+ 0.0}

	  (declare entree sortie_attendue ᐁ)
	  (type vector? sortie_attendue)
	  (type ℝ ᐁ)
	  (for-each-in (entree-sortie_attendue (vector->list Lexemples))
		       
		{entree <- (car entree-sortie_attendue)} 
		{sortie_attendue <- (cdr entree-sortie_attendue)} 
		(accepte_et_propage entree nbp)

		(format #t ; current output port
			"~a --> ~a : on attendait ~a~%"
			entree 
			{z[vector-length(z) - 1]} 
			sortie_attendue)  ; ~% is(newline)

		{ᐁ <- sortie_attendue[0] - z[vector-length(z) - 1][0]} ; erreur sur un element
		{err <- err + ᐁ ** 2}) ; l'erreur quadratique totale
		
	  {err <- err * 0.5}
	  (display "Error on examples=") (display err) (newline))



(display "################## NOT ##################")
(newline)

{r1 <+ (make-ReseauRetroPropagation
	     nbiter: 5000
	     ηₛ: 10.0
	     activation_function_hidden_layer: σ
	     activation_function_output_layer: σ
	     activation_function_hidden_layer_derivative: der_σ
	     activation_function_output_layer_derivative: der_σ)}

{Lexemples1 <+ #((#(1.0) . #(0.0))
		 (#(0.0) . #(1.0)))}  ; use pairs in Scheme instead of vectors in Python

(init-reseau #(1 2 1) r1)

(apprentissage Lexemples1 r1)

(test Lexemples1 r1)

(newline)


(display "################## XOR ##################")
(newline)

;(for ({i <+ 0} {i < 100} {i <- i + 1})

{r2 <+ (make-ReseauRetroPropagation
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

(init-reseau #(2 8 1) r2) ; 1' 40" / 2' 25" / 4' 13"

(apprentissage Lexemples2 r2)

(test Lexemples2 r2)

(newline)
;)



(display "################## SINE ##################")
(newline)

{r3 <+ (make-ReseauRetroPropagation
	     nbiter: 50000
	     ηₛ: 0.01
	     activation_function_hidden_layer: atan
	     activation_function_output_layer: tanh
	     activation_function_hidden_layer_derivative: der_atan
	     activation_function_output_layer_derivative: der_tanh)}




(declare pi)
{pi <- 4 * atan(1)}


{Llearning <+ (vector-map (lambda (x) (cons (vector x) (vector (sin x))))  ; use pairs in Scheme instead of vectors in Python
			  (list->vector (map (lambda (n) (uniform-interval (- pi) pi))
					(in-range 10000))))}

;(display "Llearning=")  (display Llearning) (newline)

(init-reseau #(1 70 70 1) r3)


{Ltest <+ (vector-map (lambda (x) (cons (vector x) (vector (sin x))))  ; use pairs in Scheme instead of vectors in Python
		      (list->vector (map (lambda (n) (uniform-interval {(- pi) / 2} {pi / 2}))
					 (in-range 10))))}


(apprentissage Llearning r3)

(test Ltest r3)

(newline)



