# Makefile of Scheme+ for CHICKEN (CHICKEN 6)
# author: Damien Mattei

# make           : compiles the libraries of Scheme+ (csc -s -J) , in the order of their dependencies , then (Scheme+) ,
#                  the libraries of the parser (SRFI-105 NAME) and the parser curly-infix2prefix4chicken , then the
#                  reader of SRFI 110 (SRFI-110 kernel) and the parser sweet-infix2prefix4chicken ; the compiled
#                  libraries (Scheme+.NAME.so , SRFI-105.NAME.so , SRFI-110.kernel.so) and their import libraries
#                  (.import.scm) are written in lib/
# make test      : converts and runs the tests (tests/run-tests.sh , by csi)
# make test-compiled : the same , each test compiled by csc (tests/run-tests.sh --compiled)
# make test-O3 , make test-O5 : the same , compiled by csc -O3 , csc -O5 (tests/run-tests.sh --O3 , --O5)
# make examples  : converts and compiles the examples (examples/Makefile)
# make egg-file  : writes scheme-plus.egg , the description of the egg of Scheme+ for CHICKEN (for chicken-install) ,
#                  from ORDER , PARSER_ORDER and the imports of each file (make-egg.scm) ; make writes it again when
#                  they change
# make clean     : removes lib/ and the parsers , and the files made in examples/
# A program uses then the libraries of lib/ with :
#   export CHICKEN_REPOSITORY_PATH=<this directory>/lib:$(chicken-install -repository)
# The eggs needed : srfi-1 srfi-13 srfi-69 matchable (chicken-install srfi-1 srfi-13 srfi-69 matchable)

SHELL := /bin/bash

CSC=csc

LIB=lib

# the libraries of Scheme+ , each one after the libraries it imports
ORDER=chicken-compat syntax-case-expander syntax-case defvar alternating-parameters atom bitwise block condx conjunction declare disjunction exponential \
	exponentiation factorial flonum-fixnum increment insert int list little-greater-or-equal map-nested modulo \
	multiply not-equal overload recursive-apply replace return set-values-plus slice source-locations \
	square-and-cubic-root syntax when-unless while-do for-next-step lambda+ def-function defun operators-list infix \
	if-parser range array superscript program-type operators if-then-else type superscript-parser plus-minus-parser \
	parser-declarations n-arity infix-prefix infix-prefix-postfix in-equalities pratt-infix-parser \
	infix-with-precedence-to-prefix parse-square-brackets nfx care-of-quotes bracket-apply repeat-until def def-nfx \
	assignment

LIBRARIES=$(patsubst %,$(LIB)/Scheme+.%.so,$(ORDER))

# the libraries of the parser (SRFI 105) , in the order of their dependencies
PARSER_ORDER=scheme-types racket-types loops SRFI-105-curly-infix annot+ chicken-types parser-common chicken-writer

PARSER_LIBRARIES=$(patsubst %,$(LIB)/SRFI-105.%.so,$(PARSER_ORDER))

PARSER=curly-infix2prefix4chicken

# the reader of SRFI 110 (sweet-expressions) and its parser
SWEET_LIBRARY=$(LIB)/SRFI-110.kernel.so

SWEET_PARSER=sweet-infix2prefix4chicken

# the description of the egg (chicken-install)
EGG=scheme-plus.egg

all: $(LIBRARIES) $(LIB)/Scheme+.so $(PARSER_LIBRARIES) $(PARSER) $(SWEET_LIBRARY) $(SWEET_PARSER) $(EGG)

# each library depends on its source and on the library compiled before it : a change recompiles the libraries after it
previous:=
$(foreach lib,$(ORDER),$(eval $(LIB)/Scheme+.$(lib).so: Scheme+/$(lib).scm $(previous))$(eval previous:=$(LIB)/Scheme+.$(lib).so))

$(LIB)/Scheme+.%.so: Scheme+/%.scm
	@mkdir -p $(LIB)
	@echo COMPILING $< :
	cd $(LIB) && $(CSC) -s -J ../$< -o Scheme+.$*.so

$(LIB)/Scheme+.so: Scheme+.scm $(LIBRARIES)
	@echo COMPILING $< :
	cd $(LIB) && $(CSC) -s -J ../$< -o Scheme+.so

previous:=$(LIB)/Scheme+.so
$(foreach lib,$(PARSER_ORDER),$(eval $(LIB)/SRFI-105.$(lib).so: SRFI-105/$(lib).scm $(previous))$(eval previous:=$(LIB)/SRFI-105.$(lib).so))

$(LIB)/SRFI-105.%.so: SRFI-105/%.scm
	@echo COMPILING $< :
	cd $(LIB) && $(CSC) -s -J ../$< -o SRFI-105.$*.so

$(PARSER): $(PARSER).scm $(PARSER_LIBRARIES)
	@echo COMPILING $< :
	cd $(LIB) && $(CSC) ../$< -o ../$(PARSER)

$(SWEET_LIBRARY): SRFI-110/kernel.scm $(PARSER_LIBRARIES)
	@echo COMPILING $< :
	cd $(LIB) && $(CSC) -s -J ../$< -o SRFI-110.kernel.so

$(SWEET_PARSER): $(SWEET_PARSER).scm $(SWEET_LIBRARY) $(PARSER_LIBRARIES)
	@echo COMPILING $< :
	cd $(LIB) && $(CSC) ../$< -o ../$(SWEET_PARSER)

$(EGG): Makefile make-egg.scm Scheme+.scm $(patsubst %,Scheme+/%.scm,$(ORDER)) \
	$(patsubst %,SRFI-105/%.scm,$(PARSER_ORDER)) SRFI-110/kernel.scm $(PARSER).scm $(SWEET_PARSER).scm
	@echo WRITING $(EGG) :
	csi -s make-egg.scm $(ORDER) -- $(PARSER_ORDER) > $(EGG).tmp && mv $(EGG).tmp $(EGG)

egg-file: $(EGG)

test: all
	tests/run-tests.sh

test-compiled: all
	tests/run-tests.sh --compiled

test-O3: all
	tests/run-tests.sh --O3

test-O5: all
	tests/run-tests.sh --O5

examples: all
	$(MAKE) -C examples

clean:
	rm -rf $(LIB) $(PARSER) $(SWEET_PARSER)
	$(MAKE) -C examples clean

.PHONY: all test test-compiled test-O3 test-O5 examples egg-file clean
