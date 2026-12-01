# Compileaza fiecare fisier .cpp din folder intr-un executabil in bin/
#   make         -> construieste tot
#   make clean   -> sterge bin/
CXX      ?= g++
CXXFLAGS ?= -std=c++17 -Wall -Wextra -O1
SURSE    := $(wildcard *.cpp)
PROGRAME := $(patsubst %.cpp,bin/%,$(SURSE))

all: $(PROGRAME)

bin/%: %.cpp
	@mkdir -p bin
	$(CXX) $(CXXFLAGS) -o $@ $<

clean:
	rm -rf bin

.PHONY: all clean
