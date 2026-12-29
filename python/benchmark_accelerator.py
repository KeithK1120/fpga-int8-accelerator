import argparse
import csv
import platform
import time

import numpy as np
import matplotlib.pyplot as plt
import serial

from pathlib import Path

from fpga_interface import fpga_multiply

from detector_inference import (
    quantize,
    weight_scale,
    float_inference
)

ROOT = Path(__file__).resolve().parents[1]

RESULTS = ROOT / "results" / "benchmarks"

MATRIX_TESTS = 100


def cpu_multiply(A, B):

    return A.astype(np.int32) @ B.astype(np.int32)


def prepare_weights(model):

    W1_scale = weight_scale(model["W1"])
    W2_scale = weight_scale(model["W2"])

    W1_q = quantize(model["W1"], W1_scale)

    W2_q = np.zeros((4, 4), dtype=np.int8)

    W2_q[:, :3] = quantize(
        model["W2"], W2_scale
    )

    return W1_q, W2_q, W1_scale, W2_scale


def run_int8(X, model, weights, multiply):

    W1_q, W2_q, W1_scale, W2_scale = weights

    input_scale = float(model["input_scale"])
    hidden_scale = float(model["hidden_scale"])

    X_q = quantize(X, input_scale)

    predictions = []

    for i in range(0, len(X_q), 4):

        events = X_q[i:i + 4]

        batch = np.zeros((4, 4), dtype=np.int8)

        batch[:len(events)] = events

        acc1 = multiply(batch, W1_q)

        hidden = (
            acc1.astype(np.float64)
            * input_scale
            * W1_scale
        ) + model["b1"]

        hidden = np.maximum(hidden, 0)

        hidden_q = quantize(hidden, hidden_scale)

        acc2 = multiply(hidden_q, W2_q)

        logits = (
            acc2[:, :3].astype(np.float64)
            * hidden_scale
            * W2_scale
        ) + model["b2"]

        predictions.extend(
            np.argmax(logits, axis=1)[:len(events)]
        )

    return np.array(predictions)


def benchmark_matrices(A, B, multiply):

    outputs = []
    latencies = []

    for a, b in zip(A, B):

        start = time.perf_counter()

        result = multiply(a, b)

        elapsed = time.perf_counter() - start

        outputs.append(result)
        latencies.append(elapsed)

    return np.array(outputs), np.array(latencies)


def benchmark_inference(function, expected, trials):

    times = []

    for i in range(trials):

        start = time.perf_counter()

        predictions = function()

        elapsed = time.perf_counter() - start

        # Verify outside timed section.
        np.testing.assert_array_equal(
            predictions, expected
        )

        times.append(elapsed)

    return np.array(times)


def main():

    parser = argparse.ArgumentParser()

    parser.add_argument("port")

    args = parser.parse_args()

    RESULTS.mkdir(parents=True, exist_ok=True)

    rng = np.random.default_rng(42)

    A = rng.integers(
        -128, 128,
        size=(MATRIX_TESTS, 4, 4)
    ).astype(np.int8)

    B = rng.integers(
        -128, 128,
        size=(MATRIX_TESTS, 4, 4)
    ).astype(np.int8)

    with np.load(
        ROOT / "model" / "detector_model.npz"
    ) as file:

        model = {
            key: file[key] for key in file.files
        }

    with np.load(
        ROOT / "data" / "detector_test.npz"
    ) as dataset:

        X = dataset["features"]
        labels = dataset["labels"]

    X = (X - model["mean"]) / model["scale"]

    weights = prepare_weights(model)

    float_reference = float_inference(X, model)

    int8_reference = run_int8(
        X, model, weights, cpu_multiply
    )

    print("CPU:", platform.processor())
    print("NumPy version:", np.__version__)

    print("\nBENCHMARKING CPU")

    cpu_outputs, cpu_times = benchmark_matrices(
        A, B, cpu_multiply
    )

    float_times = benchmark_inference(
        lambda: float_inference(X, model),
        float_reference,
        trials=10
    )

    int8_times = benchmark_inference(
        lambda: run_int8(
            X, model, weights, cpu_multiply
        ),
        int8_reference,
        trials=10
    )

    print("\nBENCHMARKING FPGA")

    with serial.Serial(
        args.port,
        115200,
        timeout=0.1
    ) as ser:

        time.sleep(1)

        ser.reset_input_buffer()

        def hardware_multiply(a, b):

            return fpga_multiply(ser, a, b)

        # Warm-up transaction and verification.
        np.testing.assert_array_equal(
            hardware_multiply(A[0], B[0]),
            cpu_outputs[0]
        )

        fpga_outputs, fpga_times = benchmark_matrices(
            A, B, hardware_multiply
        )

        np.testing.assert_array_equal(
            fpga_outputs, cpu_outputs
        )

        print("100 randomized matrix tests PASSED")

        fpga_inference_times = benchmark_inference(
            lambda: run_int8(
                X, model, weights, hardware_multiply
            ),
            int8_reference,
            trials=3
        )

    cpu_matrix_ms = np.mean(cpu_times) * 1000

    fpga_matrix_ms = np.mean(fpga_times) * 1000

    fpga_median_ms = np.median(fpga_times) * 1000

    fpga_p95_ms = np.percentile(fpga_times, 95) * 1000

    total_float = np.median(float_times)

    total_int8 = np.median(int8_times)

    total_fpga = np.median(fpga_inference_times)

    n = len(labels)

    print("\nMATRIX BENCHMARK")

    print(f"CPU average: {cpu_matrix_ms:.6f} ms")
    print(f"FPGA average: {fpga_matrix_ms:.3f} ms")
    print(f"FPGA median: {fpga_median_ms:.3f} ms")
    print(f"FPGA p95: {fpga_p95_ms:.3f} ms")
    print("Verified matrix values:", fpga_outputs.size)

    print("\nINFERENCE BENCHMARK")

    names = ["Float CPU", "INT8 CPU", "INT8 FPGA"]

    totals = [total_float, total_int8, total_fpga]

    for name, duration in zip(names, totals):

        print(f"\n{name}")
        print(f"Total: {duration:.6f} s")
        print(f"Amortized: {duration/n*1000:.6f} ms/event")
        print(f"Throughput: {n/duration:.2f} events/s")

    print("\nFLOAT ACCURACY:",
          np.mean(float_reference == labels))

    print("INT8 ACCURACY:",
          np.mean(int8_reference == labels))

    print("ALL BENCHMARK VERIFICATION TESTS PASSED")

    # Save raw matrix latency measurements.
    with open(
        RESULTS / "matrix_latency_samples.csv",
        "w",
        newline=""
    ) as file:

        writer = csv.writer(file)

        writer.writerow(
            ["test", "cpu_ms", "fpga_ms"]
        )

        for i, (cpu_t, fpga_t) in enumerate(
            zip(cpu_times, fpga_times), start=1
        ):

            writer.writerow(
                [i, cpu_t * 1000, fpga_t * 1000]
            )

    # Save inference trial measurements.
    with open(
        RESULTS / "inference_trials.csv",
        "w",
        newline=""
    ) as file:

        writer = csv.writer(file)

        writer.writerow(["method", "trial", "seconds"])

        for name, samples in zip(
            names,
            [float_times, int8_times, fpga_inference_times]
        ):

            for i, duration in enumerate(samples, start=1):

                writer.writerow([name, i, duration])

    # Latency comparison plot.
    fig, axes = plt.subplots(1, 2, figsize=(12, 5))

    axes[0].bar(
        ["CPU", "FPGA"],
        [cpu_matrix_ms, fpga_matrix_ms],
        color=["steelblue", "darkorange"]
    )

    axes[0].set_yscale("log")
    axes[0].set_ylabel("Mean latency (ms)")
    axes[0].set_title("4x4 INT8 Matrix Multiplication")
    axes[0].grid(axis="y", alpha=0.3)

    axes[1].bar(
        names,
        [t / n * 1000 for t in totals],
        color=["steelblue", "seagreen", "darkorange"]
    )

    axes[1].set_yscale("log")
    axes[1].set_ylabel("Amortized latency (ms/event)")
    axes[1].set_title("Detector Classification")
    axes[1].grid(axis="y", alpha=0.3)

    plt.tight_layout()

    plt.savefig(
        RESULTS / "performance_comparison.png",
        dpi=200
    )

    # FPGA latency distribution.
    plt.figure(figsize=(8, 4))

    plt.hist(
        fpga_times * 1000,
        bins=15,
        color="steelblue",
        edgecolor="black"
    )

    plt.axvline(
        fpga_median_ms,
        color="darkorange",
        linestyle="--",
        label="Median"
    )

    plt.xlabel("Transaction latency (ms)")
    plt.ylabel("Number of transactions")
    plt.title("FPGA Matrix Transaction Latency")
    plt.legend()
    plt.tight_layout()

    plt.savefig(
        RESULTS / "fpga_latency_distribution.png",
        dpi=200
    )

    plt.show()


if __name__ == "__main__":
    main()
