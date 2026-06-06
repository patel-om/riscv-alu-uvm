//==============================================================================
// alu_sva.sv  -  assertion-based functional check of the ALU (bound to DUT)
//
// These properties independently re-derive each operation, acting as a
// formal-style golden check alongside the UVM scoreboard.
//==============================================================================
module alu_sva #(parameter int XLEN = 32)(
  input logic clk,
  input logic [XLEN-1:0] a, b, result,
  input logic [3:0] op,
  input logic zero
);
  localparam logic [3:0] ALU_ADD=0, ALU_SUB=1, ALU_SLL=2, ALU_SLT=3, ALU_SLTU=4,
                         ALU_XOR=5, ALU_SRL=6, ALU_SRA=7, ALU_OR=8, ALU_AND=9;

  default clocking cb @(posedge clk); endclocking

  // zero flag must always reflect the result
  A_ZERO: assert property (zero == (result == '0));

  // per-operation functional correctness
  A_ADD : assert property (op==ALU_ADD  |-> result == (a + b));
  A_SUB : assert property (op==ALU_SUB  |-> result == (a - b));
  A_SLL : assert property (op==ALU_SLL  |-> result == (a << b[4:0]));
  A_SLT : assert property (op==ALU_SLT  |-> result == (($signed(a) <  $signed(b)) ? 1 : 0));
  A_SLTU: assert property (op==ALU_SLTU |-> result == ((a < b) ? 1 : 0));
  A_XOR : assert property (op==ALU_XOR  |-> result == (a ^ b));
  A_SRL : assert property (op==ALU_SRL  |-> result == (a >> b[4:0]));
  A_SRA : assert property (op==ALU_SRA  |-> result == ($signed(a) >>> b[4:0]));
  A_OR  : assert property (op==ALU_OR   |-> result == (a | b));
  A_AND : assert property (op==ALU_AND  |-> result == (a & b));

  // no unknowns on result for a defined opcode
  A_NO_X: assert property ((op <= ALU_AND) |-> !$isunknown(result));
endmodule
