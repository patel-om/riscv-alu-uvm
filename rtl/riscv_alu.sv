//==============================================================================
// riscv_alu.sv  -  RV32I combinational ALU (DUT)
//
// Implements the ten RV32I arithmetic/logic operations used by the EX stage.
// Single-cycle, purely combinational. `zero` supports branch resolution.
//
//   op encoding          RV32I instructions that use it
//   ----------------     ------------------------------------------
//   ALU_ADD  4'h0  a+b            ADD, ADDI, load/store addr, AUIPC
//   ALU_SUB  4'h1  a-b            SUB, BEQ/BNE (via zero)
//   ALU_SLL  4'h2  a<<b[4:0]      SLL, SLLI
//   ALU_SLT  4'h3  signed a<b     SLT, SLTI, BLT/BGE
//   ALU_SLTU 4'h4  unsigned a<b   SLTU, SLTIU, BLTU/BGEU
//   ALU_XOR  4'h5  a^b            XOR, XORI
//   ALU_SRL  4'h6  a>>b[4:0]      SRL, SRLI
//   ALU_SRA  4'h7  a>>>b[4:0]     SRA, SRAI
//   ALU_OR   4'h8  a|b            OR, ORI
//   ALU_AND  4'h9  a&b            AND, ANDI
//==============================================================================
module riscv_alu #(
  parameter int XLEN = 32
)(
  input  logic [XLEN-1:0] a,
  input  logic [XLEN-1:0] b,
  input  logic [3:0]      op,
  output logic [XLEN-1:0] result,
  output logic            zero
);

  localparam logic [3:0] ALU_ADD  = 4'h0;
  localparam logic [3:0] ALU_SUB  = 4'h1;
  localparam logic [3:0] ALU_SLL  = 4'h2;
  localparam logic [3:0] ALU_SLT  = 4'h3;
  localparam logic [3:0] ALU_SLTU = 4'h4;
  localparam logic [3:0] ALU_XOR  = 4'h5;
  localparam logic [3:0] ALU_SRL  = 4'h6;
  localparam logic [3:0] ALU_SRA  = 4'h7;
  localparam logic [3:0] ALU_OR   = 4'h8;
  localparam logic [3:0] ALU_AND  = 4'h9;

  localparam int SHAMT_W = $clog2(XLEN);          // 5 bits for XLEN=32
  logic [SHAMT_W-1:0] shamt;
  assign shamt = b[SHAMT_W-1:0];

  always_comb begin
    unique case (op)
      ALU_ADD  : result = a + b;
      ALU_SUB  : result = a - b;
      ALU_SLL  : result = a << shamt;
      ALU_SLT  : result = ($signed(a) <  $signed(b)) ? 32'd1 : 32'd0;
      ALU_SLTU : result = (a < b)                    ? 32'd1 : 32'd0;
      ALU_XOR  : result = a ^ b;
      ALU_SRL  : result = a >> shamt;
      ALU_SRA  : result = $unsigned($signed(a) >>> shamt);
      ALU_OR   : result = a | b;
      ALU_AND  : result = a & b;
      default  : result = '0;                       // reserved encodings
    endcase
  end

  assign zero = (result == '0);

endmodule
