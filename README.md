# FPGA-Based INT8 Systolic Array AI Accelerator

## Overview

A 4x4 INT8 matrix multiplication accelerator built from scratch in VHDL and implemented on a Digilent Arty S7-25 FPGA. The design uses an output stationary systolic array with 16 parallel multiply accumulate units, a matrix controller, and a custom UART interface to communicate with Python.

The accelerator was tested using randomized matrix multiplication and FPGA assisted neural network inference for synthetic detector signal classification.

## Key Results

- 16 parallel INT8 MAC units with INT32 accumulators
- 1 us internal matrix transaction latency at 12 MHz
- 97.83% classification accuracy on 600 synthetic detector test events
- 4,800/4,800 FPGA inference matrix outputs matched NumPy
- 100/100 additional randomized matrix tests passed
- 16 DSPs used (20% utilization), with zero failing constrained timing endpoints at 12 MHz
- 125.02 events/s benchmarked FPGA-assisted inference throughput

![Arty S7-25 FPGA setup](results/hardware_verification/fpga_setup.jpg)

## Hardware and Tools

- Digilent Arty S7-25 (AMD/Xilinx Spartan-7)
- AMD Vivado 2025.2 and VHDL
- Python, PySerial, NumPy, Scikit-learn, and Matplotlib
- Onboard USB-UART interface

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
    UART -->|35 byte request| RX
    TX -->|67 byte response| UART
```

### Systolic Array Dataflow

The accelerator uses an output stationary systolic array
with 16 processing elements. Matrix A operands propagate
horizontally, while matrix B operands propagate vertically.
Each processing element accumulates its partial sum in a
32 bit accumulator until the matrix multiplication is complete.

### Architecture Specifications

| Specification | Value |
|---|---|
| Array Architecture | 4x4 Output Stationary Systolic Array |
| Processing Elements | 16 |
| Input Precision | Signed INT8 |
| Accumulator Precision | Signed INT32 |
| FPGA Clock Frequency | 12 MHz |
| Compute Latency | 10 clock cycles |
| Start-to-Done Latency | 12 clock cycles |
| Internal Transaction Latency | 1 us |
| Theoretical Peak Performance | 384 MOPS at 12 MHz |
| Communication | USB-UART (115200 baud, 8N1) |
| Request / Response Size | 35 / 67 bytes |
| Error Detection | XOR Checksum |

The design currently operates at 12 MHz. A future target of 100 MHz would provide a theoretical peak of 3.2 GOPS, but operation at that frequency has not been verified.

### UART Packet Protocol

| Field | Request | Response |
|---|---|---|
| Header | 0xA5 0x5A | 0x5A 0xA5 |
| Payload | Two INT8 matrices | One INT32 matrix |
| Payload Size | 32 bytes | 64 bytes |
| Checksum | 1 byte XOR | 1 byte XOR |
| Total Packet Size | 35 bytes | 67 bytes |

See [UART protocol and implementation details](docs/uart_protocol.md) for additional specifications.

## RTL and Hardware Verification

The design was developed and tested in stages. First was with an INT8 MAC unit, followed by 2x2 and 4x4 systolic arrays, a matrix controller, and the complete UART connected accelerator.

- Self checking VHDL testbenches for the MAC, systolic arrays, matrix controller, UART modules, and packet controller
- Physical FPGA tests using mixed sign, identity, and INT8 boundary cases
- Bidirectional UART echo verification (6/6 tests passed)
- 23/23 matrix verification tests passed in the initial host-to-FPGA verification run
- 100/100 additional randomized matrix tests passed during final benchmarking (1,600/1,600 INT32 outputs matched NumPy)

### Matrix Controller Simulation

![Matrix Controller Simulation](results/simulation/matrix_controller_waveform.png)

Additional verification: [UART echo test](results/hardware_verification/uart_echo_hardware_test.webp) | [Matrix verification results](results/hardware_verification/matrix_accelerator_hardware_test.webp) | [Detailed hardware verification](docs/hardware_verification.md)

## Resource Utilization and Timing

### Full FPGA Accelerator

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| LUTs | 468 | 14,600 | 3.21% |
| Flip-Flops | 1,155 | 29,200 | 3.96% |
| DSP48E1 | 16 | 80 | 20.00% |
| I/O | 4 | 150 | 2.67% |

### Timing Summary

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

The complete accelerator met the applied 12 MHz timing constraints. These results do not establish timing closure at 100 MHz.

Vivado reports: [Utilization](results/synthesis/fpga_accelerator_utilization.rpt) | [Hierarchy](results/synthesis/fpga_accelerator_hierarchy.rpt) | [Timing](results/timing/fpga_accelerator_timing.rpt) | [Clocks](results/timing/fpga_accelerator_clocks.rpt)

## Detector Signal Classification

A compact neural network classifies synthetic detector signals into noise, single pulse, and pile up categories. The network was designed to fit the 4x4 matrix multiplication accelerator.

| Parameter | Value |
|---|---:|
| Dataset Size | 3,000 signals |
| Samples per Signal | 128 |
| Extracted Features | 4 |
| Training / Testing Examples | 2,400 / 600 |
| Network Architecture | 4-4-3 |
| Trainable Parameters | 35 |

### Example Detector Signals

![Synthetic Detector Signals](results/detector_pulses.png)

### FPGA-Assisted INT8 Inference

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

The trained network was quantized to INT8. Both matrix multiplications run on the FPGA, while Python handles feature processing, normalization, bias, activation, rescaling, requantization, and final classification. Four events are processed per batch.

| Metric | Result |
|---|---:|
| Floating-Point CPU Accuracy | 97.67% |
| INT8 CPU Accuracy | 97.83% |
| FPGA-Assisted INT8 Accuracy | 97.83% |
| Verified Matrix Transactions | 300/300 |
| Verified INT32 Outputs | 4,800/4,800 |
| Noise Recall | 100% |
| Single-Pulse Recall | 98.5% |
| Pile-up Recall | 95% |

The FPGA matrix results matched the INT8 NumPy reference exactly.

### FPGA Inference Confusion Matrix

![FPGA Inference Confusion Matrix](results/detector_fpga_confusion.png)

### Hardware Inference Results

![FPGA Inference Results](results/hardware_verification/fpga_inference_results.png)

Additional results: [Floating-point confusion matrix](results/detector_confusion.png) | [INT8 software confusion matrix](results/detector_int8_confusion.png) | [INT8 software verification](results/software_verification/int8_software_results.png)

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
neural network. Floating point CPU inference uses vectorized NumPy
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

Although the FPGA completes a matrix transaction internally in 1 us, USB-UART communication and host overhead dominate end-to-end latency. For this small neural network, the FPGA assisted implementation is slower than NumPy.

### Performance Comparison

![CPU vs FPGA Performance](results/benchmarks/performance_comparison.png)

### FPGA Latency Distribution

![FPGA Latency Distribution](results/benchmarks/fpga_latency_distribution.png)

Benchmark results: [Terminal output](results/hardware_verification/benchmark_results.png) | [Matrix latency data](results/benchmarks/matrix_latency_samples.csv) | [Inference benchmark data](results/benchmarks/inference_trials.csv)

## Limitations and Future Improvements

- USB-UART communication limits end-to-end throughput.
- Feature extraction, activation functions, and requantization
  are performed on the host computer.
- The classifier was evaluated using synthetic detector signals,
  rather than measurements from a physical detector.
- Investigate higher clock frequencies, on chip weight storage,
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
compares CPU and FPGA assisted inference performance, and
exports benchmark data and graphs.


## Repository Structure

```text
bringup/        # Initial FPGA bring up and LED test
hardware_test/  # FPGA self tests, UART demos, and constraints
rtl/            # VHDL accelerator and UART modules
testbench/      # Self checking simulation testbenches
python/         # FPGA interface, inference, training, and benchmarks
data/           # Synthetic detector datasets
model/          # Trained neural network parameters
results/        # Simulation, synthesis, timing, and benchmark results
docs/           # Development history and detailed documentation
```

## Additional Documentation

- [Development Log and Completed Roadmap](docs/development_log.md)
- [Detailed Hardware Verification](docs/hardware_verification.md)
- [UART Protocol and Implementation](docs/uart_protocol.md)
