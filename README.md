# riscv-core

A RISC-V (RV32I) CPU written from scratch in SystemVerilog.

## Plan

1. **Single-cycle RV32I core**: ALU, register file, immediate generator,
   decoder, datapath. Runs real RISC-V programs in simulation.
2. **5-stage pipeline**: forwarding, hazard detection, branch prediction.
3. **Verification**: compare against Spike, pass `riscv-arch-test`, and prove
   ISA compliance with `riscv-formal`.
4. **Custom `dot4` instruction**: four int8 multiply-accumulates per instruction.
5. **FPGA**: CoreMark and int8 MNIST, with and without `dot4`, benchmarked
   against same-class open-source cores (VexRiscv, Ibex) on the same FPGA.

## Layout

| Folder | Contents |
|---|---|
| `rtl/` | The hardware (synthesizable SystemVerilog) |
| `tb/`  | Testbenches |
| `formal/` | Formal properties and SymbiYosys configs |
| `img/` | Images used in this README |

## Tools

Free and open source: the [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build)
(Icarus Verilog, Verilator, GTKWave, Yosys, SymbiYosys).

## Verification

### Register file: formal proof (SymbiYosys)

The register file properties in `formal/regfile_formal.sv` are proven by
k-induction (run `sby -f regfile.sby` from the `formal/` folder).

Properties proven:
- x0 always reads 0 (both read ports)
- both read ports return the same data for the same address
- a written value reads back on the next cycle (both read ports)
- with no write (`we=0`), a port reading the same address returns the same data
- a write does not change any other register (a port reading a different address than the one written returns the same data)

**Solver note:** with the default yices solver, the proof stalled after adding
the no-write property. Switching the engine to Bitwuzla (`smtbmc bitwuzla`)
proves it in seconds; ABC PDR also passes.

**Bug injection:** I injected a bug into the register file (removed the x0
check on read port 1) to test that the property check fails. The proof
failed and produced a counterexample, shown below: `rs1_addr` is 0, but
`rs1_data` reads the garbage value `0x80000000` stored in `regs[0]`.

![x0 counterexample](img/x0_counterexample.png)

**Bug injection 2:** I removed the `we` check from the register file's write,
so it writes on every cycle. The no-write property (`we=0` → no change) failed
at step 2: `we` stays 0 and port 2 keeps reading register 16 (`0x10`), yet
`rs2_data` changes from `0xFFFFFFFF` to `0x00000000` at the clock edge, because
`rd_data` was written into it anyway. Before this property existed, none of the
other properties would have caught this bug.

![we=0 counterexample](img/we0_counterexample.png)

### ALU: formal proof (SymbiYosys)

`formal/alu_formal.sv` proves every ALU operation for all possible inputs
(run `sby -f alu.sby` from `formal/`). Each property checks the operation a
different way than the RTL computes it, so the check is not circular:

| Op | Checked as |
|---|---|
| ADD / SUB | `result - a == b` / `result + b == a` |
| AND / OR | De Morgan: `~(~a \| ~b)` / `~(~a & ~b)` |
| XOR | `(result ^ b) == a` |
| SLL / SRL | multiply / divide by `2^shamt` |
| SRA | positive `a`: same as SRL; negative `a`: `~((~a) >> shamt)` |
| SLT | different signs → the negative one is smaller; same signs → unsigned borrow |
| SLTU | borrow bit of a 33-bit `a - b` |
| unused opcodes | result is 0 |

**Bug injection 3:** I changed SRA's `>>>` to `>>` (logical shift). The
negative-SRA property failed: `a = 0xFFFF3FFE` (negative), shift amount 1, and
the result was `0x7FFF9FFF` instead of `0xFFFF9FFF`. A 0 was shifted into the
sign bit instead of a 1.

![ALU SRA counterexample](img/alu_op7_cex.png)
