# Digital Walkie-Talkie with DSP

A two-part academic and engineering project combining a **hardware wireless voice communication prototype (ESP32 + ESP-NOW)** with **MATLAB-based Digital Signal Processing (DSP)** for audio filtering, spectral visualization, and quantitative filter performance comparison.

---

## Project Overview

This repository houses two complementary implementations:

1. **Hardware Implementation (`01_Hardware_ESP32/`):** A two-way, half-duplex push-to-talk digital walkie-talkie built using two **ESP32 Dev Modules**, **MAX9814** microphone modules, **PAM8403** audio amplifiers, and **5 W, 8 Ω** speakers communicating over **ESP-NOW (`2.4 GHz`)** with no router or internet required.
2. **Software / DSP Implementation (`02_MATLAB_DSP/`):** A MATLAB GUI (`AudioFilteringGUI_2` in `Matlab_code.m`) that loads recorded transmitter and receiver audio, applies FIR and IIR digital filters to the receiver signal, aligns signals via cross-correlation, visualizes time waveforms and FFT spectra, and benchmarks eight filter configurations across five evaluation metrics.

---

## Objectives

- Build a functional two-way wireless digital voice transceiver demonstrating end-to-end audio sampling (`8 kHz`), packetization, ESP-NOW wireless transmission, ring-buffer playback, and DAC amplification.
- Evaluate digital filtering techniques in MATLAB—comparing FIR windowed filters (Hamming, Hann, Blackman, Rectangular) and IIR filters (Butterworth, Chebyshev Type I) in both low-pass and high-pass configurations.
- Quantify filter behavior on real recorded transmitter and receiver audio using **MSE**, **Correlation Coefficient**, **Comparison SNR**, **Output Error Power**, and **Execution Time**.

---

## Repository Directory Structure

```text
Digital-Walkie-Talkie-with-DSP/
│
├── README.md
├── .gitignore
│
├── 01_Hardware_ESP32/
│   ├── README.md
│   ├── ESP32_ESP_NOW_Walkie_Talkie.ino
│   ├── Circuit_Diagram.png
│   ├── Hardware_Final_Assembly.jpeg
│   └── Poster.pdf
│
└── 02_MATLAB_DSP/
    ├── README.md
    ├── Matlab_code.m
    ├── Transmitter.wav
    ├── Receiver .wav
    └── Results/
        ├── About_Project.png
        ├── Comparative_analysis.png
        ├── Filter1.png
        └── Filter2.png
```

---

## Key Features

| Domain | Highlights |
| :--- | :--- |
| **Hardware (ESP32 + ESP-NOW)** | Half-duplex push-to-talk (`GPIO4`), identical firmware on both units, `8 kHz` 12-bit ADC capture (`GPIO34`) scaled to 8-bit audio, `200`-byte ESP-NOW broadcast packets (`40 packets/s`, `64 kbps`), `4096`-byte receive ring buffer, 8-bit DAC playback (`GPIO25`) |
| **Software (MATLAB DSP)** | Interactive `uifigure` GUI, 10 selectable filters (Butterworth LP/HP, Chebyshev Type I LP, FIR with Hamming/Hann/Blackman/Rectangular windows, Moving Average), `filtfilt` zero-phase filtering, `xcorr` signal alignment, FFT spectrum comparison, audio playback & `.wav` export, 8-filter comparative benchmark with CSV export |

---

## Hardware & Software Requirements

### Hardware (Two Identical Transceiver Units)
- `2 ×` ESP32 Dev Module / DevKit
- `2 ×` MAX9814 Electret Microphone Amplifier Module
- `2 ×` PAM8403 Audio Amplifier Module (with onboard volume potentiometer)
- `2 ×` 5 W, 8 Ω Speaker
- `2 ×` Push Button
- Breadboards, jumper wires, and 5 V USB power supplies

### Software & Dependencies
- **Arduino IDE** with **ESP32 board package** (`esp32` by Espressif Systems, core 3.x; built-in `WiFi.h` and `esp_now.h`)
- **MATLAB** with **Signal Processing Toolbox**

---

## Setup & Execution Instructions

### A. ESP32 Hardware Setup
1. Wire both units according to [`01_Hardware_ESP32/Circuit_Diagram.png`](./01_Hardware_ESP32/Circuit_Diagram.png) (full pin mapping in [`01_Hardware_ESP32/README.md`](./01_Hardware_ESP32/README.md)).
2. Open [`01_Hardware_ESP32/ESP32_ESP_NOW_Walkie_Talkie.ino`](./01_Hardware_ESP32/ESP32_ESP_NOW_Walkie_Talkie.ino) in Arduino IDE and select **ESP32 Dev Module**.
3. Upload the **same sketch** to both ESP32 boards.
4. Hold the push button on one unit to transmit voice and release to listen.

### B. MATLAB DSP GUI
1. Open MATLAB and set the working directory to `02_MATLAB_DSP/`.
2. Run `Matlab_code` in the Command Window (see [`02_MATLAB_DSP/README.md`](./02_MATLAB_DSP/README.md) for full details).
3. Load [`Transmitter.wav`](./02_MATLAB_DSP/Transmitter.wav) and [`Receiver .wav`](./02_MATLAB_DSP/Receiver%20.wav), select a filter or click **Comparative Analysis**, and inspect the plots and metrics.

---

## Hardware Diagrams & Prototype Photos

| Circuit Diagram | Final Hardware Assembly |
| :---: | :---: |
| ![Circuit Diagram](./01_Hardware_ESP32/Circuit_Diagram.png) | ![Hardware Final Assembly](./01_Hardware_ESP32/Hardware_Final_Assembly.jpeg) |

For full pinout tables, signal flow, and firmware details, see [`01_Hardware_ESP32/README.md`](./01_Hardware_ESP32/README.md) and [`01_Hardware_ESP32/Poster.pdf`](./01_Hardware_ESP32/Poster.pdf).

---

## MATLAB DSP Results & Screenshots

| Main GUI — FIR Low-Pass Analysis | Comparative Filter Analysis (8 Filters) |
| :---: | :---: |
| ![MATLAB Main GUI](./02_MATLAB_DSP/Results/Filter1.png) | ![Comparative Analysis](./02_MATLAB_DSP/Results/Comparative_analysis.png) |

Additional screenshots (`Filter2.png`, `About_Project.png`) and metric definitions are documented in [`02_MATLAB_DSP/README.md`](./02_MATLAB_DSP/README.md).
