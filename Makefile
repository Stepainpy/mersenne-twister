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

$(TESTEXE): tests/test.c src/c/32-bit/mt19937_32.c src/c/64-bit/mt19937_64.c
	$(CC) -o $@ $^ -Isrc/c $(CFLAGS)
