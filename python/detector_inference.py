import argparse
import time
from pathlib import Path

import numpy as np
import matplotlib.pyplot as plt
import serial

from sklearn.metrics import (
    accuracy_score,
    ConfusionMatrixDisplay
)

from fpga_interface import fpga_multiply


ROOT = Path(__file__).resolve().parents[1]

CLASS_NAMES = ["Noise", "Single Pulse", "Pile-up"]

BATCH_SIZE = 4


def quantize(x, scale):

    q = np.rint(x / scale)

    q = np.clip(q, -127, 127)

    return q.astype(np.int8)


def weight_scale(w):

    return max(np.max(np.abs(w)) / 127, 1e-9)


def matmul_int32(A, B, ser, stats):

    expected = A.astype(np.int32) @ B.astype(np.int32)

    if ser is None:
        return expected

    start = time.perf_counter()

    actual = fpga_multiply(ser, A, B)

    elapsed = time.perf_counter() - start

    np.testing.assert_array_equal(
        actual,
        expected,
        err_msg="FPGA matrix multiplication mismatch"
    )

    stats["latencies"].append(elapsed)
    stats["transactions"] += 1
    stats["verified_values"] += actual.size

    return actual


def float_inference(X, model):

    hidden = np.maximum(
        X @ model["W1"] + model["b1"],
        0
    )

    logits = hidden @ model["W2"] + model["b2"]

    return np.argmax(logits, axis=1)


def quantized_inference(X, model, ser=None):

    input_scale = float(model["input_scale"])
    hidden_scale = float(model["hidden_scale"])

    W1 = model["W1"]
    W2 = model["W2"]

    b1 = model["b1"]
    b2 = model["b2"]

    W1_scale = weight_scale(W1)
    W2_scale = weight_scale(W2)

    W1_q = quantize(W1, W1_scale)
    W2_q = quantize(W2, W2_scale)

    # Pad second-layer weights to 4x4.
    W2_padded = np.zeros((4, 4), dtype=np.int8)
    W2_padded[:, :3] = W2_q

    X_q = quantize(X, input_scale)

    predictions = []

    stats = {
        "transactions": 0,
        "verified_values": 0,
        "latencies": []
    }

    for i in range(0, len(X_q), BATCH_SIZE):

        events = X_q[i:i + BATCH_SIZE]

        batch = np.zeros((4, 4), dtype=np.int8)
        batch[:len(events)] = events

        # Layer 1
        acc1 = matmul_int32(
            batch, W1_q, ser, stats
        )

        hidden = (
            acc1.astype(np.float64)
            * input_scale
            * W1_scale
        ) + b1

        hidden = np.maximum(hidden, 0)

        hidden_q = quantize(hidden, hidden_scale)

        # Layer 2
        acc2 = matmul_int32(
            hidden_q, W2_padded, ser, stats
        )

        # Ignore the padded fourth output column.
        logits = (
            acc2[:, :3].astype(np.float64)
            * hidden_scale
            * W2_scale
        ) + b2

        batch_predictions = np.argmax(
            logits, axis=1
        )

        predictions.extend(
            batch_predictions[:len(events)]
        )

        if ser is not None and (i + 4) % 100 == 0:

            print(
                f"Processed {min(i + 4, len(X_q))}"
                f"/{len(X_q)} events"
            )

    return np.array(predictions), stats


def main():

    parser = argparse.ArgumentParser()

    parser.add_argument(
        "port",
        nargs="?",
        default=None,
        help="FPGA serial port, e.g. COM6"
    )

    args = parser.parse_args()

    model = np.load(
        ROOT / "model" / "detector_model.npz"
    )

    dataset = np.load(
        ROOT / "data" / "detector_test.npz"
    )

    X = dataset["features"]
    labels = dataset["labels"]

    # Apply training-set normalization.
    X = (X - model["mean"]) / model["scale"]

    # Floating-point baseline
    float_predictions = float_inference(X, model)

    float_accuracy = accuracy_score(
        labels, float_predictions
    )

    # INT8 software reference
    int8_predictions, _ = quantized_inference(
        X, model
    )

    int8_accuracy = accuracy_score(
        labels, int8_predictions
    )

    print("\nFLOATING-POINT VS INT8")
    print(f"Floating-point: {float_accuracy:.2%}")
    print(f"INT8 software:  {int8_accuracy:.2%}")

    accuracy_loss = (
        float_accuracy - int8_accuracy
    ) * 100

    print(
        f"Accuracy loss: {accuracy_loss:.2f}"
        " percentage points"
    )

    final_predictions = int8_predictions

    filename = "detector_int8_confusion.png"
    title = "INT8 Software Inference"

    # FPGA inference
    if args.port is not None:

        print("\nFPGA INFERENCE")

        with serial.Serial(
            args.port,
            115200,
            timeout=0.1
        ) as ser:

            time.sleep(1)
            ser.reset_input_buffer()

            start = time.perf_counter()

            fpga_predictions, stats = quantized_inference(
                X, model, ser
            )

            total_time = time.perf_counter() - start

        np.testing.assert_array_equal(
            fpga_predictions,
            int8_predictions,
            err_msg="FPGA classification mismatch"
        )

        fpga_accuracy = accuracy_score(
            labels, fpga_predictions
        )

        latencies = np.array(stats["latencies"])

        print("\nFPGA INFERENCE RESULTS")

        print(f"Test events: {len(labels)}")
        print(f"FPGA accuracy: {fpga_accuracy:.2%}")

        print(
            "Verified matrix transactions:",
            stats["transactions"]
        )

        print(
            "Verified INT32 values:",
            stats["verified_values"]
        )

        print(
            f"Mean matrix latency: "
            f"{np.mean(latencies) * 1000:.3f} ms"
        )

        print(f"Total inference time: {total_time:.3f} s")

        print(
            f"Amortized latency: "
            f"{total_time / len(labels) * 1000:.3f} ms/event"
        )

        print(
            f"Throughput: "
            f"{len(labels) / total_time:.2f} events/s"
        )

        print("ALL FPGA INFERENCE TESTS PASSED")

        final_predictions = fpga_predictions
        filename = "detector_fpga_confusion.png"
        title = "FPGA-Accelerated INT8 Inference"

    ConfusionMatrixDisplay.from_predictions(
        labels,
        final_predictions,
        display_labels=CLASS_NAMES,
        cmap="Blues"
    )

    plt.title(title)
    plt.tight_layout()

    plt.savefig(
        ROOT / "results" / filename,
        dpi=200
    )

    plt.show()


if __name__ == "__main__":
    main()
