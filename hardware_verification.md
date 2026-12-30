# Detailed Hardware Verification

This document records intermediate implementation results and early verification runs. The main README summarizes the final accelerator and final benchmark.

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

## Initial End-to-End Accelerator Verification

The following table is from the initial matrix verification run, not the final 100-matrix benchmark.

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

## Timing Reports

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

![FPGA Setup](../results/hardware_verification/fpga_setup.jpg)

Arty S7-25 running FPGA-accelerated INT8 inference on
600 synthetic detector signals with 97.83% classification accuracy.

### Full FPGA Accelerator Resource Utilization

![Full Accelerator Utilization](../results/synthesis/fpga_accelerator_utilization.webp)

### Full FPGA Accelerator Timing Closure

![Full Accelerator Timing](../results/timing/fpga_accelerator_timing.png)

### Matrix Controller Simulation

![Matrix Controller](../results/simulation/matrix_controller_waveform.png)

### Accelerator Self-Test Resource Utilization

![Resource Utilization](../results/synthesis/accelerator_selftest_utilization.webp)

### Accelerator Self-Test Timing Closure

![Timing Summary](../results/timing/accelerator_selftest_timing.png)

### Physical Hardware Verification

- [UART Echo Test Results](../results/hardware_verification/uart_echo_hardware_test.webp)
- [Full FPGA Matrix Verification Results](../results/hardware_verification/matrix_accelerator_hardware_test.webp)

## Detector Classification Verification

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

### Floating-Point Confusion Matrix

![Confusion Matrix](../results/detector_confusion.png)

### Initial FPGA-Assisted Inference Run

These measurements are from the initial inference verification run. The final benchmark is reported in the README.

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

### Additional Evidence

- [2x2 array simulation](../results/simulation/systolic_2x2_waveform.png)
- [Accelerator self-test waveform](../results/simulation/accelerator_selftest_waveform.png)
- [UART packet controller waveform](../results/simulation/matrix_packet_controller_waveform.png)
- [INT8 software verification](../results/software_verification/int8_software_results.png)

[Back to README](../README.md)
