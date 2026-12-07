CXX = g++
CXXFLAGS = -O2 -std=c++17 -Wall -Wextra
PROGS = ross_static generations sir rossmac limits

all: $(PROGS)
%: %.cpp
	$(CXX) $(CXXFLAGS) -o $@ $<

run: all
	for p in $(PROGS); do echo "=== $$p"; ./$$p; done | tee run_output.txt

clean:
	rm -f $(PROGS) *.dat

.PHONY: all run clean
