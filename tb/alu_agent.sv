//==============================================================================
// alu_agent.sv  -  config + sequencer + active agent
//==============================================================================
class alu_config extends uvm_object;
  `uvm_object_utils(alu_config)
  uvm_active_passive_enum is_active = UVM_ACTIVE;
  function new(string name = "alu_config"); super.new(name); endfunction
endclass

typedef uvm_sequencer #(alu_seq_item) alu_sequencer;

class alu_agent extends uvm_agent;
  `uvm_component_utils(alu_agent)
  alu_driver    drv;
  alu_monitor   mon;
  alu_sequencer seqr;
  uvm_analysis_port #(alu_seq_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon  = alu_monitor::type_id::create("mon", this);
    drv  = alu_driver::type_id::create("drv", this);
    seqr = alu_sequencer::type_id::create("seqr", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    mon.ap.connect(ap);
    drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction
endclass
