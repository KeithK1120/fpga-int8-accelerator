# Development Log

## Project Roadmap

- [x] FPGA bring-up and LED counter
- [x] Signed INT8 multiply-accumulate processing element
- [x] 2x2 systolic array
- [x] 4x4 systolic array
- [x] Matrix controller and memory buffers
- [x] Full accelerator hardware verification
- [x] UART transmitter design and verification
- [x] UART receiver design and verification
- [x] Bidirectional UART hardware verification
- [x] UART communication protocol
- [x] Python reference model
- [x] Python-to-FPGA matrix multiplication
- [x] Synthetic detector signal generation
- [x] Detector classification neural network training
- [x] INT8 quantization and FPGA accelerated inference
- [x] Performance benchmarking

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

### Session 7
- Implemented a parameterizable 8N1 UART transmitter in VHDL with a self checking testbench
- Verified serial communication from the FPGA to PC at 115200 baud using PySerial

### Session 8
- Implemented and verified a UART receiver with two-stage synchronization, midpoint sampling, and framing-error detection
- Verified bidirectional communication between the FPGA and PC at 115200 baud using an automated Python echo test

### Session 9
- Implemented a UART packet controller with checksum validation and integrated the complete FPGA accelerator
- Developed a Python interface and verified FPGA matrix multiplication against NumPy reference results

### Session 10
- Generated 3,000 synthetic detector signals and trained a compact 4-4-3 neural network
- Achieved 97.67% floating point test accuracy and verified independent NumPy inference

### Session 11
- Implemented INT8 quantization and ran neural network matrix operations on the FPGA
- Achieved 97.83% classification accuracy and verified all 4,800 matrix output values against NumPy

### Session 12
- Benchmarked CPU and FPGA inference and verified 100 randomized matrix tests
- Analyzed final resource utilization, timing closure, and UART communication overhead

### Session 13
- Completed project documentation, architecture diagrams, and reproducibility instructions
- Prepared the final hardware demonstration and summarized verification and performance results

[Back to README](../README.md)
