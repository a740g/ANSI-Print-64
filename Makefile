# Makefile for ANSI Print 64

ifeq ($(OS),)
	ifeq ($(shell uname -s),Linux)
		OS := Linux
	endif
	ifeq ($(shell uname -s),Darwin)
		OS := macOS
	endif
endif

ifeq ($(OS),)
	OS := Windows_NT
endif

ifeq ($(filter $(OS),Linux macOS Windows_NT),)
	$(error OS must be set to 'Linux', 'macOS', or 'Windows_NT'.)
endif

$(info OS: $(OS))

ifeq ($(OS),Windows_NT)
	RM := del /Q
	EXTENSION := .exe
	FIXPATH = $(subst /,\,$1)
else
	RM := rm -fr
	EXTENSION :=
	FIXPATH = $1
endif

SEARCH_PATHS := $(QB64PE_PATH) . ../qb64pe ../QB64pe ../QB64PE

QB64PE_PATH_FOUND = $(firstword $(foreach dir,$(SEARCH_PATHS),$(if $(wildcard $(dir)/qb64pe$(EXTENSION)),$(dir),)))

ifeq ($(QB64PE_PATH_FOUND),)
	$(error QB64-PE executable not found in default search paths. Please provide the path using QB64PE_PATH.)
endif

QB64PE := $(QB64PE_PATH_FOUND)/qb64pe$(EXTENSION)

$(info Using QB64PE from: $(QB64PE))

QB64PE_FLAGS := -x -w -e -m -f:OptimizeCppProgram=true

TARGET := ANSIPrint64$(EXTENSION)
SOURCE := source/ANSIPrint64.bas
TEST_TARGET := tests/test_ansiprint$(EXTENSION)
TEST_SOURCE := tests/test_ansiprint.bas

rwildcard = $(foreach d,$(wildcard $(1:=/*)),$(call rwildcard,$d,$2) $(filter $(subst *,%,$2),$d))
DEPS := $(call rwildcard,source,*.bas *.bi *.bm *.h *.hpp *.c *.cpp *.ico)

.PHONY: all test clean

all: $(TARGET)

$(TARGET): $(SOURCE) $(DEPS)
	$(QB64PE) $(QB64PE_FLAGS) $(SOURCE) -o $@

test: $(TEST_TARGET)
	$(call FIXPATH,./$(TEST_TARGET))

$(TEST_TARGET): $(TEST_SOURCE) tests/Catch.bi $(DEPS)
	$(QB64PE) $(QB64PE_FLAGS) $(TEST_SOURCE) -o $@

clean:
	-$(RM) $(call FIXPATH,$(TARGET) source/$(TARGET) $(TEST_TARGET))
