#==============================================================================
# Questa / ModelSim Makefile  -  RV32I ALU UVM
#   make            -> default smoke test
#   make TEST=axil_random_test
#   make cov         -> run with coverage, generate report
#   make gui         -> launch waveform GUI
#   make clean
#==============================================================================
TEST     ?= alu_smoke_test
SEED     ?= random
UVM_VERB ?= UVM_MEDIUM
WORK      = work
FILES     = -f sim/files.f

.PHONY: comp run cov gui clean

comp:
	vlib $(WORK)
	vlog -sv +acc -L $(UVM_HOME) $(FILES)

run: comp
	vsim -c tb_top -do "run -all; quit" \
	  +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(UVM_VERB) -sv_seed $(SEED)

cov: comp
	vsim -c tb_top -coverage -do "coverage save -onexit cov.ucdb; run -all; quit" \
	  +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(UVM_VERB) -sv_seed $(SEED)
	vcover report -details -html -htmldir cov_report cov.ucdb
	@echo "Coverage HTML -> cov_report/index.html"

gui: comp
	vsim tb_top -do "add wave -r /*; run -all" \
	  +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(UVM_VERB) -sv_seed $(SEED)

regress: comp
	@for t in alu_smoke_test alu_corner_test alu_random_test alu_full_test; do \
	  echo "=== $$t ==="; \
	  vsim -c tb_top -do "run -all; quit" +UVM_TESTNAME=$$t -sv_seed random | tee log_$$t.txt; \
	done

clean:
	rm -rf $(WORK) transcript *.wlf *.ucdb cov_report vsim.* log_*.txt
