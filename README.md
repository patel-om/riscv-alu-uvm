# RV32I ALU — UVM Verification Environment

A complete **UVM 1.2** verification environment for a single-cycle **RV32I
Arithmetic Logic Unit**. Demonstrates an independent golden reference model,
assertion-based functional checking, and coverage-driven closure over every
operation and operand corner — the compute-path counterpart to a protocol VIP.

> Runs on Questa/ModelSim and EDA Playground (Aldec Riviera-PRO / Synopsys VCS).

---

## Highlights

| Area | What it shows |
|------|---------------|
| **DUT** | All 10 RV32I ALU ops (ADD/SUB/SLL/SLT/SLTU/XOR/SRL/SRA/OR/AND) + `zero` flag |
| **Reference model** | Independent re-implementation in the scoreboard (golden compare) |
| **Assertions** | Per-operation SVA properties — a formal-style check bound to the DUT |
| **Coverage** | Every op × operand corner, shift-amount (0/1/31), zero-result crosses |
| **Stimulus** | Directed all-ops + exhaustive corner/shift sequences + constrained-random |

## Operation Encoding

| op | Mnemonic | Result | RV32I instructions |
|----|----------|--------|--------------------|
| 0x0 | ADD  | a + b | ADD, ADDI, AUIPC, load/store addr |
| 0x1 | SUB  | a − b | SUB, BEQ/BNE (via `zero`) |
| 0x2 | SLL  | a << b[4:0] | SLL, SLLI |
| 0x3 | SLT  | signed(a) < signed(b) | SLT, SLTI, BLT/BGE |
| 0x4 | SLTU | a < b (unsigned) | SLTU, SLTIU, BLTU/BGEU |
| 0x5 | XOR  | a ^ b | XOR, XORI |
| 0x6 | SRL  | a >> b[4:0] | SRL, SRLI |
| 0x7 | SRA  | a >>> b[4:0] (arith) | SRA, SRAI |
| 0x8 | OR   | a \| b | OR, ORI |
| 0x9 | AND  | a & b | AND, ANDI |

## Block Diagram

```
   uvm_sequence --> sequencer --> driver --> [a,b,op,valid] ==> riscv_alu (DUT)
                                                                     |
                                  monitor <== [result, zero] <======+
                                     | analysis_port         bind | SVA (per-op checks)
                          +----------+-----------+                 v
                          v                      v          (formal-style golden)
                   +---------------+      +---------------+
                   |  scoreboard   |      |   coverage    |
                   | golden ref fn |      +---------------+
                   +---------------+
```

## Directory Layout

```
riscv-alu-uvm/
├── rtl/riscv_alu.sv          # DUT (combinational RV32I ALU)
├── sva/alu_sva.sv            # per-operation assertions (bound to DUT)
├── tb/
│   ├── alu_if.sv             # interface + clocking blocks
│   ├── alu_seq_item.sv       # transaction (corner-biased operands)
│   ├── alu_driver.sv
│   ├── alu_monitor.sv
│   ├── alu_agent.sv
│   ├── alu_scoreboard.sv     # independent golden reference model
│   ├── alu_coverage.sv
│   ├── alu_env.sv
│   ├── alu_pkg.sv
│   ├── tb_top.sv
│   ├── sequences/alu_sequences.sv
│   └── tests/alu_tests.sv
├── sim/files.f
├── docs/testplan.md
└── Makefile
```

## Running (Questa / ModelSim)

```bash
make                        # default: alu_smoke_test (all ops once)
make TEST=alu_corner_test   # operand corners + shift sweep
make TEST=alu_random_test   # 1000 constrained-random ops
make TEST=alu_full_test     # directed + corner + shift + random
make cov                    # coverage + HTML report
make regress                # all tests
```

## Tests

| Test | Purpose |
|------|---------|
| `alu_smoke_test`  | each of the 10 operations once |
| `alu_corner_test` | every op × {0, 0xFFFFFFFF, 0x80000000, 0x7FFFFFFF, 1} + shift sweep |
| `alu_random_test` | 1000 corner-biased random operations |
| `alu_full_test`   | combined closure run |

## Verification Results (representative)

- All tests pass with `*** SCOREBOARD PASSED ***`.
- Functional coverage reaches **100%** after `alu_full_test`.
- All per-operation SVA properties hold; zero assertion failures.

*Author: Om Patel — Design Verification Engineer*
