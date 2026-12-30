# FPGA-Based INT8 Systolic Array AI Accelerator

## Overview

An FPGA-based INT8 matrix multiplication accelerator built from scratch in VHDL using a 4x4 systolic array. 
The project uses Python and UART communication to support AI inference and synthetic detector signal classification.

## Key Results

- 16 parallel INT8 MAC units with INT32 accumulators
- 1 us internal matrix transaction latency at 12 MHz
- 97.83% accuracy on 600 synthetic detector test events
- 4,800/4,800 FPGA inference matrix outputs verified against NumPy
- 100/100 additional randomized matrix tests passed
- 20% DSP utilization with zero constrained timing violations
- 125.02 events/s benchmarked FPGA-assisted inference throughput

## Hardware and Tools

- Digilent Arty S7-25
- AMD/Xilinx Spartan-7 FPGA
- AMD Vivado 2025.2
- VHDL
- Python and PySerial
- NumPy
- Onboard USB-UART interface
- Scikit-learn
- Matplotlib

## Target Architecture

| Specification | Value |
|---|---|
| Array Architecture | 4x4 Output-Stationary Systolic Array |
| Processing Elements | 16 |
| Input Precision | Signed INT8 |
| Accumulator Precision | Signed INT32 |
| Current FPGA Clock Frequency | 12 MHz |
| Target Clock Frequency | 100 MHz |
| Compute Latency | 10 clock cycles |
| Start-to-Done Latency | 12 clock cycles |
| Internal Transaction Latency | 1 us at 12 MHz |
| Current Theoretical Peak Performance | 384 MOPS at 12 MHz |
| Target Theoretical Peak Performance | 3.2 GOPS at 100 MHz |
| Communication | USB-UART |
| UART Baud Rate | 115200 |
| UART Frame Format | 8N1 |
| Request Packet Size | 35 bytes |
| Response Packet Size | 67 bytes |
| Error Detection | XOR Checksum |
| Response Byte Order | Little-Endian |
| Packet Timeout | 100 ms |

## System Architecture

```mermaid
flowchart TD
    HOST["Python Host"]
    UART["USB-UART Interface"]

    subgraph FPGA["Spartan-7 FPGA"]
        RX["UART Receiver"]
        TX["UART Transmitter"]
        PACKET["Matrix Packet Controller"]
        CTRL["Matrix Controller"]
        ARRAY["4x4 INT8 Systolic Array"]
        PE["16 Parallel MAC Units"]

        RX --> PACKET
        PACKET --> TX
        PACKET <-->|Matrices and results| CTRL
        CTRL <-->|Scheduled operands and accumulators| ARRAY
        ARRAY --- PE
    end

    HOST <--> UART
    UART -->|35-byte request| RX
    TX -->|67-byte response| UART
```

### Systolic Array Dataflow

The accelerator uses an output-stationary systolic array
with 16 processing elements. Matrix A operands propagate
horizontally, while matrix B operands propagate vertically.
Each processing element accumulates its partial sum in a
32-bit accumulator until the matrix multiplication is complete.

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

## Repository Structure

```
├── bringup/
│   ├── arty_s7_25.xdc
│   ├── led_blink.vhd
│   └── tb_led_blink.vhd
├── hardware_test/
│   ├── accelerator_selftest.vhd
│   ├── arty_mac_test.xdc
│   ├── arty_uart_test.xdc
│   ├── arty_uart_echo.xdc
│   ├── mac_selftest.vhd
│   ├── uart_tx_demo.vhd
│   └── uart_echo_demo.vhd
├── rtl/
│   ├── mac_pe.vhd
│   ├── matrix_controller.vhd
│   ├── systolic_array.vhd
│   ├── systolic_array_2x2.vhd
│   ├── uart_tx.vhd
│   ├── uart_rx.vhd
│   ├── matrix_packet_controller.vhd
│   └── fpga_matrix_accelerator.vhd
├── testbench/
│   ├── tb_accelerator_selftest.vhd
│   ├── tb_mac_pe.vhd
│   ├── tb_mac_selftest.vhd
│   ├── tb_matrix_controller.vhd
│   ├── tb_systolic_array.vhd
│   ├── tb_systolic_array_2x2.vhd
│   ├── tb_uart_tx.vhd
│   ├── tb_uart_rx.vhd
│   └── tb_matrix_packet_controller.vhd
├── python/
│   ├── test_uart_echo.py
│   ├── fpga_interface.py
│   ├── generate_signals.py
│   ├── train_detector.py
│   ├── detector_inference.py
│   └── benchmark_accelerator.py
├── data/
│   ├── detector_dataset.npz
│   └── detector_test.npz
├── model/
│   └── detector_model.npz
├── results/
│   ├── simulation/
│   │   ├── systolic_2x2_waveform.png
│   │   ├── matrix_controller_waveform.png
│   │   ├── accelerator_selftest_waveform.png
│   │   ├── uart_tx_waveform.webp
│   │   ├── uart_rx_waveform.webp
│   │   └── matrix_packet_controller_waveform.png
│   ├── synthesis/
│   │   ├── mac_pe_utilization.webp
│   │   ├── systolic_4x4_slice_logic.png
│   │   ├── matrix_controller_slice_logic.png
│   │   ├── accelerator_selftest_utilization.webp
│   │   ├── fpga_accelerator_utilization.webp
│   │   ├── fpga_accelerator_utilization.rpt
│   │   └── fpga_accelerator_hierarchy.rpt
│   ├── timing/
│   │   ├── accelerator_selftest_timing.png
│   │   ├── fpga_accelerator_timing.png
│   │   ├── fpga_accelerator_timing.rpt
│   │   └── fpga_accelerator_clocks.rpt
│   ├── hardware_verification/
│   │   ├── uart_echo_hardware_test.webp
│   │   ├── matrix_accelerator_hardware_test.webp
│   │   ├── fpga_inference_results.png
│   │   ├── fpga_setup.jpg
│   │   └── benchmark_results.png
│   ├── software_verification/
│   │   └── int8_software_results.png
│   ├── benchmarks/
│   │   ├── performance_comparison.png
│   │   ├── fpga_latency_distribution.png
│   │   ├── matrix_latency_samples.csv
│   │   └── inference_trials.csv
│   ├── detector_pulses.png
│   ├── detector_confusion.png
│   ├── detector_int8_confusion.png
│   └── detector_fpga_confusion.png
├── .gitignore
├── LICENSE
├── requirements.txt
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

### Full FPGA Accelerator

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| LUTs | 468 | 14,600 | 3.21% |
| Flip-Flops | 1,155 | 29,200 | 3.96% |
| DSP48E1 | 16 | 80 | 20.00% |
| I/O | 4 | 150 | 2.67% |

### UART Performance and Verification

| Parameter | Value |
|---|---:|
| System Clock Frequency | 12 MHz |
| Target Baud Rate | 115200 |
| Calculated Actual Baud Rate | 115384.6 |
| Baud Rate Error | +0.16% |
| Clock Cycles per Bit | 104 |
| Clock Cycles per Byte | 1040 |
| Bit Duration | 8.67 us |
| Byte Transmission Duration | 86.67 us |
| Frame Format | 8N1 |
| Bit Order | LSB First |
| Start Bit Midpoint Sampling | 52 clock cycles |
| Input Synchronization | Two-stage flip-flop synchronizer |
| Framing Error Detection | Implemented |
| Bidirectional Communication | Verified |
| Hardware Echo Test | 6/6 passed |

### UART Packet Protocol

| Field | Request | Response |
|---|---|---|
| Header | 0xA5 0x5A | 0x5A 0xA5 |
| Payload | Two INT8 matrices | One INT32 matrix |
| Payload Size | 32 bytes | 64 bytes |
| Checksum | 1 byte XOR | 1 byte XOR |
| Total Packet Size | 35 bytes | 67 bytes |

### End-to-End Accelerator Performance

| Parameter | Value |
|---|---:|
| Matrix Dimensions | 4x4 |
| MAC Operations per Matrix Multiplication | 64 |
| Internal Compute Latency | 10 clock cycles |
| Internal Transaction Latency | 1 us |
| Ideal UART Request Transmission Time | 3.04 ms |
| Ideal UART Response Transmission Time | 5.82 ms |
| Ideal Total UART Transmission Time | 8.85 ms |
| Reference Implementation | NumPy INT32 Matrix Multiplication |
| Hardware Verification Tests | 23/23 passed |
| Randomized Matrix Tests | 20/20 passed |
| Output Values Verified | 368 |
| Measured Average Transaction Latency | 15.256 ms |
| Measured Minimum Transaction Latency | 13.766 ms |
| Measured Maximum Transaction Latency | 15.843 ms |

### Accelerator Self Test Timing Summary

| Parameter | Value |
|---|---:|
| Clock Frequency | 12 MHz |
| Worst Negative Slack (WNS) | +73.309 ns |
| Worst Hold Slack (WHS) | +0.111 ns |
| Total Negative Slack (TNS) | 0 ns |
| Total Hold Slack (THS) | 0 ns |
| Failing Timing Endpoints | 0 |
| Timing Constraints Met | Yes |

### Full FPGA Accelerator Timing Summary

| Parameter | Value |
|---|---:|
| Clock Frequency | 12 MHz |
| Worst Negative Slack (WNS) | +71.425 ns |
| Worst Hold Slack (WHS) | +0.130 ns |
| Total Negative Slack (TNS) | 0 ns |
| Total Hold Slack (THS) | 0 ns |
| Worst Pulse Width Slack | +41.166 ns |
| Failing Timing Endpoints | 0 |
| Timing Constraints Met | Yes |

## RTL and Hardware Verification

### Physical FPGA Setup

![FPGA Setup](results/hardware_verification/fpga_setup.jpg)

Arty S7-25 running FPGA-accelerated INT8 inference on
600 synthetic detector signals with 97.83% classification accuracy.

### Full FPGA Accelerator Resource Utilization

![Full Accelerator Utilization](results/synthesis/fpga_accelerator_utilization.webp)

### Full FPGA Accelerator Timing Closure

![Full Accelerator Timing](results/timing/fpga_accelerator_timing.png)

### Matrix Controller Simulation

![Matrix Controller](results/simulation/matrix_controller_waveform.png)

### Accelerator Self-Test Resource Utilization

![Resource Utilization](results/synthesis/accelerator_selftest_utilization.webp)

### Accelerator Self-Test Timing Closure

![Timing Summary](results/timing/accelerator_selftest_timing.png)

### Physical Hardware Verification

- [UART Echo Test Results](results/hardware_verification/uart_echo_hardware_test.webp)
- [Full FPGA Matrix Verification Results](results/hardware_verification/matrix_accelerator_hardware_test.webp)

## Detector Signal Classification

A compact neural network was developed to classify synthetic detector
signals into noise, single-pulse, and pile-up categories.
The network architecture was designed to integrate with the 4x4
INT8 systolic array.

| Parameter | Value |
|---|---:|
| Dataset Size | 3,000 |
| Samples per Signal | 128 |
| Extracted Features | 4 |
| Training Examples | 2,400 |
| Testing Examples | 600 |
| Network Architecture | 4-4-3 |
| Trainable Parameters | 35 |
| Floating-Point Test Accuracy | 97.67% |
| Noise Recall | 100% |
| Single-Pulse Recall | 98% |
| Pile-up Recall | 95% |
| Manual NumPy Inference Verification | Passed |

### Example Detector Signals

![Detector Signals](results/detector_pulses.png)

### Confusion Matrix

![Confusion Matrix](results/detector_confusion.png)

### FPGA Accelerated INT8 Inference

```mermaid
flowchart TD
    A["Four Detector Events"] --> B["Feature Normalization and INT8 Quantization"]
    B --> C["Layer 1 Matrix Multiplication - FPGA"]
    C --> D["Rescaling, Bias, ReLU and Requantization - Python"]
    D --> E["Layer 2 Matrix Multiplication - FPGA"]
    E --> F["Rescaling, Bias and Argmax - Python"]
    F --> G["Noise / Single Pulse / Pile-up"]

    style C fill:#2563eb,color:#ffffff
    style E fill:#2563eb,color:#ffffff
```

The trained neural network was quantized to INT8, with matrix
multiplication performed on the FPGA and the remaining
inference operations handled by Python.

| Parameter | Value |
|---|---:|
| Floating-Point Accuracy | 97.67% |
| INT8 Software Accuracy | 97.83% |
| FPGA-Assisted Accuracy | 97.83% |
| Test Events | 600 |
| Verified Matrix Transactions | 300/300 |
| Verified INT32 Outputs | 4800/4800 |
| Noise Recall | 100% |
| Single-Pulse Recall | 98.5% |
| Pile-up Recall | 95% |
| Mean Matrix Transaction Latency | 15.512 ms |
| Total Inference Time | 4.804 s |
| Amortized Inference Latency | 8.007 ms/event |
| Throughput | 124.89 events/s |

The FPGA matrix results matched the INT8 software reference exactly.

### FPGA Inference Confusion Matrix

![FPGA Inference Confusion Matrix](results/detector_fpga_confusion.png)

### FPGA Hardware Verification

![FPGA Inference Results](results/hardware_verification/fpga_inference_results.png)

## Performance Benchmarking

### Computational Performance

| Metric | Value |
|---|---:|
| Theoretical Peak Performance | 384 MOPS |
| Useful Compute Throughput per Matrix | 153.6 MOPS |
| Internal Transaction Throughput | 128 MOPS |
| Measured End-to-End Matrix Throughput | 8.01 KOPS |

Performance calculations count a multiplication and an
addition as two operations. Theoretical and internal
throughput exclude USB-UART communication overhead.

### Matrix Multiplication Benchmark

| Parameter | Value |
|---|---:|
| Randomized Matrix Tests | 100/100 passed |
| Verified INT32 Outputs | 1600/1600 |
| CPU Mean Latency | 0.006601 ms |
| FPGA Mean Transaction Latency | 15.985 ms |
| FPGA Median Transaction Latency | 15.984 ms |
| FPGA 95th Percentile Latency | 16.285 ms |
| FPGA Internal Transaction Latency | 1 us |

### Detector Classification Benchmark

| Parameter | Float CPU | INT8 CPU | INT8 FPGA |
|---|---:|---:|---:|
| Accuracy | 97.67% | 97.83% | 97.83% |
| Test Events | 600 | 600 | 600 |
| Total Inference Time (s) | 0.000030 | 0.005480 | 4.799413 |
| Amortized Latency (ms/event) | 0.000050 | 0.009133 | 7.999021 |
| Throughput (events/s) | 20,033,373 | 109,488 | 125.02 |

The inference benchmark uses preprocessed features and a small
neural network. Floating-point CPU inference uses vectorized NumPy
operations, while INT8 inference processes four events per batch.

Benchmark measurements exclude model loading, initial feature
normalization, serial connection setup, weight preparation, and plotting.

### Communication Overhead

| Parameter | Value |
|---|---:|
| Mean FPGA Transaction Latency | 15.985 ms |
| Ideal UART Transmission Time | 8.854 ms |
| Internal Transaction Latency | 0.001 ms |
| Estimated Remaining Overhead | 7.130 ms |

The FPGA performs matrix multiplication in 1 us internally,
but USB-UART communication and host overhead limit overall
performance. The current implementation is slower than NumPy
for end-to-end inference.

### Performance Comparison

![Performance Comparison](results/benchmarks/performance_comparison.png)

### FPGA Latency Distribution

![FPGA Latency Distribution](results/benchmarks/fpga_latency_distribution.png)

### Benchmark Verification

[Benchmark Terminal Results](results/hardware_verification/benchmark_results.png)

[Matrix Latency Data](results/benchmarks/matrix_latency_samples.csv)

[Inference Benchmark Data](results/benchmarks/inference_trials.csv)

## Limitations and Future Improvements

- USB-UART communication limits end-to-end throughput.
- Feature extraction, activation functions, and requantization
  are performed on the host computer.
- The classifier was evaluated using synthetic detector signals,
  rather than measurements from a physical detector.
- Investigate higher clock frequencies, on-chip weight storage,
  larger systolic arrays, and faster communication interfaces.
- Move additional neural network operations into FPGA hardware.

## Running the Accelerator

### Building the FPGA Design

1. Create an RTL project in AMD Vivado 2025.2.
2. Select the Spartan-7 xc7s25csga324-1 FPGA.
3. Add the required VHDL source files from rtl/.
4. Add `hardware_test/arty_uart_echo.xdc` as the active constraint file.
5. Set fpga_matrix_accelerator as the top-level module.
6. Run synthesis, implementation, and bitstream generation.
7. Program the Arty S7-25 using Vivado Hardware Manager.

Install the required Python dependencies:

```bash
pip install -r requirements.txt
```

Program the Arty S7-25 with the `fpga_matrix_accelerator` bitstream and run:

```bash
python python/fpga_interface.py COM6
```

Replace `COM6` with the appropriate serial port.

The program transmits INT8 matrices to the FPGA, receives the INT32 results, verifies correctness against NumPy, and measures transaction latency.

### Training the Detector Classification Model

Generate the synthetic detector dataset and train the neural network:

```bash
python python/generate_signals.py
python python/train_detector.py
```
The training program evaluates classification accuracy, generates a
confusion matrix, and exports model parameters for quantized inference.

### Running INT8 Neural Network Inference

Run the software reference without connecting the FPGA:

```bash
python python/detector_inference.py
```

Program the FPGA with the accelerator bitstream and run:

```bash
python python/detector_inference.py COM6
```

Replace COM6 with the appropriate serial port.

The program runs inference on 600 synthetic detector signals,
verifies FPGA matrix outputs against NumPy, and measures
classification accuracy, latency, and throughput.

### Running Performance Benchmarks

Program the FPGA with the accelerator bitstream and run:

```bash
python python/benchmark_accelerator.py COM6
```

The program verifies randomized matrix multiplication tests,
compares CPU and FPGA-assisted inference performance, and
exports benchmark data and graphs.
