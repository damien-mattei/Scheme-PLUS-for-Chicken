;; CHICKEN version

;; translated from examples/matrix+.scm of Scheme+ for Guile (by the way of the version of Scheme+ for Kawa)
;; converted by the Makefile of this directory (make) in output_files_directory/matrix+.scm , then compiled in
;; libraries_directory/ (matrix+.so and its import library matrix+.import.scm) : the library (matrix+) is then found
;; with CHICKEN_REPOSITORY_PATH=libraries_directory:...

;; (import (matrix+))

(define-library (matrix+)

  ;; * is overloaded here , for the matrices : it is excluded from (scheme base) , the overload defines then a new *
  ;; (matrix+#*) , that the programs import (else the overload would assign scheme#* , that csc compiles in the programs
  ;; as the standard * , the primitive multiplication)
  (import (except (scheme base) *)
	  (Scheme+)
	  (Scheme+ array))

  (export matrix
	  matrix?
	  matrix-v
	  create-matrix-by-function
	  dim-matrix
	  matrix-ref
	  matrix-set!
	  matrix-line-ref
	  matrix-line-set!
	  vector->matrix-column
	  matrix-column->vector
	  multiply-matrix-matrix
	  multiply-matrix-vector
	  *) ; the * overloaded by overload-operator (Scheme+) , in place of the * of R7RS

  (begin

    ANNOTATION-ON

    ;; a matrix is a vector of lines , each line a vector
    (define-record-type <matrix>
      (matrix v)
      matrix?
      (v matrix-v matrix-set-v!))

    (define (create-matrix-by-function fct lin col)
      (matrix (create-vector-2d fct lin col)))

    ;; return the number of lines and columns
    (define (dim-matrix M)
      (when (not (matrix? M))
	(error "argument is not of type matrix"))
      {v <+ (matrix-v M)}
      (type vector? v {v[]}) ; a vector of vectors
      {lin <+ (vector-length v)}
      {col <+ (vector-length {v[0]})}
      (values lin col))

    (define (multiply-matrix-matrix M1 M2)
      {(n1 p1) <+ (dim-matrix M1)}
      {(n2 p2) <+ (dim-matrix M2)}
      (when {p1 ≠ n2} (error "matrix.* : matrix product impossible, incompatible dimensions"))
      {v1 <+ (matrix-v M1)}
      {v2 <+ (matrix-v M2)}
      (type vector? v1 v2 {v1[]} {v2[]}) ; vectors of vectors : v1[i][k] and v2[k][j] are specialized for vectors
      (type ℝ {v1[][]} {v2[][]})
      (define (res i j)
	(type ℕ i j k)
	{sum <+ 0.0} ; a flonum from the start
	(type ℝ sum)
	(for ({k <+ 0} {k < p1} {k <- k + 1})
	     {sum <- sum + v1[i][k] * v2[k][j]})
	sum)
      {v <+ (create-vector-2d res n1 p2)}
      (matrix v))

    (overload-operator * (scheme base) (matrix?) multiply-matrix-matrix (matrix? matrix?)) ; the original * of R7RS

    (define (vector->matrix-column v)
      (matrix (vector-map (lambda (x)
			    (make-vector 1 x))
			  v)))

    (define (matrix-column->vector Mc)
      {v <+ (matrix-v Mc)}
      (vector-map (lambda (v2)
		    (type vector? v2) ; a line of the column matrix
		    {v2[0]})
		  v))

    (define (multiply-matrix-vector M v) ;; args: matrix ,vector ;  return vector
      {Mc <+ (vector->matrix-column v)}
      (type matrix? M Mc) ; {M * Mc} calls multiply-matrix-matrix directly
      (matrix-column->vector {M * Mc}))

    (overload-operator * (scheme base) (vector?) multiply-matrix-vector (matrix? vector?))

    (define (matrix-ref M lin col)
      {v <+ (matrix-v M)}
      (type vector? v {v[]}) ; a vector of vectors : v[lin][col] is specialized for vectors
      (type ℕ lin col)
      {v[lin][col]})

    (define (matrix-set! M lin col x)
      {v <+ (matrix-v M)}
      (type vector? v {v[]})
      (type ℕ lin col)
      {v[lin][col] <- x})

    (define (matrix-line-ref M lin)
      {v <+ (matrix-v M)}
      (type vector? v {v[]})
      (type ℕ lin)
      {v[lin]})

    (define (matrix-line-set! M lin vect-line)
      {v <+ (matrix-v M)}
      (type vector? v {v[]})
      (type ℕ lin)
      {v[lin] <- vect-line})

    )) ; end library
