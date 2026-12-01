# SentiSpan — Houston Infrastructure & Flood Risk App (Flutter)

A cross-platform Flutter mobile app for monitoring real-time infrastructure and flood risk across **Houston, Texas**. Connects to the live SentiSpan REST API to visualize scored NBI bridges, USGS bayou water levels, Houston 311 surface tickets, and City Council Districts.

- **Download Android APK:** [Latest Release](https://github.com/M-MubashirAli/SentiSpan_App/releases)
- **Live Backend API Docs:** `https://sentispan.runasp.net/scalar/v1`

---

## Features

- **Houston Risk Index Badge:** Live 0–100 composite risk score for the Houston metro area.
- **Interactive Bridge Risk Map:** Displays **4,073 scored Houston-area NBI bridges** using `flutter_map` and `latlong2`, color-coded by DIRE risk score.
- **Live Bayou Flood Gages:** Real-time water-level pins for **54 USGS Houston bayou gages**.
- **311 Civic Summary:** Live summary of recent Houston 311 surface-defect tickets.
- **Council District Lookup:** Resolves map coordinates to their active Houston City Council District.

---

## Tech Stack

- **Framework:** Flutter / Dart
- **Mapping:** `flutter_map`, `latlong2`
- **Networking:** HTTPS REST client connected to `https://sentispan.runasp.net`

---

<p align="center">
  <img src="screenshots/img1.jpg" width="220" alt="Houston Risk Index" />
  <img src="screenshots/img2.jpg" width="220" alt="Houston Risk Index" />
  <img src="screenshots/img3.jpg" width="220" alt="Houston Risk Index" />
  <img src="screenshots/img4.jpg" width="220" alt="Houston Risk Index" />
  <img src="screenshots/img5.jpg" width="220" alt="Houston Risk Index" />
  
</p>

## Run Locally

```bash
git clone [https://github.com/M-MubashirAli/SentiSpan_App.git](https://github.com/M-MubashirAli/SentiSpan_App.git)
cd SentiSpan_App
flutter pub get
flutter run
