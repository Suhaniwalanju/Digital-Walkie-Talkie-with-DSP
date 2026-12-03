// ===== ESP32 WALKIE-TALKIE (push-to-talk, two-way) =====
// Upload THE SAME code to BOTH units.
// Board: "ESP32 Dev Module"   (Arduino-ESP32 core 3.x)
//
// HOLD button  -> your mic is sent, your speaker is silent
// RELEASE      -> you listen, incoming voice plays on the speaker
//
// Pins:
//   MAX9814 OUT -> GPIO34
//   Button      -> GPIO4 and GND
//   GPIO25 (DAC)-> PAM8403 input L
#include <WiFi.h>
#include <esp_now.h>

#define MIC_PIN      34
#define BUTTON_PIN   4
#define DAC_PIN      25

#define SAMPLE_RATE  8000
#define PACKET_SIZE  200
#define MIC_GAIN     1.5f     // software mic volume (raise if quiet, lower if distorted)
#define BUF_SIZE     4096     // receive buffer (power of 2)
#define START_LEVEL  800      // samples to collect before playing (smooths gaps)

const unsigned long SAMPLE_US = 1000000UL / SAMPLE_RATE;   // 125 microseconds

uint8_t broadcastAddress[] = {0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF};

// ---- sending ----
uint8_t packet[PACKET_SIZE];
float dcLevel = 2048;

// ---- receiving ----
volatile uint8_t  ring[BUF_SIZE];
volatile uint32_t head = 0;            // radio writes here
volatile uint32_t tail = 0;            // speaker reads here
volatile unsigned long lastPacketMs = 0;
volatile bool talking = false;         // true while the button is held

// Runs automatically whenever a radio packet arrives (core 3.x signature).
// For core 2.x change the first argument to:  const uint8_t *mac
void onReceive(const esp_now_recv_info_t *info, const uint8_t *data, int len) {
  if (talking) return;                 // I'm talking, ignore incoming audio
  lastPacketMs = millis();
  uint32_t used = head - tail;
  if (used + len >= BUF_SIZE) return;  // buffer full, drop packet
  for (int i = 0; i < len; i++) {
    ring[head & (BUF_SIZE - 1)] = data[i];
    head++;
  }
}

void setup() {
  Serial.begin(115200);
  pinMode(BUTTON_PIN, INPUT_PULLUP);   // not pressed = HIGH, pressed = LOW

  WiFi.mode(WIFI_STA);
  if (esp_now_init() != ESP_OK) {
    Serial.println("ESP-NOW init FAILED");
    while (true) delay(1000);
  }

  esp_now_peer_info_t peer = {};
  memcpy(peer.peer_addr, broadcastAddress, 6);
  peer.channel = 0;
  peer.encrypt = false;
  if (esp_now_add_peer(&peer) != ESP_OK) {
    Serial.println("Add peer FAILED");
    while (true) delay(1000);
  }
  esp_now_register_recv_cb(onReceive);

  analogReadResolution(12);
  analogSetPinAttenuation(MIC_PIN, ADC_11db);
  dacWrite(DAC_PIN, 128);              // 128 = silence
  Serial.println("Walkie-talkie ready. Hold the button to talk.");
}

void loop() {
  static unsigned long nextTime = micros();
  static bool wasTalking = false;
  static bool playing = false;

  bool pressed = (digitalRead(BUTTON_PIN) == LOW);

  // ================= TALK MODE =================
  if (pressed) {
    if (!wasTalking) {                 // just pressed: switch to talk mode
      talking = true;
      wasTalking = true;
      playing = false;
      tail = head;                     // throw away old received audio
      dacWrite(DAC_PIN, 128);          // speaker silent
      nextTime = micros();
    }

    for (int i = 0; i < PACKET_SIZE; i++) {
      while ((long)(micros() - nextTime) < 0) { }
      nextTime += SAMPLE_US;

      int raw = analogRead(MIC_PIN);
      dcLevel += (raw - dcLevel) / 256.0f;
      float s = (raw - dcLevel) / 16.0f * MIC_GAIN;
      int v = 128 + (int)s;
      if (v < 0) v = 0;
      if (v > 255) v = 255;
      packet[i] = (uint8_t)v;
    }
    esp_now_send(broadcastAddress, packet, PACKET_SIZE);
    return;
  }

  // ================= LISTEN MODE =================
  if (wasTalking) {                    // just released: switch to listen mode
    wasTalking = false;
    talking = false;
    nextTime = micros();
  }

  while ((long)(micros() - nextTime) < 0) { }
  nextTime += SAMPLE_US;

  uint32_t used = head - tail;
  if (!playing && used >= START_LEVEL) playing = true;
  // other side stopped talking: play out whatever is left
  if (!playing && used > 0 && millis() - lastPacketMs > 100) playing = true;
  if (playing && used == 0) playing = false;

  if (playing) {
    dacWrite(DAC_PIN, ring[tail & (BUF_SIZE - 1)]);
    tail++;
  } else {
    dacWrite(DAC_PIN, 128);
  }
}