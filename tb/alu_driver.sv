//==============================================================================
// alu_driver.sv  -  applies one operation per clock, asserts valid
//==============================================================================
class alu_driver extends uvm_driver #(alu_seq_item);
  `uvm_component_utils(alu_driver)
  virtual alu_if vif;
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
      `uvm_fatal(get_type_name(), "no virtual interface")
  endfunction

  task run_phase(uvm_phase phase);
    vif.drv_cb.valid <= 0;
    vif.drv_cb.a <= 0; vif.drv_cb.b <= 0; vif.drv_cb.op <= 0;
    @(vif.drv_cb);
    forever begin
      seq_item_port.get_next_item(req);
      vif.drv_cb.a     <= req.a;
      vif.drv_cb.b     <= req.b;
      vif.drv_cb.op    <= req.op;
      vif.drv_cb.valid <= 1'b1;
      @(vif.drv_cb);
      vif.drv_cb.valid <= 1'b0;     // de-assert until next item is ready
      seq_item_port.item_done();
    end
  endtask
endclass
