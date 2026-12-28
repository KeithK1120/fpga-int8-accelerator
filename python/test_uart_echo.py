import serial
import time

PORT = "COM6"
BAUD = 115200

test_bytes = [
    0x00,
    0x53,
    0x7F,
    0x80,
    0xA6,
    0xFF
]

with serial.Serial(PORT, BAUD, timeout=1) as ser:
    time.sleep(1)
    ser.reset_input_buffer()

    for value in test_bytes:
        sent = bytes([value])

        ser.write(sent)

        received = ser.read(1)

        if received == sent:
            print(f"PASS: 0x{value:02X}")
        else:
            raise RuntimeError(
                f"Expected {sent.hex()}, "
                f"received {received.hex()}"
            )

    print("ALL HARDWARE UART ECHO TESTS PASSED")
