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
- [ ] 4x4 systolic array
- [ ] Matrix controller and memory buffers
- [ ] Python reference model
- [ ] UART hardware/software interface
- [ ] Particle detector event classification
- [ ] Performance benchmarking

## Repository Structure

```
fpga-int8-accelerator/
├── README.md
├── bringup/
│   ├── led_blink.vhd
│   ├── tb_led_blink.vhd
│   └── arty_s7_25.xdc
└── mac/
    ├── mac_pe.vhd
    ├── mac_selftest.vhd
    ├── tb_mac_pe.vhd
    ├── tb_mac_selftest.vhd
    ├── arty_mac_test.xdc
    ├── systolic_array_2x2.vhd
    └── tb_systolic_array_2x2.vhd
```

## Development Log

### Session 1

- Implemented an LED counter in VHDL with a self-checking testbench
- Generated a bitstream and programmed the Arty S7-25

### Session 2

- Designed an INT8 multiply-accumulate (MAC) unit with a 32-bit accumulator
- Successfully tested the MAC in simulation and on the Arty S7-25 FPGA using 10 test cases

### Session 3

- Implemented and verified a 2x2 output-stationary INT8 systolic array
- Synthesized the design using four DSP48E1 slices with zero LUTs and slice flip-flops

## Resource Utilization

### 2x2 Systolic Array — Post Synthesis

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| LUTs | 0 | 14,600 | 0.00% |
| Slice Flip-Flops | 0 | 29,200 | 0.00% |
| DSP48E1 | 4 | 80 | 5.00% |
