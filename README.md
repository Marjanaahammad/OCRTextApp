# ocr_app

# 📸 Image Text Compare 

This Flutter application allows users to **upload an image**, **extract temperature text** using **Google ML Kit OCR**, and **compare it with real-time weather data** from the **OpenWeatherMap API**. It supports both **Android** and **Web** platforms.

---

## 🚀 Features

- 📷 Pick image from device gallery or file system
- 🔍 Extract temperature using OCR (Optical Character Recognition)
- 🌡️ Fetch live temperature data from OpenWeatherMap
- ✅ Compare extracted and live temperatures
- 📱 Cross-platform: Android & Web support

---

## 🧰 Dependencies

| Package | Description |
|--------|-------------|
| [`image_picker`](https://pub.dev/packages/image_picker) | Pick image from device gallery |
| [`file_picker`](https://pub.dev/packages/file_picker) | Pick image on web |
| [`google_mlkit_text_recognition`](https://pub.dev/packages/google_mlkit_text_recognition) | OCR text extraction from image |
| [`http`](https://pub.dev/packages/http) | For calling OpenWeatherMap API |
| [`path_provider`](https://pub.dev/packages/path_provider) | Access temp directory for web |
| [`path`](https://pub.dev/packages/path) | Path manipulation utility |

---

## 📸 Screenshots

| Select Image | Extracted Text & Comparison |

<img width="189" height="406" alt="Screenshot 2025-08-04 001312" src="https://github.com/user-attachments/assets/aac9a249-f640-4436-80d5-b9e2c6f1a4bf" />
<img width="185" height="401" alt="Screenshot 2025-08-04 001333" src="https://github.com/user-attachments/assets/f1473241-972c-4897-aa79-88236da12f96" />




---

## 🛠️ How It Works

1. User selects an image via gallery (Android) or file (Web)
2. Google ML Kit recognizes text in the image
3. The app uses Regex to extract any 2–3 digit number (assumed to be temperature)
4. It queries the OpenWeatherMap API for current temperature in **Dhaka**
5. The app compares both values and displays a ✅ match or ❌ mismatch

---

