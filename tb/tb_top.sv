//==============================================================================
// tb_top.sv  -  clock, DUT, interface, SVA bind, run_test
//   (ALU is combinational; the clock only paces the testbench)
//==============================================================================
`timescale 1ns/1ps
module tb_top;
  import uvm_pkg::*;
  import alu_pkg::*;
  `include "uvm_macros.svh"

  localparam int XLEN = 32;

  logic clk = 0;
  always #5 clk = ~clk;

  alu_if #(.XLEN(XLEN)) vif(.clk(clk));

  riscv_alu #(.XLEN(XLEN)) dut (
    .a(vif.a), .b(vif.b), .op(vif.op),
    .result(vif.result), .zero(vif.zero)
  );

  bind riscv_alu alu_sva #(.XLEN(XLEN)) u_sva (
    .clk(tb_top.clk), .a(a), .b(b), .op(op), .result(result), .zero(zero)
  );

  initial begin
    uvm_config_db#(virtual alu_if)::set(null, "*", "vif", vif);
    run_test();
  end

  initial begin
    #1ms;
    `uvm_fatal("TIMEOUT", "global watchdog expired")
  end
endmodule
