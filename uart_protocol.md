# UART Protocol and Implementation

## UART Performance and Verification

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

## UART Packet Protocol

| Field | Request | Response |
|---|---|---|
| Header | 0xA5 0x5A | 0x5A 0xA5 |
| Payload | Two INT8 matrices | One INT32 matrix |
| Payload Size | 32 bytes | 64 bytes |
| Checksum | 1 byte XOR | 1 byte XOR |
| Total Packet Size | 35 bytes | 67 bytes |

Additional interface specifications:

- Response byte order: little-endian
- Packet timeout: 100 ms

## Verification

- [UART transmitter waveform](../results/simulation/uart_tx_waveform.webp)
- [UART receiver waveform](../results/simulation/uart_rx_waveform.webp)
- [UART packet controller waveform](../results/simulation/matrix_packet_controller_waveform.png)
- [Hardware echo test](../results/hardware_verification/uart_echo_hardware_test.webp)

[Back to README](../README.md)
