# common.mk : the rules shared by the Makefiles of the examples of Scheme+ for CHICKEN (examples/Makefile and the
# Makefiles of its sub directories)
# author: Damien Mattei

# A Makefile that includes it gives before the include :
#   SCHEME_PLUS_FOR_CHICKEN : the directory of Scheme+ for CHICKEN , with its libraries compiled (make , in its lib/)
#   PROGRAMS : the programs of its directory (their names without .scm , ex. : SssDyna+) , compiled by csc in programs
#              of the same name without + (SssDyna)
# and after the include , for each library of its directory :
#   $(eval $(call library-rule,<source>,<library>))  ; ex. : $(eval $(call library-rule,matrix+.scm,matrix+))
# (the library (matrix+) is compiled in matrix+.so , with its import library matrix+.import.scm) and adds it to
# LIBRARY_FILES.
#
# The converted files are in output_files_directory/ , the compiled libraries in libraries_directory/ ; the libraries
# of Scheme+ and of the directory are found by CHICKEN_REPOSITORY_PATH , exported here.

SHELL := /bin/bash

CSC=csc
CSI=csi

# the options of csc for the programs and for the libraries of the examples (make PROGRAM_CSC_OPTIONS=-O3 ... to
# change them ; not CSC_OPTIONS , the environment variable that csc reads : given to make , it goes to every csc).
# The programs : -O5 , with -block (the overloads of an imported name work in it : the converter puts the program in a
# module). The libraries : -O5 without -block , that can not be combined with -J (the import library). -O4 and -O5
# have -unsafe : an argument of a wrong type is no longer an error of CHICKEN , the result is undefined (-O3 to keep
# the checks).
PROGRAM_CSC_OPTIONS=-O5
LIBRARY_CSC_OPTIONS=-O4 -disable-interrupts -no-trace -no-lambda-info

# the converters of Scheme+ for CHICKEN (compiled by make in the directory of Scheme+ for CHICKEN) : the files
# *-sweet+.scm are written in sweet-expressions (SRFI 110).
# make EGG=yes : the egg of Scheme+ installed (chicken-install) instead of the directory SCHEME_PLUS_FOR_CHICKEN : its
# parsers in the PATH , its libraries in the repositories of CHICKEN.
ifeq ($(EGG),yes)
PARSER=curly-infix2prefix4chicken
SWEET_PARSER=sweet-infix2prefix4chicken
# no file to depend on
PARSER_FILE=
SWEET_PARSER_FILE=
SCHEME_PLUS_LIBRARIES=
else
PARSER=$(SCHEME_PLUS_FOR_CHICKEN)/curly-infix2prefix4chicken
SWEET_PARSER=$(SCHEME_PLUS_FOR_CHICKEN)/sweet-infix2prefix4chicken
PARSER_FILE=$(PARSER)
SWEET_PARSER_FILE=$(SWEET_PARSER)
SCHEME_PLUS_LIBRARIES=$(abspath $(SCHEME_PLUS_FOR_CHICKEN)/lib):
endif

# sub directory where the converted files are written
MODULE_DIRECTORY=output_files_directory

# sub directory where the libraries of the directory are compiled
LIBRARIES_DIRECTORY=libraries_directory

# the libraries of Scheme+ (unless EGG=yes) , of this directory , and the eggs (the repositories of CHICKEN_REPOSITORY_PATH
# when it is set , else the default one)
export CHICKEN_REPOSITORY_PATH:=$(SCHEME_PLUS_LIBRARIES)$(abspath $(LIBRARIES_DIRECTORY)):$(or $(CHICKEN_REPOSITORY_PATH),$(shell chicken-install -repository))

SOURCES=$(wildcard *+.scm)

OBJECT=$(addprefix $(MODULE_DIRECTORY)/,$(SOURCES))

PROGRAM_FILES=$(patsubst %+,%,$(PROGRAMS))

all: $(OBJECT) $(PROGRAM_FILES)

$(MODULE_DIRECTORY) $(LIBRARIES_DIRECTORY):
	mkdir $@

# an empty file after an error would stop the next calls of make
.DELETE_ON_ERROR:

# a file in sweet-expressions (the rule with the shorter stem is chosen by make)
$(MODULE_DIRECTORY)/%-sweet+.scm: %-sweet+.scm $(SWEET_PARSER_FILE) | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(SWEET_PARSER) $< > $@

$(MODULE_DIRECTORY)/%+.scm: %+.scm $(PARSER_FILE) | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(PARSER) $< > $@

# a library is compiled with -s -J (a shared library and its import library) , in libraries_directory/
define library-rule
$(LIBRARIES_DIRECTORY)/$(2).so: $(MODULE_DIRECTORY)/$(1) | $(LIBRARIES_DIRECTORY)
	@echo COMPILING $$< :
	cd $(LIBRARIES_DIRECTORY) && $(CSC) $(LIBRARY_CSC_OPTIONS) -s -J ../$(MODULE_DIRECTORY)/$(1) -o $(2).so
endef

# a program is compiled after the libraries of its directory (LIBRARY_FILES , given after the include : expanded when
# the rule is used)
.SECONDEXPANSION:
$(PROGRAM_FILES): %: $(MODULE_DIRECTORY)/%+.scm $$(LIBRARY_FILES)
	@echo COMPILING $< :
	$(CSC) $(PROGRAM_CSC_OPTIONS) $< -o $@

clean:
	rm -rf $(MODULE_DIRECTORY) $(LIBRARIES_DIRECTORY) $(PROGRAM_FILES)

.PHONY: all clean
