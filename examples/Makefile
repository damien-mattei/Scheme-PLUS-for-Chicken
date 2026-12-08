# Makefile of the examples of Scheme+ for CHICKEN
# author: Damien Mattei

# make : converts the Scheme+ files of this directory (*+.scm) in output_files_directory/ , then compiles the programs
#        (csc) ; then the same in the directories of the back propagation (retropropagation-v2/ , retropropagation-v3/)
# make sssdyna        : runs the compiled program SssDyna (the subset sum problem)
# make sssdyna-script : runs it as a script (csi)
# make sweet          : runs the compiled program example-sweet (written in sweet-expressions , SRFI 110)
# make sweet-script   : runs it as a script (csi)
# The back propagation , in two versions , each one in its directory with its library of matrices and its Makefile :
#   retropropagation-v2/ : translated from Scheme+ for Guile , library (matrix+) , a record ;
#   retropropagation-v3/ : translated from Scheme+ for Racket (by the way of Kawa) , library (matrix-by-vectors) (the
#                          square brackets of the matrices overloaded in the library) , a record , a fixed seed ;
#   in the directory : make retro (the compiled program) , make retro-script (the program as a script)
# make clean : here and in the sub directories
# The libraries of Scheme+ for CHICKEN must be compiled first (make) in the directory SCHEME_PLUS_FOR_CHICKEN :
#   make SCHEME_PLUS_FOR_CHICKEN=/path/to/Scheme+/for/CHICKEN

# the directory of Scheme+ for CHICKEN , with its libraries compiled
SCHEME_PLUS_FOR_CHICKEN=..

PROGRAMS=SssDyna+ example-sweet+

# the directories of the back propagation
SUBDIRECTORIES=retropropagation-v2 retropropagation-v3

include common.mk

# no library in this directory
LIBRARY_FILES=

# the directory of Scheme+ for CHICKEN , for the sub directories (relative to them)
SUB_SCHEME_PLUS_FOR_CHICKEN=$(if $(filter /%,$(SCHEME_PLUS_FOR_CHICKEN)),$(SCHEME_PLUS_FOR_CHICKEN),../$(SCHEME_PLUS_FOR_CHICKEN))

all: subdirectories

subdirectories:
	for d in $(SUBDIRECTORIES); do $(MAKE) -C $$d SCHEME_PLUS_FOR_CHICKEN=$(SUB_SCHEME_PLUS_FOR_CHICKEN) all || exit 1; done

sssdyna: SssDyna
	./SssDyna

sssdyna-script: $(MODULE_DIRECTORY)/SssDyna+.scm
	$(CSI) -s $<

sweet: example-sweet
	./example-sweet

sweet-script: $(MODULE_DIRECTORY)/example-sweet+.scm
	$(CSI) -s $<

clean: clean-subdirectories

clean-subdirectories:
	for d in $(SUBDIRECTORIES); do $(MAKE) -C $$d clean; done

.PHONY: subdirectories sssdyna sssdyna-script sweet sweet-script clean-subdirectories
