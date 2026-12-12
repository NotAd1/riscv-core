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

## Tools

Free and open source: the [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build)
(Icarus Verilog, Verilator, GTKWave, Yosys, SymbiYosys).
