.PHONY: verify-p-biased verify-uniform verify-all paper

verify-p-biased:
	cd lean_p_biased && ./build.sh && ./crosscheck.sh

verify-uniform:
	cd lean_uniform && ./build.sh && ./crosscheck.sh

verify-all: verify-p-biased verify-uniform

paper:
	cd paper && tectonic -X compile emc_three_disjoint.tex
