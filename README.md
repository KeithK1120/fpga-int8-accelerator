# FPGA Based INT8 Systolic Array AI Accelerator

## Overview

A custom FPGA hardware accelerator for quantized neural network inference and synthetic particle detector event classification, implemented using VHDL on the Digilent Arty S7-25.

The project explores digital hardware design, parallel computing, systolic array architectures, hardware verification, and FPGA based machine learning acceleration.

## Hardware and Tools

- Digilent Arty S7-25 (AMD/Xilinx Spartan-7)
- VHDL
- AMD Vivado
- Python
- NumPy
- PyTorch
- PySerial

## Design Specifications

| Parameter | Target |
|---|---|
| Architecture | Output-stationary systolic array |
| Array size | 4×4 |
| Processing elements | 16 |
| Input precision | Signed INT8 |
| Accumulator precision | Signed INT32 |
| Clock frequency | 100 MHz |
| Communication | USB-UART |
| Theoretical peak throughput | 3.2 GOPS |

## Development Roadmap List

1. **FPGA Bring-Up:** Configure Vivado, verify the Arty S7-25, establish clock and reset signals.
2. **MAC Processing Element:** Build and verify a signed INT8 multiplier with INT32 accumulation and operand forwarding.
3. **2×2 Systolic Array:** Connect four processing elements and verify matrix multiplication with correctly timed inputs.
4. **4×4 Systolic Array:** Scale to 16 processing elements, verify against NumPy, and implement on the FPGA.
5. **Controller and Memory:** Implement matrix buffers, an FSM, and start/busy/done signals.
6. **UART Integration:** Build UART RX/TX modules and a Python interface for transferring matrices and results.
7. **Neural Network:** Generate synthetic particle detector signals, train a classifier, and quantize the model.
8. **System Integration:** Perform neural network matrix operations on the FPGA and verify classification results.
9. **Benchmarking:** Measure latency, throughput, resource utilization, timing performance, and classification accuracy.

## Application

The accelerator will be used to classify synthetic particle detector signals into three categories:

- Valid particle events
- Electronic noise
- Overlapping pulses (pile-up)

## Verification

RTL functionality will be verified using VHDL testbenches and Python/NumPy reference models. Testing will include signed arithmetic, extreme input values, randomized matrices, reset behavior, and consecutive computations.

## Performance Results

| Metric | Result |
|---|---|
| Maximum clock frequency | TBD |
| Matrix multiplication latency | TBD |
| Measured throughput | TBD |
| DSP utilization | TBD |
| LUT utilization | TBD |
| Flip-flop utilization | TBD |
| BRAM utilization | TBD |
| Reference model agreement | TBD |
| Classification accuracy | TBD |

## Project Status

Being developed currently!

## Author

Keith Konopka

Computer Engineering — Stony Brook University
