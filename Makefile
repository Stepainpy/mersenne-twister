.PHONY: all test clean

TESTNAME = tp

CC = gcc
CFLAGS += -std=c89 -O2 -s
CFLAGS += -Wall -Wextra -pedantic

ifeq ($(OS),Windows_NT)
TESTEXE = $(TESTNAME).exe
else
TESTEXE = $(TESTNAME)
endif

all: test

clean:
	rm -f $(TESTEXE)

test: $(TESTEXE)

$(TESTEXE): tests/test.c \
32-bit/mt19937_32.h 32-bit/mt19937_32.c \
64-bit/mt19937_64.h 64-bit/mt19937_64.c
	$(CC) -o $@ $^ -I. $(CFLAGS)
