# Pipelined RISC-V Processor (RV32I)

A five-stage pipelined RISC-V processor implemented in Verilog, featuring hazard detection, data forwarding, branch handling, a custom assembler, and an automated C++/Verilator verification framework.

## Overview

This project implements an RV32I processor using a classic five-stage pipeline:

1. **Instruction Fetch (IF)** – Fetches instructions from instruction memory.
2. **Instruction Decode (ID)** – Decodes instructions, reads registers, generates immediates, and produces control signals.
3. **Execute (EX)** – Performs ALU operations, evaluates branches, and calculates jump targets.
4. **Memory Access (MEM)** – Performs data memory read and write operations.
5. **Write Back (WB)** – Writes the selected execution or memory result back to the register file.

## Architecture

The processor uses four pipeline registers to transfer instruction data and control signals between stages:

- IF/ID
- ID/EX
- EX/MEM
- MEM/WB

## Architecture Diagram

![RISC-V Processor Architecture](./docs/architecture.png)

## Five-Stage Datapath

![RISC-V Datapath](./docs/datapath.png)

## Key Features

## Key Features

## Key Features

- Five-stage pipelined RV32I processor.
- 32-register register file.
- ALU supporting arithmetic and logical operations.
- Immediate generation and instruction decoding.
- Data forwarding from MEM and WB stages.
- Load-use hazard detection and pipeline stalls.
- Branch and jump handling with pipeline flushing.
- Separate instruction and data memories.
- Custom assembly-to-machine-code assembler.
- C++ reference model for architectural verification.
- Verilator-based RTL simulation and automated regression testing.

## Technology Stack

| Component | Technology |
|---|---|
| Hardware Description | Verilog |
| Reference Model | C++ |
| RTL Simulation | Verilator |
| Waveform Analysis | GTKWave |
| Synthesis | Yosys |
| Development Environment | VS Code |
| Version Control | Git and GitHub |

## Verification

The processor was verified using individual module tests and integration-level testbenches.

**Regression results:**

| Metric | Result |
|---|---:|
| Total testbenches | 33 |
| Passed | 33 |
| Failed | 0 |

The C++ reference model was compared against the RTL implementation using Verilator.

- Register comparison: PASSED
- Memory comparison: PASSED
- RTL vs C++ reference model: PASSED

## Performance Analysis

A benchmark program containing 10 committed instructions was executed.

| Metric | Result |
|---|---:|
| Instructions executed | 10 |
| Total cycles | 15 |
| CPI | 1.5 |
| Assumed clock frequency | 100 MHz |
| Calculated throughput | 66.667 MIPS |

*Throughput is calculated using the assumed 100 MHz clock frequency. It is not a measured maximum operating frequency.*

## Synthesis

The RTL was synthesized using Yosys for generic logic mapping.

Synthesis and topological timing analysis were performed to examine the processor's logic structure and critical path.

The reported generic cell statistics are synthesis estimates, not physical ASIC area or FPGA resource measurements.

## Waveform Analysis

GTKWave was used to inspect simulation waveforms, including the clock, reset, program counter, and instruction signals.

## Repository Structure

```text
RISC-V-Processor/
├── rtl/                 # Processor RTL modules
├── verification/        # Testbenches and verification framework
├── simulation/          # Performance simulation testbench
├── programs/            # Assembly and machine-code programs
├── docs/                # Architecture diagrams and documentation
├── run_regression.sh    # Automated regression script
└── README.md
```

## Future Improvements

- Compare pipelined performance against a non-pipelined baseline.
- Expand instruction coverage and architectural corner-case verification.
- Perform FPGA implementation and hardware timing analysis.

## Author

**Vedika Patil**

B.Tech – Electronics Engineering (VLSI Design & Technology)

GitHub: [@vdksp22](https://github.com/vdksp22)

---

*An academic hardware design and verification project focused on processor architecture, RTL development, pipelining, and verification.*
