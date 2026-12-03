# Hardware Implementation — ESP32 Push-to-Talk Walkie-Talkie

A two-way, half-duplex wireless digital walkie-talkie built with two **ESP32 Dev Modules** communicating directly over the **ESP-NOW** protocol (`2.4 GHz`) without requiring a Wi-Fi router or internet connection.

Both transceiver units run the **exact same firmware**: [`ESP32_ESP_NOW_Walkie_Talkie.ino`](./ESP32_ESP_NOW_Walkie_Talkie.ino).

---

## System Overview

- **Talk Mode (Push Button Held):** The ESP32 samples the **MAX9814** microphone on `GPIO34` (`ADC1`, 12-bit resolution) at `8 kHz` (`125 µs` sample period), removes the DC offset, scales the signal to 8-bit audio (`0–255`), packs `200` samples (`25 ms`) into a packet, and broadcasts it via `esp_now_send()`. While talking, the local speaker is held silent (`dacWrite(25, 128)`).
- **Listen Mode (Push Button Released):** Incoming ESP-NOW packets trigger `onReceive()`, storing 8-bit samples into a `4096`-byte ring buffer. Once `800` samples are buffered (or after a `100 ms` timeout when the sender stops), the ESP32 outputs audio at `8 kHz` through its internal 8-bit DAC on `GPIO25` to the **PAM8403** audio amplifier and speaker.

### Key Firmware Parameters

| Parameter | Value |
| :--- | :--- |
| Microcontroller Board | `ESP32 Dev Module` (Arduino-ESP32 core 3.x) |
| Wireless Protocol | ESP-NOW (`2.4 GHz`, Broadcast `FF:FF:FF:FF:FF:FF`, Unencrypted) |
| Sampling Rate | `8000 Hz` (`125 µs` interval) |
| ADC / Audio Resolution | 12-bit ADC (`ADC_11db`), scaled to 8-bit audio |
| Software Mic Gain (`MIC_GAIN`) | `1.5f` |
| Packet Payload | `200 bytes` (`25 ms` of audio, `40 packets/s`, `64 kbps`) |
| Receive Ring Buffer | `4096 bytes` (playback starts at `800` buffered samples) |

---

## Hardware Components (For Two Transceiver Units)

| Component | Quantity | Purpose |
| :--- | :---: | :--- |
| ESP32 DevKit / Dev Module | 2 | Microcontroller & 2.4 GHz ESP-NOW transceiver |
| MAX9814 Electret Microphone Amplifier | 2 | Audio capture and pre-amplification |
| PAM8403 Stereo Audio Amplifier Module (with volume pot) | 2 | Speaker amplification |
| 5 W, 8 Ω Speaker | 2 | Audio playback output |
| Tactile Push Button | 2 | Push-to-talk (PTT) transmit/receive switch |
| Breadboards, Jumper Wires, USB 5 V Power | 2 sets | Prototyping connections and power supply |

---

## Pin Connections (Per Unit)

| Module / Component | Pin | ESP32 / Connection | Notes |
| :--- | :--- | :--- | :--- |
| **MAX9814 Mic** | `VDD` | `3V3` | 3.3 V power from ESP32 |
| | `SHDN` | `3V3` | Tied to `3V3` to keep mic active |
| | `OUT` | `GPIO34` | Analog audio input (`ADC1`) |
| | `GAIN`, `A/R` | `NC` | Left unconnected |
| | `GND` | `Common GND` | Shared ground |
| **Push Button** | Leg 1 | `GPIO4` | Configured with `INPUT_PULLUP` |
| | Leg 2 | `Common GND` | Pressed = `LOW` (Talk), Released = `HIGH` (Listen) |
| **PAM8403 Amp** | `L in` | `GPIO25` | 8-bit DAC audio output from ESP32 |
| | `R in` | `NC` | Left unconnected (mono channel) |
| | `VCC (5V)` | `VIN (5V)` | 5 V power from ESP32 USB `VIN` |
| | `GND` | `Common GND` | Shared ground |
| | `L+`, `L-` | `Speaker` (`5 W, 8 Ω`) | Connect speaker across `L+` and `L-` only (not to `GND`) |
| | `R+`, `R-` | `NC` | Left unconnected |
| **Power** | USB Port | `USB 5V power in` | Powers ESP32 and PAM8403 via `VIN` |

---

## Circuit Diagram & Final Assembly

### Circuit Diagram
![Circuit Diagram](./Circuit_Diagram.png)

### Final Hardware Assembly (Two Units)
![Hardware Final Assembly](./Hardware_Final_Assembly.jpeg)

A summary poster of the hardware prototype is also available in [`Poster.pdf`](./Poster.pdf).

---

## Setup & Firmware Upload Instructions

1. Install **Arduino IDE** and add the **ESP32 board package** (`esp32` by Espressif Systems, **core 3.x**).
   > **Note:** `ESP32_ESP_NOW_Walkie_Talkie.ino` uses the Arduino-ESP32 **core 3.x** `esp_now_register_recv_cb` signature (`const esp_now_recv_info_t *info, const uint8_t *data, int len`). If using core 2.x, update line 42 as noted in the source comments (`const uint8_t *mac`).
2. Open [`ESP32_ESP_NOW_Walkie_Talkie.ino`](./ESP32_ESP_NOW_Walkie_Talkie.ino) in Arduino IDE.
3. Under **Tools → Board**, select **ESP32 Dev Module**.
4. Connect the **first ESP32** via USB, select its COM port under **Tools → Port**, and click **Upload**.
5. Connect the **second ESP32** via USB, select its COM port, and upload the **exact same sketch**.
6. Power both units via USB 5 V (with hardware wired as shown in `Circuit_Diagram.png`).
7. *(Optional)* Open the Serial Monitor at `115200` baud to verify the startup message: `Walkie-talkie ready. Hold the button to talk.`
8. **Operation:**
   - **Hold** the push button on Unit 1 to speak into its MAX9814 microphone; Unit 2 plays the transmitted audio on its speaker.
   - **Release** the button on Unit 1 and **hold** the button on Unit 2 to reply.
