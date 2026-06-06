//==============================================================================
// alu_seq_item.sv  -  one ALU operation
//==============================================================================
typedef enum bit [3:0] {
  ALU_ADD=0, ALU_SUB=1, ALU_SLL=2, ALU_SLT=3,  ALU_SLTU=4,
  ALU_XOR=5, ALU_SRL=6, ALU_SRA=7, ALU_OR =8,  ALU_AND =9
} alu_op_e;

class alu_seq_item extends uvm_sequence_item;
  rand bit [31:0] a;
  rand bit [31:0] b;
  rand alu_op_e   op;
       bit [31:0] result;     // captured
       bit        zero;       // captured

  `uvm_object_utils_begin(alu_seq_item)
    `uvm_field_int(a, UVM_ALL_ON)
    `uvm_field_int(b, UVM_ALL_ON)
    `uvm_field_enum(alu_op_e, op, UVM_ALL_ON)
    `uvm_field_int(result, UVM_ALL_ON)
    `uvm_field_int(zero, UVM_ALL_ON)
  `uvm_object_utils_end

  // bias operands toward corner values so random traffic hits edges often
  constraint c_a { a dist { 32'h0000_0000 := 2, 32'hFFFF_FFFF := 2,
                            32'h8000_0000 := 2, 32'h7FFF_FFFF := 2,
                            [32'h1:32'hFFFF_FFFE] := 12 }; }
  constraint c_b { b dist { 32'h0000_0000 := 2, 32'hFFFF_FFFF := 2,
                            32'h8000_0000 := 2, 32'h7FFF_FFFF := 2,
                            [32'h1:32'hFFFF_FFFE] := 12 }; }

  function new(string name = "alu_seq_item"); super.new(name); endfunction
endclass
