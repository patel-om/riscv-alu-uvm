//==============================================================================
// alu_if.sv  -  ALU interface. `clk` and `valid` exist only for testbench
// synchronization/gating; the combinational DUT does not use them.
//==============================================================================
interface alu_if #(parameter int XLEN = 32)(input logic clk);
  logic [XLEN-1:0] a, b;
  logic [3:0]      op;
  logic            valid;        // driver asserts when applying a stimulus
  logic [XLEN-1:0] result;
  logic            zero;

  clocking drv_cb @(posedge clk);
    default input #1step output #1;
    output a, b, op, valid;
    input  result, zero;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1step;
    input a, b, op, valid, result, zero;
  endclocking

  modport drv (clocking drv_cb);
  modport mon (clocking mon_cb);
endinterface
