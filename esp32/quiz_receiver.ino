#include <WiFi.h>
#include <WiFiUdp.h>
#include <ArduinoJson.h>
#include <Wire.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>

// WiFi credentials
const char* ssid = "your_ssid";
const char* password = "your_password";

// UDP settings
WiFiUDP udp;
const int udpPort = 4210;

// Server IP (change to your server's IP)
IPAddress serverIP(192, 168, 1, 100); // Replace with actual server IP
const int serverPort = 4210;

// Display settings
#define SCREEN_WIDTH 128
#define SCREEN_HEIGHT 64
#define OLED_RESET -1
Adafruit_SSD1306 display(SCREEN_WIDTH, SCREEN_HEIGHT, &Wire, OLED_RESET);

// Button pins
const int buttonPins[4] = {12, 13, 14, 15};
bool lastButtonStates[4] = {HIGH, HIGH, HIGH, HIGH};

void setup() {
  Serial.begin(115200);

  // Initialize buttons
  for (int i = 0; i < 4; i++) {
    pinMode(buttonPins[i], INPUT_PULLUP);
  }

  // Initialize display
  if (!display.begin(SSD1306_SWITCHCAPVCC, 0x3C)) {
    Serial.println(F("SSD1306 allocation failed"));
    for (;;);
  }
  display.clearDisplay();
  display.setTextSize(1);
  display.setTextColor(SSD1306_WHITE);
  display.setCursor(0, 0);
  display.println("Connecting to WiFi...");
  display.display();

  // Connect to WiFi
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(1000);
    Serial.println("Connecting to WiFi...");
  }
  Serial.println("Connected to WiFi");
  Serial.println(WiFi.localIP());

  display.clearDisplay();
  display.setCursor(0, 0);
  display.println("WiFi connected");
  display.println(WiFi.localIP());
  display.display();
  delay(2000);

  // Start UDP
  udp.begin(udpPort);
  Serial.println("UDP started");

  display.clearDisplay();
  display.setCursor(0, 0);
  display.println("Waiting for quiz...");
  display.display();
}

void loop() {
  int packetSize = udp.parsePacket();
  if (packetSize) {
    char packetBuffer[1024];
    int len = udp.read(packetBuffer, 1024);
    if (len > 0) {
      packetBuffer[len] = 0;
    }

    Serial.println("Received packet:");
    Serial.println(packetBuffer);

    // Parse JSON
    DynamicJsonDocument doc(1024);
    DeserializationError error = deserializeJson(doc, packetBuffer);
    if (error) {
      Serial.println("Failed to parse JSON");
      return;
    }

    String question = doc["question"];
    JsonArray options = doc["options"];

    if (options.size() != 4) {
      Serial.println("Invalid options count");
      return;
    }

    // Display question and options
    display.clearDisplay();
    display.setCursor(0, 0);
    display.println(question);
    display.println();
    for (int i = 0; i < 4; i++) {
      display.print(i + 1);
      display.print(". ");
      display.println(options[i].as<String>());
    }
    display.display();

    // Wait for button press
    int selectedOption = -1;
    while (selectedOption == -1) {
      for (int i = 0; i < 4; i++) {
        bool currentState = digitalRead(buttonPins[i]);
        if (currentState == LOW && lastButtonStates[i] == HIGH) {
          selectedOption = i;
          break;
        }
        lastButtonStates[i] = currentState;
      }
      delay(50);
    }

    // Send answer back
    DynamicJsonDocument responseDoc(256);
    responseDoc["answer"] = selectedOption;
    String response;
    serializeJson(responseDoc, response);

    udp.beginPacket(serverIP, serverPort);
    udp.print(response);
    udp.endPacket();

    Serial.println("Sent answer: " + String(selectedOption));

    // Display confirmation
    display.clearDisplay();
    display.setCursor(0, 0);
    display.println("Answer sent:");
    display.println("Option " + String(selectedOption + 1));
    display.display();
    delay(2000);

    // Reset for next quiz
    display.clearDisplay();
    display.setCursor(0, 0);
    display.println("Waiting for quiz...");
    display.display();
  }
}