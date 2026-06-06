//==============================================================================
// alu_sequences.sv  -  stimulus library
//==============================================================================
class alu_base_seq extends uvm_sequence #(alu_seq_item);
  `uvm_object_utils(alu_base_seq)
  function new(string name = "alu_base_seq"); super.new(name); endfunction
endclass

// Exercise every operation once with random operands
class alu_all_ops_seq extends alu_base_seq;
  `uvm_object_utils(alu_all_ops_seq)
  function new(string name = "alu_all_ops_seq"); super.new(name); endfunction
  task body();
    alu_op_e ops[] = '{ALU_ADD, ALU_SUB, ALU_SLL, ALU_SLT, ALU_SLTU,
                       ALU_XOR, ALU_SRL, ALU_SRA, ALU_OR, ALU_AND};
    foreach (ops[i])
      `uvm_do_with(req, {req.op == ops[i];})
  endtask
endclass

// Drive every operation against every operand corner (closes x_op_a, x_op_zero)
class alu_corner_seq extends alu_base_seq;
  `uvm_object_utils(alu_corner_seq)
  function new(string name = "alu_corner_seq"); super.new(name); endfunction
  task body();
    bit [31:0] corners[] = '{32'h0000_0000, 32'hFFFF_FFFF, 32'h8000_0000, 32'h7FFF_FFFF, 32'h1};
    alu_op_e   ops[]     = '{ALU_ADD, ALU_SUB, ALU_SLL, ALU_SLT, ALU_SLTU,
                             ALU_XOR, ALU_SRL, ALU_SRA, ALU_OR, ALU_AND};
    foreach (ops[i])
      foreach (corners[j]) begin
        // a = corner against b = corner, and a = corner against b = same value (for SUB/XOR -> zero)
        `uvm_do_with(req, {req.op == ops[i]; req.a == corners[j]; req.b == corners[j];})
        `uvm_do_with(req, {req.op == ops[i]; req.a == corners[j]; req.b == ~corners[j];})
      end
  endtask
endclass

// Shift operations across the full shift-amount range
class alu_shift_seq extends alu_base_seq;
  `uvm_object_utils(alu_shift_seq)
  function new(string name = "alu_shift_seq"); super.new(name); endfunction
  task body();
    alu_op_e shifts[] = '{ALU_SLL, ALU_SRL, ALU_SRA};
    int amts[]        = '{0, 1, 15, 30, 31};
    foreach (shifts[i])
      foreach (amts[j])
        `uvm_do_with(req, {req.op == shifts[i]; req.b[4:0] == amts[j];
                           req.a == 32'h8765_4321;})
  endtask
endclass

// Constrained-random traffic
class alu_random_seq extends alu_base_seq;
  `uvm_object_utils(alu_random_seq)
  rand int unsigned n = 500;
  function new(string name = "alu_random_seq"); super.new(name); endfunction
  task body();
    repeat (n) `uvm_do(req)
  endtask
endclass
