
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
| Theoretical Peak Performance | 3.2 GOPS |
| Communication | USB-UART |

## Project Roadmap

- [x] FPGA bring-up and LED counter
- [ ] Signed INT8 multiply-accumulate processing element
- [ ] 2x2 systolic array
- [ ] 4x4 systolic array
- [ ] Matrix controller and memory buffers
- [ ] Python reference model
- [ ] UART hardware/software interface
- [ ] Particle detector event classification
- [ ] Performance benchmarking

## Repository Structure

    bringup/
        led_blink.vhd
        tb_led_blink.vhd
        arty_s7_25.xdc

## Development Log

### Day 1 - December 21, 2026

- Implemented an LED counter in VHDL with a self-checking testbench.
- Generated a bitstream and programmed the Arty S7-25.

## Project Status

Currently working on it
