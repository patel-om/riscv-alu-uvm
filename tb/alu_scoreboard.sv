//==============================================================================
// alu_scoreboard.sv  -  golden reference model + checker
//==============================================================================
class alu_scoreboard extends uvm_subscriber #(alu_seq_item);
  `uvm_component_utils(alu_scoreboard)
  int num_checks, num_errors;

  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  // independent reference implementation of the RV32I ALU
  function bit [31:0] ref_alu(alu_op_e op, bit [31:0] a, bit [31:0] b);
    bit [4:0] sh = b[4:0];
    case (op)
      ALU_ADD  : return a + b;
      ALU_SUB  : return a - b;
      ALU_SLL  : return a << sh;
      ALU_SLT  : return ($signed(a) <  $signed(b)) ? 32'd1 : 32'd0;
      ALU_SLTU : return (a < b)                    ? 32'd1 : 32'd0;
      ALU_XOR  : return a ^ b;
      ALU_SRL  : return a >> sh;
      ALU_SRA  : return $unsigned($signed(a) >>> sh);
      ALU_OR   : return a | b;
      ALU_AND  : return a & b;
      default  : return 32'd0;
    endcase
  endfunction

  function void write(alu_seq_item tr);
    bit [31:0] exp_res  = ref_alu(tr.op, tr.a, tr.b);
    bit        exp_zero = (exp_res == 32'd0);
    num_checks++;
    if (tr.result !== exp_res || tr.zero !== exp_zero) begin
      num_errors++;
      `uvm_error("SCB", $sformatf("MISMATCH op=%s a=%08h b=%08h | exp res=%08h z=%0b | got res=%08h z=%0b",
                 tr.op.name(), tr.a, tr.b, exp_res, exp_zero, tr.result, tr.zero))
    end else begin
      `uvm_info("SCB", $sformatf("ok op=%s a=%08h b=%08h res=%08h", tr.op.name(), tr.a, tr.b, tr.result), UVM_HIGH)
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SCB", $sformatf("checks=%0d errors=%0d", num_checks, num_errors), UVM_LOW)
    if (num_errors == 0 && num_checks > 0)
      `uvm_info("SCB", "*** SCOREBOARD PASSED ***", UVM_LOW)
    else if (num_errors > 0)
      `uvm_error("SCB", "*** SCOREBOARD FAILED ***")
  endfunction
endclass
