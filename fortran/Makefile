FC = gfortran
FFLAGS = -O2 -std=f2008 -Wall -Wextra
PROGS = ross_static generations sir rossmac limits

all: $(PROGS)
%: %.f90
	$(FC) $(FFLAGS) -o $@ $<

run: all
	for p in $(PROGS); do echo "=== $$p"; ./$$p; done | tee run_output.txt

plots: run
	gnuplot plots.gp

clean:
	rm -f $(PROGS) *.dat *.mod
