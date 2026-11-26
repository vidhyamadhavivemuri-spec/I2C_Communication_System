
import numpy as np
import matplotlib.pyplot as plt
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA_FILE = ROOT / "analog/results/i2c_protocol_bus_waveforms.txt"
OUTPUT_DIR = ROOT / "analog/results/plots"
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

data = np.loadtxt(DATA_FILE, skiprows=1)

time_us = data[:, 0] * 1e6
sda = data[:, 1]
scl = data[:, 2]
master_gate = data[:, 3]
slave_gate = data[:, 4]
scl_gate = data[:, 5]

# Protocol timing reconstructed from the digital simulation.
phases = [
    (0.23, 5.25, "START"),
    (5.25, 85.23, "ADDRESS\n0xA0"),
    (85.23, 95.25, "ADDRESS ACK"),
    (95.25, 175.23, "DATA\n0xA5"),
    (175.23, 185.23, "DATA ACK"),
    (185.23, 190.25, "STOP"),
]

# Plot 1: Annotated SDA and SCL bus voltages
fig, ax = plt.subplots(figsize=(16, 7))

for start, end, label in phases:
    ax.axvspan(start, end, alpha=0.10, color="grey")
    center = (start + end) / 2

    if "ACK" in label:
        ax.text(
            center, 3.48, label,
            ha="center", va="top",
            fontsize=8, rotation=90
        )
    else:
        ax.text(
            center, 3.48, label,
            ha="center", va="top",
            fontsize=9
        )

ax.plot(time_us, sda, label="SDA", linewidth=1.4)
ax.plot(time_us, scl, label="SCL", linewidth=1.1)

ax.set_title("Annotated I2C Protocol-Level Analog Bus Waveforms")
ax.set_xlabel("Time (µs)")
ax.set_ylabel("Bus Voltage (V)")
ax.set_xlim(0, 210)
ax.set_ylim(-0.2, 3.6)
ax.grid(True, alpha=0.3)
ax.legend(loc="lower right")

fig.tight_layout()
fig.savefig(
    OUTPUT_DIR / "i2c_annotated_protocol_waveforms.png",
    dpi=300
)
plt.close(fig)

# Plot 2: NMOS gate-control signals
fig, ax = plt.subplots(figsize=(14, 6))

ax.plot(time_us, master_gate, label="Master SDA gate")
ax.plot(time_us, slave_gate, label="Slave SDA gate")
ax.plot(time_us, scl_gate, label="SCL gate")

ax.set_title("I2C Open-Drain NMOS Gate Control")
ax.set_xlabel("Time (µs)")
ax.set_ylabel("Gate Voltage (V)")
ax.set_ylim(-0.5, 5.5)
ax.grid(True, alpha=0.3)
ax.legend()

fig.tight_layout()
fig.savefig(
    OUTPUT_DIR / "i2c_gate_control.png",
    dpi=300
)
plt.close(fig)

print("Annotated waveform plots generated successfully:")
print(OUTPUT_DIR / "i2c_annotated_protocol_waveforms.png")
print(OUTPUT_DIR / "i2c_gate_control.png")

# Plot 3: SDA and SCL 30%-70% rise-time analysis

fig, axes = plt.subplots(2, 1, figsize=(12, 8))

threshold_30 = 0.99
threshold_70 = 2.31

rise_data = [
    ("SDA", sda, 5.483906, 5.968550, 484.644),
    ("SCL", scl, 10.43256, 10.87399, 441.431),
]

for ax, (name, signal, t30, t70, rise_ns) in zip(axes, rise_data):
    mask = (time_us >= t30) & (time_us <= t70)

    ax.plot(time_us, signal, label=f"{name} voltage", linewidth=1.6)
    ax.axhline(threshold_30, linestyle="--", label="30% threshold (0.99 V)")
    ax.axhline(threshold_70, linestyle="--", label="70% threshold (2.31 V)")
    ax.axvline(t30, linestyle=":", label="30% crossing")
    ax.axvline(t70, linestyle=":", label="70% crossing")

    ax.set_title(f"{name} Rise Time: {rise_ns:.3f} ns")
    ax.set_xlabel("Time (µs)")
    ax.set_ylabel("Voltage (V)")
    ax.set_xlim(t30 - 0.5, t70 + 0.5)
    ax.set_ylim(-0.1, 3.5)
    ax.grid(True, alpha=0.3)
    ax.legend()

fig.suptitle("I2C Bus Rise-Time Analysis (30%-70%)")
fig.tight_layout()

fig.savefig(
    OUTPUT_DIR / "i2c_rise_time_analysis.png",
    dpi=300
)
plt.close(fig)

print("Rise-time analysis plot generated successfully:")
print(OUTPUT_DIR / "i2c_rise_time_analysis.png")
