# FPGA-Based INT8 Systolic Array AI Accelerator

## Overview

An FPGA-based hardware accelerator for quantized AI inference and synthetic particle detector event classification, implemented from scratch in VHDL

## Hardware and Tools

- Digilent Arty S7-25
- AMD/Xilinx Spartan-7 FPGA
- AMD Vivado 2025.2
- VHDL
- Python and NumPy (planned)

## Target Architecture

| Specification | Design Target |
|---|---|
| Array Architecture | 4x4 Output-Stationary Systolic Array |
| Processing Elements | 16 |
| Input Precision | Signed INT8 |
| Accumulator Precision | Signed INT32 |
| Target Clock Frequency | 100 MHz |
| Theoretical Peak Performance | 3.2 GOPS (2 operations per MAC per cycle) |
| Communication | USB-UART |

## Project Roadmap

- [x] FPGA bring-up and LED counter
- [x] Signed INT8 multiply-accumulate processing element
- [x] 2x2 systolic array
- [x] 4x4 systolic array
- [x] Matrix controller and memory buffers
- [ ] Python reference model
- [ ] UART hardware/software interface
- [ ] Particle detector event classification
- [ ] Performance benchmarking

## Repository Structure

```
├── bringup/
│   ├── arty_s7_25.xdc
│   ├── led_blink.vhd
│   └── tb_led_blink.vhd
├── mac/
|   ├── accelerator_selftest.vhd
│   ├── arty_mac_test.xdc
│   ├── mac_pe.vhd
│   ├── mac_selftest.vhd
│   ├── matrix_controller.vhd
│   ├── systolic_array.vhd
│   ├── systolic_array_2x2.vhd
|   ├── tb_accelerator_selftest.vhd
│   ├── tb_mac_pe.vhd
│   ├── tb_mac_selftest.vhd
│   ├── tb_matrix_controller.vhd
│   ├── tb_systolic_array.vhd
│   └── tb_systolic_array_2x2.vhd
└── README.md
```

## Development Log

### Session 1

- Implemented an LED counter in VHDL with a self-checking testbench
- Generated a bitstream and programmed the Arty S7-25

### Session 2

- Designed an INT8 multiply-accumulate (MAC) unit with a 32-bit accumulator
- Tested the MAC in simulation and on the Arty S7-25 FPGA using 10 test cases

### Session 3

- Implemented and verified a 2x2 output-stationary INT8 systolic array
- Synthesized the design using four DSP48E1 slices with zero LUTs and slice flip-flops

### Session 4
- Implemented a parameterizable systolic array with 16 parallel INT8 MACs and an automated testbench
- Synthesized using 16 DSPs (20%), 8 flip-flops, 0 LUTs, and 0 BRAM

### Session 5
- Implemented an automatic matrix controller with input/output buffers, operand scheduling, and a self checking testbench
- Synthesized using 16 DSPs (20%), 182 LUTs, and 785 flip-flops

### Session 6
- Implemented and programmed the complete 4x4 INT8 systolic-array self-test on the Arty S7-25 FPGA
- Verified three matrix test cases (mixed-sign, identity, and INT8 boundary) and 12-cycle transaction latency with zero timing violations

## Resource Utilization

### 2x2 Systolic Array

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| LUTs | 0 | 14,600 | 0.00% |
| Slice Flip-Flops | 0 | 29,200 | 0.00% |
| DSP48E1 | 4 | 80 | 5.00% |

### 4x4 Systolic Array

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| LUTs | 0 | 14,600 | 0.00% |
| Flip-Flops | 8 | 29,200 | 0.03% |
| DSP48E1 | 16 | 80 | 20.00% |
| BRAM | 0 | 45 | 0.00% |

### 4x4 Systolic Array with Matrix Controller

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| LUTs | 182 | 14,600 | 1.25% |
| Flip-Flops | 785 | 29,200 | 2.69% |
| DSP48E1 | 16 | 80 | 20.00% |
| BRAM | Unconfirmed | 45 | N/A |
| Inferred Latches | 0 | - | - |

### Full 4x4 Accelerator Self-Test

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| LUTs | 256 | 14,600 | 1.75% |
| Flip-Flops | 542 | 29,200 | 1.86% |
| DSP48E1 | 16 | 80 | 20.00% |
| I/O | 3 | 150 | 2.00% |
