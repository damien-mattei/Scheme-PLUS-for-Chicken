# Makefile of the back propagation , version 3 (translated from Scheme+ for Racket , by the way of Scheme+ for Kawa) ,
# of Scheme+ for CHICKEN
# author: Damien Mattei

# make              : converts this program and the library (matrix-by-vectors) (matrix-by-vectors+.scm) in
#                     output_files_directory/ , compiles the library in libraries_directory/ and the program (csc) in
#                     this directory
# make retro        : runs the compiled program
# make retro-script : runs the converted program as a script (csi)
# make clean
# The libraries of Scheme+ for CHICKEN must be compiled first (make) in the directory SCHEME_PLUS_FOR_CHICKEN :
#   make SCHEME_PLUS_FOR_CHICKEN=/path/to/Scheme+/for/CHICKEN

# the directory of Scheme+ for CHICKEN , with its libraries compiled
SCHEME_PLUS_FOR_CHICKEN=../..

PROGRAM=exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chicken

PROGRAMS=$(PROGRAM)+

include ../common.mk

# the library (matrix-by-vectors) , in matrix-by-vectors.so
$(eval $(call library-rule,matrix-by-vectors+.scm,matrix-by-vectors))
LIBRARY_FILES=$(LIBRARIES_DIRECTORY)/matrix-by-vectors.so

retro: all
	./$(PROGRAM)

retro-script: all
	$(CSI) -s $(MODULE_DIRECTORY)/$(PROGRAM)+.scm

.PHONY: retro retro-script
