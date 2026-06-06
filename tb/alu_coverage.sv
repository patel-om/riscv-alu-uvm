//==============================================================================
// alu_coverage.sv  -  functional coverage
//==============================================================================
class alu_coverage extends uvm_subscriber #(alu_seq_item);
  `uvm_component_utils(alu_coverage)
  alu_seq_item tr;
  real cov_pct;

  covergroup cg;
    option.per_instance = 1;

    cp_op : coverpoint tr.op {
      bins ops[] = {ALU_ADD, ALU_SUB, ALU_SLL, ALU_SLT, ALU_SLTU,
                    ALU_XOR, ALU_SRL, ALU_SRA, ALU_OR, ALU_AND};
    }
    cp_a : coverpoint tr.a {
      bins zero    = {32'h0000_0000};
      bins ones    = {32'hFFFF_FFFF};
      bins min_s   = {32'h8000_0000};
      bins max_s   = {32'h7FFF_FFFF};
      bins others  = default;
    }
    cp_b : coverpoint tr.b {
      bins zero    = {32'h0000_0000};
      bins ones    = {32'hFFFF_FFFF};
      bins min_s   = {32'h8000_0000};
      bins max_s   = {32'h7FFF_FFFF};
      bins others  = default;
    }
    // shift amount matters only for shift ops
    cp_shamt : coverpoint tr.b[4:0] iff (tr.op inside {ALU_SLL, ALU_SRL, ALU_SRA}) {
      bins sh0  = {0};
      bins sh1  = {1};
      bins shmid= {[2:30]};
      bins sh31 = {31};
    }
    cp_zero : coverpoint tr.zero { bins not_zero = {0}; bins is_zero = {1}; }

    // every operation exercised against every operand corner
    x_op_a    : cross cp_op, cp_a;
    // every operation seen producing and not producing a zero result
    x_op_zero : cross cp_op, cp_zero;
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    cg = new();
  endfunction

  function void write(alu_seq_item t); tr = t; cg.sample(); endfunction

  function void report_phase(uvm_phase phase);
    cov_pct = cg.get_inst_coverage();
    `uvm_info(get_type_name(), $sformatf("Functional coverage = %0.2f%%", cov_pct), UVM_LOW)
  endfunction
endclass
