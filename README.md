# 📌 IOT265 - IoT System

## 📖 Mô tả
IOT265 là hệ thống IoT gồm thiết bị cảm biến, backend Spring Boot và database để thu thập và hiển thị dữ liệu theo thời gian thực.

---

# ⚙️ 1. Yêu cầu cài đặt

Trước khi chạy project, cần cài:

## 🧩 Backend
- Java JDK 17+
- Maven 3+
- IntelliJ / Eclipse
- MySQL hoặc PostgreSQL
- Postman (để test API)

## 🔌 IoT Device
- Arduino IDE
- ESP32 / ESP8266 board
- Driver USB (CH340 nếu cần)

## 🗄 Database
- MySQL Workbench hoặc XAMPP (MySQL)

---

# 🗄 2. Cài đặt Database

## Bước 1: Tạo database
```sql
CREATE DATABASE iot265;
Bước 2: Import bảng (nếu có file SQL)
Mở MySQL Workbench hoặc phpMyAdmin
Import file .sql trong thư mục /database
🚀 3. Chạy Backend (Spring Boot)
Bước 1: Mở project backend
Dùng IntelliJ hoặc Eclipse
Import Maven project
Bước 2: Cấu hình database

Mở file:

src/main/resources/application.properties

Ví dụ:

spring.datasource.url=jdbc:mysql://localhost:3306/iot265
spring.datasource.username=root
spring.datasource.password=123456

spring.jpa.hibernate.ddl-auto=update
server.port=8080
Bước 3: Chạy project
mvn spring-boot:run

👉 Hoặc chạy file:

Iot265Application.java
🔌 4. Chạy IoT (ESP32 / Arduino)
Bước 1: Mở Arduino IDE
Cài ESP32 board (Tools → Board Manager → ESP32)
Bước 2: Cài thư viện
WiFi.h
HTTPClient.h
DHT sensor library (nếu dùng DHT11/DHT22)
Bước 3: Sửa code WiFi + API
const char* ssid = "YOUR_WIFI";
const char* password = "YOUR_PASSWORD";

String serverName = "http://YOUR_IP:8080/api/sensor";

👉 Nếu chạy trên máy:

dùng IP máy tính (không dùng localhost)
ví dụ: 192.168.1.10:8080
Bước 4: Upload code
Chọn board ESP32
Chọn COM port
Click Upload
📡 5. Test API
Dùng Postman:
Gửi dữ liệu:
POST http://localhost:8080/api/sensor

Body JSON:

{
  "temperature": 30,
  "humidity": 70
}
Lấy dữ liệu mới nhất:
GET http://localhost:8080/api/sensor/latest
📊 6. Luồng hệ thống
ESP32 Sensor
     ↓
HTTP/MQTT
     ↓
Spring Boot API
     ↓
Database MySQL
     ↓
Frontend / Mobile App
🧠 7. Lỗi thường gặp
❌ Không connect được database

✔ Kiểm tra username/password MySQL

❌ ESP32 không gửi được data

✔ Kiểm tra IP máy (không dùng localhost)
✔ Cùng mạng WiFi

❌ Port 8080 bị lỗi

✔ Đổi trong application.properties

👨‍💻 Tác giả
GitHub: https://github.com/lemanh1142004
📌 Ghi chú

Project phục vụ học tập IoT + Backend Spring Boot + Database + Real-time data.


---

## 🔥 Nếu muốn nâng cấp tiếp (rất nên làm)
Mình có thể giúp bạn:
- :contentReference[oaicite:0]{index=0}
- :contentReference[oaicite:1]{index=1}
- :contentReference[oaicite:2]{index=2}
- :contentReference[oaicite:3]{index=3}
- :contentReference[oaicite:4]{index=4}

Chỉ cần nói: **“nâng cấp đồ án IOT265”** 👍
https://github.com/lemanh1142004/IOT265 bạn viết md cho cái này đi
📡 IOT265 - Smart IoT Monitoring System
📖 Giới thiệu

IOT265 là hệ thống IoT dùng để giám sát và thu thập dữ liệu cảm biến theo thời gian thực.
Hệ thống sử dụng thiết bị ESP32/Arduino gửi dữ liệu về Backend Spring Boot để lưu trữ và hiển thị trên giao diện người dùng.

Project phù hợp cho:

Học tập IoT
Thực hành Spring Boot
MQTT / HTTP communication
Realtime monitoring system
🛠 Công nghệ sử dụng
🔌 IoT Device
ESP32 / ESP8266
Arduino IDE
Sensor DHT11 / MQ2 / các cảm biến khác
🖥 Backend
Java 17
Spring Boot
Maven
REST API
JPA / Hibernate
🗄 Database
MySQL / PostgreSQL
🌐 Frontend
HTML / CSS / JavaScript
Flutter (nếu có mobile app)
📂 Cấu trúc Project
IOT265/
│
├── backend/                 # Source Spring Boot
│
├── arduino/                 # Code ESP32 / Arduino
│
├── database/                # File SQL
│
├── frontend/                # Giao diện web/mobile
│
└── README.md
⚙️ Yêu cầu cài đặt

Trước khi chạy project cần cài:

🖥 Backend
Java JDK 17+
Maven
IntelliJ IDEA hoặc Eclipse
🗄 Database
MySQL Server hoặc PostgreSQL
MySQL Workbench / pgAdmin
🔌 IoT
Arduino IDE
Driver CH340 (nếu ESP32 không nhận cổng COM)
🚀 Hướng dẫn chạy Project
1️⃣ Clone Project
git clone https://github.com/lemanh1142004/IOT265.git

Hoặc tải ZIP rồi giải nén.

2️⃣ Cài đặt Database
Tạo database
MySQL
CREATE DATABASE iot265;
Import file SQL

Nếu project có file SQL:

/database/iot265.sql

Thì import vào MySQL Workbench hoặc phpMyAdmin.

3️⃣ Chạy Backend Spring Boot
📌 Bước 1: Mở project

Mở thư mục backend bằng:

IntelliJ IDEA
Eclipse
📌 Bước 2: Cấu hình database

Mở file:

src/main/resources/application.properties

Ví dụ:

spring.datasource.url=jdbc:mysql://localhost:3306/iot265
spring.datasource.username=root
spring.datasource.password=123456

spring.jpa.hibernate.ddl-auto=update

server.port=8080
📌 Bước 3: Cài Maven dependencies

Trong terminal:

mvn clean install
📌 Bước 4: Chạy backend
mvn spring-boot:run

Hoặc chạy file:

Iot265Application.java
4️⃣ Chạy ESP32 / Arduino
📌 Bước 1: Mở Arduino IDE

Cài ESP32 Board:

Tools → Board Manager → ESP32
📌 Bước 2: Cài thư viện

Cài các thư viện:

WiFi.h
HTTPClient.h
DHT sensor library
📌 Bước 3: Sửa WiFi và API

Ví dụ:

const char* ssid = "YOUR_WIFI";
const char* password = "YOUR_PASSWORD";

String serverName = "http://192.168.1.10:8080/api/sensor";

⚠️ Không dùng:

localhost

Phải dùng IP máy tính chạy Spring Boot.

📌 Bước 4: Upload code
Chọn Board ESP32
Chọn COM Port
Click Upload
📡 API Example
Gửi dữ liệu cảm biến
POST /api/sensor

Body JSON:

{
  "temperature": 30,
  "humidity": 70
}
Lấy dữ liệu mới nhất
GET /api/sensor/latest
Lấy toàn bộ dữ liệu
GET /api/sensor/all
📊 Luồng hoạt động hệ thống
ESP32 Sensor
      ↓
HTTP / MQTT
      ↓
Spring Boot API
      ↓
MySQL Database
      ↓
Frontend Dashboard
❌ Lỗi thường gặp
Không kết nối được database

✔ Kiểm tra:

username/password
database đã tạo chưa
ESP32 không gửi được dữ liệu

✔ Kiểm tra:

đúng IP máy tính chưa
cùng mạng WiFi chưa
Port 8080 bị trùng

Đổi trong:

server.port=8081
👨‍💻 Tác giả
GitHub: lemanh1142004
📌 Ghi chú

Project được xây dựng phục vụ học tập và nghiên cứu:

IoT
Spring Boot
REST API
Realtime Monitoring System
MQTT Communication
