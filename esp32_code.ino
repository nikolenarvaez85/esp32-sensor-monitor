
#include <WiFi.h>
#include <WebSocketsServer.h>
#include <ArduinoJson.h>

// =========================
// CONFIGURACIÓN WIFI
// =========================
const char* ssid = "TU_RED_WIFI";
const char* password = "TU_CONTRASENA";

// =========================
// WEBSOCKET
// =========================
WebSocketsServer webSocket = WebSocketsServer(81);

// =========================
// PINES
// =========================
const int sensorPin = 34;
const int potPin = 35;

// =========================
// PUNTOS DE CALIBRACIÓN (VOLTAGE → GRAMOS)
// =========================
const float V0 = 0.3045;   const float W0 = 0;
const float V1 = 1.0875;   const float W1 = 250;
const float V2 = 1.8750;   const float W2 = 500;
const float V3 = 2.6550;   const float W3 = 750;
const float V4 = 3.0750;   const float W4 = 1000;

// =========================
// POTENCIÓMETRO
// =========================
const float ANGULO_MAXIMO = 310.0;

// =========================
// FUNCIÓN DE INTERPOLACIÓN
// =========================
float interpolate(float v, float v1, float w1, float v2, float w2)
{
    return w1 + ( (v - v1) * (w2 - w1) / (v2 - v1) );
}

// =========================
// CALCULAR PESO REAL
// =========================
float getWeight(float v)
{
    if (v <= V0) return 0;
    if (v <= V1) return interpolate(v, V0, W0, V1, W1);
    if (v <= V2) return interpolate(v, V1, W1, V2, W2);
    if (v <= V3) return interpolate(v, V2, W2, V3, W3);
    if (v <= V4) return interpolate(v, V3, W3, V4, W4);
    return 1000;
}

// =========================
// EVENTOS WEBSOCKET
// =========================
void webSocketEvent(uint8_t num, WStype_t type, uint8_t * payload, size_t length) {
    switch(type) {
        case WStype_DISCONNECTED:
            Serial.printf("[%u] Desconectado!\n", num);
            break;
        case WStype_CONNECTED: {
            IPAddress ip = webSocket.remoteIP(num);
            Serial.printf("[%u] Conectado desde %d.%d.%d.%d url: %s\n", num, ip[0], ip[1], ip[2], ip[3], payload);
        }
            break;
        case WStype_TEXT:
            // No necesitamos recibir texto, solo enviar
            break;
    }
}


// =========================
// SETUP
// =========================
void setup()
{
    Serial.begin(115200);
    analogReadResolution(12);

    // Conectar a WiFi
    Serial.print("Conectando a ");
    Serial.println(ssid);
    WiFi.begin(ssid, password);
    while (WiFi.status() != WL_CONNECTED) {
        delay(500);
        Serial.print(".");
    }
    Serial.println("\nWiFi conectado!");
    Serial.print("IP: ");
    Serial.println(WiFi.localIP());

    // Iniciar WebSocket
    webSocket.begin();
    webSocket.onEvent(webSocketEvent);

    Serial.println("Servidor WebSocket iniciado en el puerto 81");
}

// =========================
// LOOP
// =========================
void loop()
{
    webSocket.loop();

    // ===== LECTURA DE SENSORES (igual que tu código original) =====
    long suma = 0;
    for (int i = 0; i < 20; i++)
    {
        suma += analogRead(sensorPin);
        delay(2);
    }
    float adc = suma / 20.0;
    float voltage = (adc * 3.3) / 4095.0;

    float peso = getWeight(voltage);
    if (peso < 0) peso = 0;
    if (peso > 1000) peso = 1000;

    int potADC = analogRead(potPin);
    float potVoltage = (potADC * 3.3) / 4095.0;
    float angulo = (potVoltage / 3.3) * ANGULO_MAXIMO;

    // ===== PREPARAR DATOS EN FORMATO JSON =====
    StaticJsonDocument<200> jsonDoc;
    jsonDoc["peso"] = (int)peso;
    jsonDoc["voltaje_celda"] = voltage;
    jsonDoc["angulo"] = (int)angulo;
    jsonDoc["voltaje_pot"] = potVoltage;

    String jsonString;
    serializeJson(jsonDoc, jsonString);

    // ===== ENVIAR DATOS POR WEBSOCKET =====
    webSocket.broadcastTXT(jsonString);
    Serial.println(jsonString); // Opcional: imprimir en el monitor serie para depurar

    delay(200);
}
