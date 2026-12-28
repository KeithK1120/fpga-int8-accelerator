import sys
import time
import serial
import numpy as np


def xor_checksum(data):
    checksum = 0

    for byte in data:
        checksum ^= byte

    return checksum


def validate_matrix(matrix):
    matrix = np.asarray(matrix)

    if matrix.shape != (4, 4):
        raise ValueError("Matrix must be 4x4")

    if not np.issubdtype(matrix.dtype, np.integer):
        raise ValueError("Matrix must contain integers")

    if np.any(matrix < -128) or np.any(matrix > 127):
        raise ValueError("Values must fit signed INT8")

    return matrix.astype(np.int8)


def fpga_multiply(ser, A, B):

    A = validate_matrix(A)
    B = validate_matrix(B)

    # Pack matrices into 32 payload bytes
    payload = A.tobytes(order="C") + B.tobytes(order="C")

    # Build request
    packet = (
        bytes([0xA5, 0x5A])
        + payload
        + bytes([xor_checksum(payload)])
    )

    ser.write(packet)

    # Receive complete response
    response = ser.read(67)

    if len(response) != 67:
        raise TimeoutError(
            f"Expected 67 bytes, received {len(response)}"
        )

    if response[:2] != bytes([0x5A, 0xA5]):
        raise RuntimeError("Invalid response header")

    result_payload = response[2:-1]
    received_checksum = response[-1]

    if xor_checksum(result_payload) != received_checksum:
        raise RuntimeError("Response checksum mismatch")

    # Decode little-endian signed INT32 values
    C = np.frombuffer(
        result_payload,
        dtype="<i4"
    ).reshape(4, 4).copy()

    return C


def run_test(ser, name, A, B):

    start_time = time.perf_counter()

    fpga_result = fpga_multiply(ser, A, B)

    elapsed_ms = (
        time.perf_counter() - start_time
    ) * 1000

    # Independent NumPy reference calculation
    reference = (
        A.astype(np.int32)
        @ B.astype(np.int32)
    )

    if not np.array_equal(fpga_result, reference):
        print("FPGA result:")
        print(fpga_result)

        print("Expected:")
        print(reference)

        raise RuntimeError(f"{name} FAILED")

    print(f"{name}: PASS | {elapsed_ms:.3f} ms")

    return elapsed_ms


def main():

    if len(sys.argv) != 2:
        print("Usage: py fpga_interface.py COM5")
        return

    port = sys.argv[1]

    A = np.array([
        [1, 2, 3, 4],
        [5, 6, 7, 8],
        [-1, 2, -3, 4],
        [0, 1, 0, -1]
    ], dtype=np.int8)

    B = np.array([
        [1, 0, 2, -1],
        [0, 1, -2, 3],
        [2, -1, 0, 4],
        [1, 2, 3, 0]
    ], dtype=np.int8)

    identity = np.eye(4, dtype=np.int8)

    boundary = np.full(
        (4, 4),
        -128,
        dtype=np.int8
    )

    rng = np.random.default_rng(42)

    timings = []

    with serial.Serial(
        port,
        115200,
        timeout=1,
        write_timeout=1
    ) as ser:

        time.sleep(1)

        ser.reset_input_buffer()

        print("FPGA INT8 MATRIX ACCELERATOR")
        print("---------------------------")

        print("\nMatrix A:")
        print(A)

        print("\nMatrix B:")
        print(B)

        print("\nFPGA result:")
        print(fpga_multiply(ser, A, B))

        print("\nVerification tests:")

        timings.append(
            run_test(ser, "Mixed signed matrix", A, B)
        )

        timings.append(
            run_test(ser, "Identity matrix", A, identity)
        )

        timings.append(
            run_test(ser, "Boundary values", boundary, boundary)
        )

        # Randomized hardware testing
        for i in range(20):

            random_A = rng.integers(
                -128, 128,
                size=(4, 4),
                dtype=np.int8
            )

            random_B = rng.integers(
                -128, 128,
                size=(4, 4),
                dtype=np.int8
            )

            timings.append(
                run_test(
                    ser,
                    f"Random test {i+1}",
                    random_A,
                    random_B
                )
            )

    print("\nALL FPGA MATRIX TESTS PASSED")

    print(f"Tests completed: {len(timings)}")

    print(
        f"Average transaction latency: "
        f"{np.mean(timings):.3f} ms"
    )

    print(
        f"Minimum transaction latency: "
        f"{np.min(timings):.3f} ms"
    )

    print(
        f"Maximum transaction latency: "
        f"{np.max(timings):.3f} ms"
    )


if __name__ == "__main__":
    main()
