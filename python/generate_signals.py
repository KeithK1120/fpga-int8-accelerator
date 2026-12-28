import numpy as np
import matplotlib.pyplot as plt
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

SAMPLES = 128
EVENTS_PER_CLASS = 1000

rng = np.random.default_rng(42)

t = np.arange(SAMPLES)

CLASS_NAMES = ["Noise", "Single Pulse", "Pile-up"]


def pulse(onset, amplitude, rise, decay):

    u = np.maximum(t - onset, 0)

    shape = np.exp(-u / decay) - np.exp(-u / rise)

    return amplitude * shape / max(np.max(shape), 1e-12)


def make_event(label):

    signal = rng.normal(
        0,
        rng.uniform(0.025, 0.085),
        SAMPLES
    )

    signal += rng.uniform(-0.1, 0.1)

    if label != 0:

        onset = rng.integers(18, 32)

        signal += pulse(
            onset,
            rng.uniform(0.55, 1.25),
            rng.uniform(2, 4),
            rng.uniform(12, 22)
        )

        if label == 2:

            signal += pulse(
                onset + rng.integers(8, 25),
                rng.uniform(0.4, 1.0),
                rng.uniform(2, 4),
                rng.uniform(12, 22)
            )

    return signal


def main():

    labels = np.repeat(
        np.arange(3),
        EVENTS_PER_CLASS
    )

    signals = np.array([
        make_event(label) for label in labels
    ])

    (ROOT / "data").mkdir(exist_ok=True)
    (ROOT / "results").mkdir(exist_ok=True)

    np.savez_compressed(
        ROOT / "data" / "detector_dataset.npz",
        signals=signals,
        labels=labels
    )

    fig, axes = plt.subplots(3, 1, figsize=(9, 7))

    for class_id in range(3):

        index = np.flatnonzero(labels == class_id)[0]

        axes[class_id].plot(signals[index])
        axes[class_id].set_title(CLASS_NAMES[class_id])
        axes[class_id].set_ylabel("Amplitude")
        axes[class_id].grid(alpha=0.3)

    axes[2].set_xlabel("Sample Index")

    plt.tight_layout()

    plt.savefig(
        ROOT / "results" / "detector_pulses.png",
        dpi=200
    )

    print("Dataset generated.")
    print("Signal shape:", signals.shape)
    print("Label shape:", labels.shape)

    plt.show()


if __name__ == "__main__":
    main()
