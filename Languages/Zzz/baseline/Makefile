NTIMES=5

export NTIMES

include ../../../config.env

ifndef GCC_PATH
$(error GCC_PATH is not set.)
endif

compile:
	$(GCC_PATH) -pipe -Wall -O3 -fomit-frame-pointer -march=ivybridge -fopenmp baseline.c -o baseline.gcc_run 
	
measure:
	sudo modprobe msr
	sudo ../../../RAPL/main "./baseline.gcc_run 21" Zzz baseline $(NTIMES)

run:
	./baseline.gcc_run 21

mem:
	/usr/bin/time -v ./baseline.gcc_run 21

clean:
	rm -f *.gcc_run
	rm -f out
