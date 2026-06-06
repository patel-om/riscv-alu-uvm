//==============================================================================
// alu_monitor.sv  -  samples (inputs, outputs) when valid is asserted
//==============================================================================
class alu_monitor extends uvm_monitor;
  `uvm_component_utils(alu_monitor)
  virtual alu_if vif;
  uvm_analysis_port #(alu_seq_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
      `uvm_fatal(get_type_name(), "no virtual interface")
  endfunction

  task run_phase(uvm_phase phase);
    forever begin
      @(vif.mon_cb);
      if (vif.mon_cb.valid) begin
        alu_seq_item tr = alu_seq_item::type_id::create("tr");
        tr.a      = vif.mon_cb.a;
        tr.b      = vif.mon_cb.b;
        tr.op     = alu_op_e'(vif.mon_cb.op);
        tr.result = vif.mon_cb.result;
        tr.zero   = vif.mon_cb.zero;
        ap.write(tr);
      end
    end
  endtask
endclass
