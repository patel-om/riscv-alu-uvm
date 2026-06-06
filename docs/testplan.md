# Test Plan — RV32I ALU

## Verification Goals
Prove functional correctness of all ten RV32I ALU operations and the `zero`
flag across the full operand space, with emphasis on sign boundaries, shift
amounts, and zero-producing cases.

## Features & Coverage Mapping

| ID | Feature | Stimulus | Check | Coverage |
|----|---------|----------|-------|----------|
| F1  | All 10 operations functional | all_ops, full | golden ref + per-op SVA | cp_op.ops[] |
| F2  | Signed vs unsigned compare (SLT/SLTU) | corner | ref model | x_op_a (min_s/max_s) |
| F3  | Arithmetic vs logical shift (SRA/SRL) | shift | ref model | cp_shamt, cp_op |
| F4  | Shift by 0 / 1 / 31 | shift | ref model | cp_shamt.sh0/sh1/sh31 |
| F5  | Add/Sub at sign boundaries (overflow wrap) | corner | ref model | x_op_a |
| F6  | Zero-result detection | corner (a==b for SUB/XOR) | zero flag vs ref | x_op_zero |
| F7  | Operand corners (0, all-ones, min, max) | corner | ref model | cp_a, cp_b |
| F8  | Broad random closure | random | ref model | all cross bins |

## Assertions (SVA, bound to DUT)
- `zero == (result == 0)` always.
- One property per operation re-deriving the expected result (formal-style golden).
- No-X on result for any defined opcode.

## Coverage Closure Strategy
1. `alu_smoke_test` hits each op once.
2. `alu_corner_test` closes op × operand-corner and op × zero crosses, plus shifts.
3. `alu_random_test` fills remaining holes; merge UCDBs and inspect.

## Exit Criteria
100% functional coverage, 100% assertion pass, 0 scoreboard errors across seeds.
