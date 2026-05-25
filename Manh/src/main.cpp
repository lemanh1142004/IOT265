
#include <Arduino.h>
#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <DHT.h>
#include <WiFi.h>
#include <WiFiClientSecure.h>
#include <PubSubClient.h>
#include <ArduinoJson.h>

// ================= CẤU HÌNH CHÂN =================
#define MQ2_PIN       34
#define DHT_PIN       4
#define DHT_TYPE      DHT11

#define RELAY_FAN     25
#define RELAY_BUZZER  26
#define LED_GREEN     27
#define LED_RED       14

#define BTN_AUTO      32
#define BTN_FORCE_ON  33
#define BTN_FORCE_OFF 13

// ================= NGƯỠNG CẢM BIẾN & LOGIC =================
int gasThreshold = 1100;
float tempThreshold = 35.0;

#define RELAY_ON      HIGH
#define RELAY_OFF     LOW

// ================= CẤU HÌNH MẠNG & MQTT =================
const char* WIFI_SSID     = "Viet Linh";
const char* WIFI_PASSWORD = "apple1998";

const char* MQTT_HOST     = "5420b4b5ac634d40a88e755f61f76da2.s1.eu.hivemq.cloud";
const int   MQTT_PORT     = 8883;
const char* MQTT_USER     = "flutter_user";
const char* MQTT_PASSWORD = "Manh12345678";
const char* DEVICE_ID     = "esp32_01";

const char* topicTelemetry = "firealarm/esp32_01/telemetry";
const char* topicControl   = "firealarm/esp32_01/control";
const char* topicStatus    = "firealarm/esp32_01/status";

// ================= ĐỐI TƯỢNG PHẦN CỨNG =================
LiquidCrystal_I2C lcd(0x27, 16, 2);
DHT dht(DHT_PIN, DHT_TYPE);

WiFiClientSecure secureClient;
PubSubClient mqttClient(secureClient);

// ================= BẢO VỆ DỮ LIỆU (MUTEX) =================
SemaphoreHandle_t dataMutex;

struct SystemData {
  float temp = 0.0;
  float hum = 0.0;
  int gas = 0;
  bool isSafe = true;
  
  bool manualMode = false;
  bool fanState = false;
  bool buzzerState = false;
  bool ledRedState = false;
} sysData;

// ================= KHAI BÁO TASK =================
void TaskReadSensors(void *pvParameters);
void TaskAlarmLogic(void *pvParameters);
void TaskButtons(void *pvParameters);
void TaskDisplay(void *pvParameters);
void TaskNetwork(void *pvParameters);

// ================= MQTT CALLBACK =================
void mqttCallback(char* topic, byte* payload, unsigned int length) {

  Serial.printf("[MQTT] Nhan lenh tu topic: %s\n", topic);

  StaticJsonDocument<256> doc;
  DeserializationError error = deserializeJson(doc, payload, length);

  if (error) {
    Serial.println(error.f_str());
    return;
  }

  if (xSemaphoreTake(dataMutex, pdMS_TO_TICKS(100)) == pdTRUE) {

    // ===== thêm đoạn này =====
    if (doc.containsKey("tempThreshold")) {
      tempThreshold = doc["tempThreshold"];
      Serial.println(tempThreshold);
    }

    if (doc.containsKey("gasThreshold")) {
      gasThreshold = doc["gasThreshold"];
      Serial.println(gasThreshold);
    }
    // ========================

    if (doc.containsKey("manualMode")) sysData.manualMode = doc["manualMode"];
    if (doc.containsKey("fan")) sysData.fanState = doc["fan"];
    if (doc.containsKey("buzzer")) sysData.buzzerState = doc["buzzer"];
    if (doc.containsKey("ledRed")) sysData.ledRedState = doc["ledRed"];

    xSemaphoreGive(dataMutex);
  }
}

// ================= SETUP =================
void setup() {
  Serial.begin(115200);

  // Setup I/O
  pinMode(MQ2_PIN, INPUT);
  pinMode(RELAY_FAN, OUTPUT);
  pinMode(RELAY_BUZZER, OUTPUT);
  pinMode(LED_GREEN, OUTPUT);
  pinMode(LED_RED, OUTPUT);

  // Khởi tạo trạng thái tắt an toàn
  digitalWrite(RELAY_FAN, RELAY_OFF);
  digitalWrite(RELAY_BUZZER, RELAY_OFF);
  digitalWrite(LED_GREEN, LOW);
  digitalWrite(LED_RED, LOW);

  pinMode(BTN_AUTO, INPUT_PULLUP);
  pinMode(BTN_FORCE_ON, INPUT_PULLUP);
  pinMode(BTN_FORCE_OFF, INPUT_PULLUP);

  // Khởi tạo phần cứng
  dht.begin();
  lcd.init();
  lcd.backlight();
  lcd.setCursor(0, 0);
  lcd.print("He thong SS FIRE");
  lcd.setCursor(0, 1);
  lcd.print("Dang khoi dong..");
  vTaskDelay(pdMS_TO_TICKS(2000));

  // Tạo Mutex
  dataMutex = xSemaphoreCreateMutex();

  // Cấu hình MQTT
  secureClient.setInsecure();
  mqttClient.setServer(MQTT_HOST, MQTT_PORT);
  mqttClient.setCallback(mqttCallback);
  mqttClient.setBufferSize(512);

  // Tạo Tasks
  xTaskCreatePinnedToCore(TaskAlarmLogic, "AlarmLogic", 3072, NULL, 3, NULL, 1);
  xTaskCreatePinnedToCore(TaskReadSensors, "ReadSensors", 3072, NULL, 2, NULL, 1);
  xTaskCreatePinnedToCore(TaskButtons, "Buttons", 2048, NULL, 2, NULL, 1);
  xTaskCreatePinnedToCore(TaskDisplay, "Display", 3072, NULL, 1, NULL, 1);
  xTaskCreatePinnedToCore(TaskNetwork, "NetworkTask", 10240, NULL, 1, NULL, 0);
}

void loop() {
  vTaskDelete(NULL); // Xóa task loop() mặc định
}

// ================= CHI TIẾT CÁC TASK =================

void TaskAlarmLogic(void *pvParameters) {
  unsigned long safeStartTime = 0;
  bool greenLedState = false;
  SystemData localData;

  for (;;) {
    if (xSemaphoreTake(dataMutex, pdMS_TO_TICKS(50)) == pdTRUE) {
      localData = sysData;
      xSemaphoreGive(dataMutex);
    }

    bool gasAlarm = (localData.gas >= gasThreshold);
    bool tempAlarm = (localData.temp >= tempThreshold);
    bool autoFan = false, autoBuzzer = false, autoLed = false;

    if (!gasAlarm && !tempAlarm) {
      if (!localData.isSafe) {
        localData.isSafe = true;
        safeStartTime = millis();
        greenLedState = true;
      }
      if (greenLedState) {
        digitalWrite(LED_GREEN, HIGH);
        if (millis() - safeStartTime >= 5000) greenLedState = false;
      } else {
        digitalWrite(LED_GREEN, LOW);
      }
    } else {
      localData.isSafe = false;
      digitalWrite(LED_GREEN, LOW);
      
      if (gasAlarm) { autoFan = true; autoBuzzer = true; autoLed = true; }
      if (tempAlarm) { autoFan = true;autoBuzzer = true; autoLed = true; }
    }

    bool finalFan = localData.manualMode ? localData.fanState : autoFan;
    bool finalBuzzer = localData.manualMode ? localData.buzzerState : autoBuzzer;
    bool finalLed = localData.manualMode ? localData.ledRedState : autoLed;

    digitalWrite(RELAY_FAN, finalFan ? RELAY_ON : RELAY_OFF);
    digitalWrite(RELAY_BUZZER, finalBuzzer ? RELAY_ON : RELAY_OFF);
    digitalWrite(LED_RED, finalLed ? HIGH : LOW);

    if (xSemaphoreTake(dataMutex, pdMS_TO_TICKS(50)) == pdTRUE) {
      sysData.isSafe = localData.isSafe;
      sysData.fanState = finalFan;
      sysData.buzzerState = finalBuzzer;
      sysData.ledRedState = finalLed;
      xSemaphoreGive(dataMutex);
    }

    vTaskDelay(pdMS_TO_TICKS(100));
  }
}

void TaskReadSensors(void *pvParameters) {
  for (;;) {
    float t = dht.readTemperature();
    float h = dht.readHumidity();
    int g = analogRead(MQ2_PIN);

    if (xSemaphoreTake(dataMutex, pdMS_TO_TICKS(100)) == pdTRUE) {
      if (!isnan(t) && t > -10 && t < 100) sysData.temp = t;
      if (!isnan(h) && h > 0 && h <= 100) sysData.hum = h;
      sysData.gas = g;
      xSemaphoreGive(dataMutex);
    }
    vTaskDelay(pdMS_TO_TICKS(2000));
  }
}

void TaskButtons(void *pvParameters) {
  bool lastAuto = HIGH, lastOn = HIGH, lastOff = HIGH;

  for (;;) {
    bool currAuto = digitalRead(BTN_AUTO);
    bool currOn = digitalRead(BTN_FORCE_ON);
    bool currOff = digitalRead(BTN_FORCE_OFF);

    if (currAuto == LOW && lastAuto == HIGH) {
      if (xSemaphoreTake(dataMutex, portMAX_DELAY) == pdTRUE) {
        sysData.manualMode = false;
        xSemaphoreGive(dataMutex);
      }
    }
    if (currOn == LOW && lastOn == HIGH) {
      if (xSemaphoreTake(dataMutex, portMAX_DELAY) == pdTRUE) {
        sysData.manualMode = true;
        sysData.fanState = true; sysData.buzzerState = true; sysData.ledRedState = true;
        xSemaphoreGive(dataMutex);
      }
    }
    if (currOff == LOW && lastOff == HIGH) {
      if (xSemaphoreTake(dataMutex, portMAX_DELAY) == pdTRUE) {
        sysData.manualMode = true;
        sysData.fanState = false; sysData.buzzerState = false; sysData.ledRedState = false;
        xSemaphoreGive(dataMutex);
      }
    }

    lastAuto = currAuto;
    lastOn = currOn;
    lastOff = currOff;

    vTaskDelay(pdMS_TO_TICKS(50)); 
  }
}

void TaskDisplay(void *pvParameters) {
  SystemData localData;
  char line1[17], line2[17];

  for (;;) {
    if (xSemaphoreTake(dataMutex, pdMS_TO_TICKS(50)) == pdTRUE) {
      localData = sysData;
      xSemaphoreGive(dataMutex);
    }

    snprintf(line1, sizeof(line1), "T:%02dC H:%02d%% F:%-3s", 
            (int)localData.temp, (int)localData.hum, localData.fanState ? "ON " : "OFF");
            
    snprintf(line2, sizeof(line2), "G:%-4d B:%-3s %s", 
            localData.gas, localData.buzzerState ? "ON " : "OFF", 
            localData.manualMode ? "MAN " : (localData.isSafe ? "SAFE" : "ALRM"));

    lcd.setCursor(0, 0); lcd.print(line1);
    lcd.setCursor(0, 1); lcd.print(line2);

    vTaskDelay(pdMS_TO_TICKS(1000));
  }
}

void TaskNetwork(void *pvParameters) {
  unsigned long lastTelemetryTime = 0;
  const unsigned long telemetryInterval = 5000;
  SystemData localData;
  char clientId[32]; 

  WiFi.setSleep(false); 

  for (;;) {
    // 1. Quản lý WiFi
    if (WiFi.status() != WL_CONNECTED) {
      Serial.println("[NET] Dang ket noi WiFi...");
      mqttClient.disconnect();
      secureClient.stop(); 
      
      WiFi.disconnect(true);
      vTaskDelay(pdMS_TO_TICKS(100));
      WiFi.mode(WIFI_STA);
      WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
      
      int timeout = 20; 
      while (WiFi.status() != WL_CONNECTED && timeout > 0) {
        vTaskDelay(pdMS_TO_TICKS(500));
        timeout--;
      }
      if (WiFi.status() != WL_CONNECTED) continue; 
      Serial.println("[NET] WiFi OK!");
    }

    // 2. Quản lý MQTT
    if (!mqttClient.connected()) {
      Serial.println("[NET] Dang ket noi MQTT...");
      snprintf(clientId, sizeof(clientId), "ESP32-Fire-%04X", (uint16_t)random(0xffff));
      
      if (mqttClient.connect(clientId, MQTT_USER, MQTT_PASSWORD)) {
        Serial.println("[NET] MQTT OK!");
        mqttClient.subscribe(topicControl);
        mqttClient.publish(topicStatus, "{\"online\":true}", true);
      } else {
        Serial.printf("[NET] MQTT Fail, rc=%d. Thu lai sau...\n", mqttClient.state());
        vTaskDelay(pdMS_TO_TICKS(3000));
        continue; 
      }
      
    }
    

    // 3. Duy trì kết nối MQTT Loop
    mqttClient.loop();

    // 4. Publish Telemetry
    if (millis() - lastTelemetryTime >= telemetryInterval) {
      lastTelemetryTime = millis();
      
      if (xSemaphoreTake(dataMutex, pdMS_TO_TICKS(50)) == pdTRUE) {
        localData = sysData;
        xSemaphoreGive(dataMutex);
      }

      StaticJsonDocument<256> doc; 
      doc["deviceId"] = DEVICE_ID;
      
      //  Dùng kiểu float gốc và làm tròn 1 chữ số thập phân thay vì ép sang String
      doc["temp"] = round(localData.temp * 10.0) / 10.0;
      doc["hum"] = round(localData.hum * 10.0) / 10.0;
      
      doc["gas"] = localData.gas;
      doc["isSafe"] = localData.isSafe;
      doc["manualMode"] = localData.manualMode;
      doc["fan"] = localData.fanState;
      doc["buzzer"] = localData.buzzerState;
      doc["ledRed"] = localData.ledRedState;

      char payload[256]; 
      serializeJson(doc, payload);
      mqttClient.publish(topicTelemetry, payload);
      Serial.print("[NET] Da gui Telemetry: ");
      Serial.println(payload);
    }

    vTaskDelay(pdMS_TO_TICKS(50));
  }
}