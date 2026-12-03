# Software Implementation — MATLAB Digital Signal Processing & GUI

A MATLAB graphical user interface ([`Matlab_code.m`](./Matlab_code.m), defining `AudioFilteringGUI_2`) for digital filtering, time/frequency-domain visualization, and quantitative comparative analysis of walkie-talkie receiver audio against the original transmitter reference audio.

---

## Contents

| File / Folder | Description |
| :--- | :--- |
| [`Matlab_code.m`](./Matlab_code.m) | Main MATLAB GUI script (`AudioFilteringGUI_2`) with single-filter analysis, playback, export, and 8-filter comparative analysis |
| [`Transmitter.wav`](./Transmitter.wav) | Sample reference transmitter audio recording |
| [`Receiver .wav`](./Receiver%20.wav) | Sample received walkie-talkie audio recording |
| [`Results/`](./Results) | Screenshots of the GUI, frequency spectra, comparative analysis charts, and project info dialog |

---

## Features & Filtering Techniques

### 1. Single-Filter Audio Processing & Visualization
The main GUI allows loading transmitter and receiver recordings (`.wav`, `.mp3`, `.flac`, `.m4a`), configuring the **Cutoff Frequency (Hz)** (default: `3500 Hz`) and **Filter Order** (`1–20`, default: `4`), and applying a selected filter to the **receiver audio only**:

- **IIR Filters:**
  - Butterworth Low-Pass Filter
  - Butterworth High-Pass Filter
  - IIR Butterworth Low-Pass Filter
  - Chebyshev Type I Low-Pass Filter (`0.5 dB` passband ripple)
- **FIR Windowed Filters:**
  - FIR Low-Pass Filter (default `fir1` Hamming window)
  - Hamming Window (`hamming`)
  - Hanning Window (`hann`)
  - Blackman Window (`blackman`)
  - Rectangular Window (`rectwin`)
- **Time-Domain Smoothing:**
  - Moving Average Filter

### 2. Signal Alignment & Filtering Pipeline
- Resamples the transmitter reference if `FsTx ~= FsRx`.
- Uses zero-phase digital filtering (`filtfilt`) on the receiver signal (falling back to causal `filter` for short recordings).
- Aligns transmitter and receiver signals via cross-correlation (`xcorr` on decimated signals) before plotting and computing metrics.
- Plots four synchronized graphs:
  1. **Transmitter Audio** (time domain)
  2. **Original Receiver Audio** (time domain)
  3. **Filtered Receiver Audio** (time domain)
  4. **Frequency Spectrum Comparison** (FFT magnitude in dB for Transmitter, Receiver Before Filtering, and Receiver After Filtering)
- Supports audio playback (**Play Original Receiver**, **Play Filtered Audio**, **Stop Audio**) and saving the filtered output via **Save Filtered Audio** (`.wav`).

### 3. Evaluation Parameters
All metrics are computed on the aligned overlapping segment (`txAligned` vs. filtered `yAligned`):

| Metric | Definition in Code |
| :--- | :--- |
| **Mean Square Error (MSE)** | `mean((txAligned - yAligned).^2)` |
| **Correlation Coefficient** | Pearson correlation coefficient via `corrcoef(txAligned, yAligned)` |
| **Comparison SNR (dB)** | `10 * log10(mean(txAligned.^2) / mean((txAligned - yAligned).^2))` |
| **Output Error Power (Noise Power)** | `mean((txAligned - yAligned).^2)` |
| **Execution Time (s)** | Elapsed filtering time measured with `tic` / `toc` |

### 4. Comparative Analysis (8 Configurations)
Clicking **Comparative Analysis** evaluates eight filter configurations under the same cutoff frequency and filter order, renders bar charts for all five metrics plus a summary table, and supports **Export Comparison Results as CSV**:
1. `Butterworth High-Pass`
2. `Butterworth Low-Pass`
3. `FIR Hamming`
4. `FIR Hann`
5. `FIR Blackman`
6. `FIR Rectangular`
7. `IIR Butterworth Low-Pass`
8. `IIR Chebyshev Type I Low-Pass`

---

## Requirements

- **MATLAB** (supporting App Designer / `uifigure`, `uigridlayout`, `uiaxes`, `uitable`)
- **Signal Processing Toolbox** (`butter`, `cheby1`, `fir1`, `hamming`, `hann`, `blackman`, `rectwin`, `filtfilt`, `resample`, `xcorr`)

---

## How to Run

1. Open **MATLAB** and change the current folder to `02_MATLAB_DSP/`.
2. In the MATLAB Command Window, run:
   ```matlab
   Matlab_code
   ```
   *(Or open `Matlab_code.m` in the MATLAB Editor and click **Run**.)*
3. Click **Load Transmitter Audio** and select [`Transmitter.wav`](./Transmitter.wav).
4. Click **Load Receiver Audio** and select [`Receiver .wav`](./Receiver%20.wav).
5. Choose a filter from **Select Filter**, adjust **Cutoff Frequency (Hz)** and **Filter Order**, and click **Apply Filter and Analyze**.
6. Click **Comparative Analysis** to run all 8 filter configurations side by side and optionally export the table to CSV.

---

## Results & Screenshots

### Main GUI — Single Filter Analysis
![Main GUI FIR Low-Pass Analysis](./Results/Filter1.png)

### Main GUI — Filter Selection View
![Main GUI Filter Selection](./Results/Filter2.png)

### Comparative Filter Analysis (Cutoff: 3500 Hz, Order: 4)
![Comparative Filter Analysis](./Results/Comparative_analysis.png)

### About / Project Information Dialog
![About Project Window](./Results/About_Project.png)
