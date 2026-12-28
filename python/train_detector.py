import numpy as np
import matplotlib.pyplot as plt
from pathlib import Path

from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.neural_network import MLPClassifier
from sklearn.metrics import (
    accuracy_score,
    classification_report,
    ConfusionMatrixDisplay
)

ROOT = Path(__file__).resolve().parents[1]

CLASS_NAMES = ["Noise", "Single Pulse", "Pile-up"]


def extract_features(signal):

    baseline = np.mean(signal[:12])

    s = np.maximum(signal - baseline, 0)

    peak = np.max(s)

    area = np.sum(s)

    width = np.count_nonzero(s >= 0.5 * peak)

    peak_index = np.argmax(s)

    tail = np.sum(s[peak_index + 8:])

    tail_ratio = tail / (area + 1e-9)

    return [peak, area, width, tail_ratio]


def main():

    dataset = np.load(
        ROOT / "data" / "detector_dataset.npz"
    )

    signals = dataset["signals"]
    labels = dataset["labels"]

    X = np.array([
        extract_features(s) for s in signals
    ])

    X_train, X_test, y_train, y_test = train_test_split(
        X,
        labels,
        test_size=0.2,
        random_state=42,
        stratify=labels
    )

    scaler = StandardScaler()

    X_train_norm = scaler.fit_transform(X_train)
    X_test_norm = scaler.transform(X_test)

    model = MLPClassifier(
        hidden_layer_sizes=(4,),
        activation="relu",
        solver="adam",
        max_iter=1200,
        random_state=42
    )

    model.fit(X_train_norm, y_train)

    predictions = model.predict(X_test_norm)

    print("Training examples:", len(X_train))
    print("Testing examples:", len(X_test))
    print("Training iterations:", model.n_iter_)
    print("Accuracy:", accuracy_score(y_test, predictions))

    print(classification_report(
        y_test,
        predictions,
        target_names=CLASS_NAMES
    ))

    W1, W2 = model.coefs_
    b1, b2 = model.intercepts_

    print("W1 shape:", W1.shape)
    print("W2 shape:", W2.shape)

    # Independent forward-pass verification
    hidden = np.maximum(X_test_norm @ W1 + b1, 0)

    logits = hidden @ W2 + b2

    manual_predictions = np.argmax(logits, axis=1)

    assert np.array_equal(
        predictions,
        manual_predictions
    ), "Forward pass mismatch"

    print("Manual inference verification PASSED")

    # Calibration using training data only
    hidden_train = np.maximum(
        X_train_norm @ W1 + b1,
        0
    )

    input_scale = max(
        np.max(np.abs(X_train_norm)) / 127,
        1e-9
    )

    hidden_scale = max(
        np.max(np.abs(hidden_train)) / 127,
        1e-9
    )

    (ROOT / "model").mkdir(exist_ok=True)

    np.savez_compressed(
        ROOT / "model" / "detector_model.npz",
        W1=W1,
        W2=W2,
        b1=b1,
        b2=b2,
        mean=scaler.mean_,
        scale=scaler.scale_,
        input_scale=input_scale,
        hidden_scale=hidden_scale
    )

    np.savez_compressed(
        ROOT / "data" / "detector_test.npz",
        features=X_test,
        labels=y_test
    )

    ConfusionMatrixDisplay.from_predictions(
        y_test,
        predictions,
        display_labels=CLASS_NAMES,
        cmap="Blues"
    )

    plt.tight_layout()

    plt.savefig(
        ROOT / "results" / "detector_confusion.png",
        dpi=200
    )

    print("Model parameters exported.")

    plt.show()


if __name__ == "__main__":
    main()
