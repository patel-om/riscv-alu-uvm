//==============================================================================
// alu_tests.sv  -  test library
//==============================================================================
class alu_base_test extends uvm_test;
  `uvm_component_utils(alu_base_test)
  alu_env env;
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = alu_env::type_id::create("env", this);
  endfunction
  function void end_of_elaboration_phase(uvm_phase phase);
    uvm_top.print_topology();
  endfunction
  task run_phase(uvm_phase phase);
    phase.phase_done.set_drain_time(this, 50ns);
  endtask
endclass

class alu_smoke_test extends alu_base_test;
  `uvm_component_utils(alu_smoke_test)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase);
    alu_all_ops_seq s = alu_all_ops_seq::type_id::create("s");
    super.run_phase(phase);
    phase.raise_objection(this);
    s.start(env.agent.seqr);
    phase.drop_objection(this);
  endtask
endclass

class alu_corner_test extends alu_base_test;
  `uvm_component_utils(alu_corner_test)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase);
    alu_corner_seq c = alu_corner_seq::type_id::create("c");
    alu_shift_seq  s = alu_shift_seq::type_id::create("s");
    super.run_phase(phase);
    phase.raise_objection(this);
    c.start(env.agent.seqr);
    s.start(env.agent.seqr);
    phase.drop_objection(this);
  endtask
endclass

class alu_random_test extends alu_base_test;
  `uvm_component_utils(alu_random_test)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase);
    alu_random_seq s = alu_random_seq::type_id::create("s");
    super.run_phase(phase);
    phase.raise_objection(this);
    void'(s.randomize() with { n == 1000; });
    s.start(env.agent.seqr);
    phase.drop_objection(this);
  endtask
endclass

// Full regression in one test: directed corners + shifts + random closure
class alu_full_test extends alu_base_test;
  `uvm_component_utils(alu_full_test)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase);
    alu_all_ops_seq a = alu_all_ops_seq::type_id::create("a");
    alu_corner_seq  c = alu_corner_seq::type_id::create("c");
    alu_shift_seq   s = alu_shift_seq::type_id::create("s");
    alu_random_seq  r = alu_random_seq::type_id::create("r");
    super.run_phase(phase);
    phase.raise_objection(this);
    a.start(env.agent.seqr);
    c.start(env.agent.seqr);
    s.start(env.agent.seqr);
    void'(r.randomize() with { n == 1000; });
    r.start(env.agent.seqr);
    phase.drop_objection(this);
  endtask
endclass
