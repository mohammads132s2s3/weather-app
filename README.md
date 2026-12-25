# 🌤️ Weather App

A Flutter weather app powered by a Python FastAPI backend and OpenWeather.

---

A cross-platform weather application built with Flutter and a Python FastAPI backend. The app retrieves current weather conditions and city suggestions from OpenWeather, while keeping the OpenWeather API key on the backend.

## 📌 Project Overview

Weather App is organized as a Flutter client and a separate FastAPI service:

- **Frontend:** Flutter and Dart
- **Backend:** Python and FastAPI
- **Weather provider:** OpenWeather Current Weather API
- **City search:** OpenWeather Geocoding API
- **HTTP clients:** `http` in Flutter and `httpx` in Python
- **Backend hosting:** Render

The backend returns current-weather data from OpenWeather and provides a city-search endpoint. The Flutter application consumes these endpoints and stores selected preferences and locations locally.

> **Scope note:** The current backend implementation calls OpenWeather's Current Weather endpoint. Although the frontend contains hourly and daily forecast UI/model support, the current backend does not fetch or return forecast arrays. Those sections therefore remain unavailable unless forecast data is added to the backend.

## ✨ Features

Implemented in the current codebase:

- View current weather for a selected city.
- Search for cities using backend-powered suggestions (up to five results).
- Save and remove favorite locations.
- Keep a short recent-city list (up to five entries).
- Refresh current weather data.
- Display available weather details such as temperature, feels-like temperature, humidity, pressure, wind, visibility, sunrise, and sunset.
- Switch temperature units between Fahrenheit and Celsius.
- Switch wind-speed units between mph and km/h.
- Switch pressure units between inHg and hPa.
- Automatically switch the app theme based on the selected city's sunrise and sunset times, with a fallback day/night schedule.
- Persist the selected city, saved/recent locations, and settings using `shared_preferences`.
- Show loading, empty, and error states for API requests.

The application also includes a Maps tab placeholder and alert preference controls. Map/radar data and actual notification delivery are **not implemented** in the current backend/frontend code.

## 🧰 Technologies Used

### 📱 Frontend

- Flutter
- Dart
- Provider (`provider`) for state management
- `http` for backend requests
- `shared_preferences` for local persistence
- `google_fonts` for typography
- `intl` for date/time formatting

### ⚙️ Backend

- Python
- FastAPI
- Uvicorn
- HTTPX
- python-dotenv

### 🌍 External API

- OpenWeather Current Weather API
- OpenWeather Geocoding API

## 🏗️ System Architecture

```text
┌──────────────────────────┐
│      Flutter App         │
│                          │
│ Screens / Providers      │
│ WeatherApi (HTTP client) │
└────────────┬─────────────┘
             │ HTTPS
             ▼
┌──────────────────────────┐
│      FastAPI Backend     │
│                          │
│ Weather routes           │
│ Weather service          │
│ Environment configuration│
└────────────┬─────────────┘
             │ HTTPS + API key
             ▼
┌──────────────────────────┐
│        OpenWeather       │
│                          │
│ Current weather          │
│ City geocoding           │
└──────────────────────────┘
```

The Flutter app calls the FastAPI backend rather than calling OpenWeather directly. The backend reads `OPENWEATHER_API_KEY` from its environment and uses it when requesting data from OpenWeather.

## 📱 Frontend (Flutter)

The Flutter source code is in `frontend/`.

The application uses Provider with `ChangeNotifier`-based providers:

- `WeatherProvider` manages current weather, city selection, saved locations, and recent locations.
- `SettingsProvider` manages display units, automatic theme behavior, and locally stored alert preferences.
- `WeatherApi` handles HTTP requests to the FastAPI service and parses the JSON responses.

The API base URL is selected in this order:

1. The compile-time `API_BASE_URL` value, when provided with `--dart-define`.
2. The configured production URL: `https://weather-app-5fmx.onrender.com`.

Example:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

For an Android emulator, use `http://10.0.2.2:8000` instead of `127.0.0.1` when the backend is running on the development computer.

## ⚙️ Backend (FastAPI)

The backend source code is in `backend/`.

Main components:

- `app/main.py` creates the FastAPI application and registers the weather router.
- `app/api/weather.py` defines the HTTP endpoints and translates upstream HTTP/network failures into API errors.
- `app/services/weather_service.py` calls OpenWeather using HTTPX.
- `app/core/config.py` loads the API key from the environment using python-dotenv.

The backend exposes FastAPI's interactive API documentation at `/docs` when the service is running.

## 🌦️ OpenWeather API Integration

The backend currently uses these OpenWeather endpoints:

| Purpose | OpenWeather endpoint |
|---|---|
| Current weather | `https://api.openweathermap.org/data/2.5/weather` |
| City geocoding | `https://api.openweathermap.org/geo/1.0/direct` |

Current weather requests use metric units and Persian-language weather descriptions (`units=metric`, `lang=fa`). The Flutter model converts temperature, wind speed, and pressure into the display units selected by the user.

City search requests are limited to five results. The backend returns the city name, state (when available), country, latitude, and longitude.

## 🔌 API Endpoints

The backend currently defines the following routes:

| Method | Path | Query parameters | Description |
|---|---|---|---|
| `GET` | `/` | — | Returns a welcome message and running status. |
| `GET` | `/health` | — | Returns the service health status. |
| `GET` | `/weather/test` | — | Simple weather-router test endpoint. |
| `GET` | `/weather/cities` | `q` (required, at least 2 characters) | Searches for matching cities. |
| `GET` | `/weather/current` | `city` (required) | Returns current weather for a city. |

### 🧪 Example Requests

```bash
curl http://127.0.0.1:8000/health
```

```bash
curl "http://127.0.0.1:8000/weather/cities?q=Tehran"
```

```bash
curl "http://127.0.0.1:8000/weather/current?city=Tehran"
```

### 📍 City Search Response

The city-search endpoint returns a JSON array. Each result has this shape:

```json
[
  {
    "name": "Tehran",
    "state": null,
    "country": "IR",
    "lat": 35.6944,
    "lon": 51.4215
  }
]
```

The values above are illustrative; actual results are supplied by OpenWeather.

### 🚨 Error Responses

The weather routes map upstream errors to these HTTP statuses:

| Status | Meaning |
|---|---|
| `404` | The requested city was not found (current weather route). |
| `502` | The upstream weather/geocoding provider returned an HTTP error. |
| `503` | The backend could not connect to the upstream provider. |

FastAPI may also return its standard validation response (for example, when the required `q` parameter is missing or too short).

## 🔐 Environment Variables

The backend requires one environment variable:

| Variable | Required | Description |
|---|---:|---|
| `OPENWEATHER_API_KEY` | Yes | API key issued by OpenWeather. |

Create a local environment file at `backend/.env`:

```dotenv
OPENWEATHER_API_KEY=your_openweather_api_key
```

Do not commit `.env` files or real API keys. The repository `.gitignore` excludes `.env` and `.env.*` while allowing an `.env.example` template.

For Render, add `OPENWEATHER_API_KEY` in the service's **Environment** settings. Do not put the key in source code, the Flutter app, or a public README.

## 📂 Project Structure

```text
weather-app/
├── backend/
│   ├── app/
│   │   ├── api/
│   │   │   └── weather.py
│   │   ├── core/
│   │   │   └── config.py
│   │   ├── services/
│   │   │   └── weather_service.py
│   │   └── main.py
│   └── requirements.txt
├── frontend/
│   ├── lib/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── screens/
│   │   ├── services/
│   │   ├── theme/
│   │   ├── utils/
│   │   ├── widgets/
│   │   ├── app.dart
│   │   └── main.dart
│   ├── android/
│   ├── ios/
│   ├── linux/
│   ├── macos/
│   ├── web/
│   ├── windows/
│   ├── pubspec.yaml
│   └── pubspec.lock
└── .gitignore
```

## 🚀 Installation & Setup

### 📋 Prerequisites

Install the following tools:

- Git
- Python (a version supported by the installed FastAPI dependencies)
- Flutter SDK compatible with the Dart SDK constraint in `frontend/pubspec.yaml`
- An OpenWeather API key

Clone the repository:

```bash
git clone https://github.com/YOUR_USERNAME/weather-app.git
cd weather-app
```

Replace `YOUR_USERNAME` with the GitHub account or organization that owns the repository.

## 🖥️ Running Backend Locally

From the repository root:

1. Create and activate a virtual environment.
2. Install the backend dependencies.
3. Create `backend/.env` and set `OPENWEATHER_API_KEY`.
4. Start Uvicorn from the `backend` directory.

### Windows PowerShell

```powershell
py -m venv backend/venv
.\backend\venv\Scripts\Activate.ps1
python -m pip install -r backend/requirements.txt

# Create backend/.env separately and add OPENWEATHER_API_KEY.
Set-Location backend
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### macOS / Linux

```bash
python3 -m venv backend/venv
source backend/venv/bin/activate
python -m pip install -r backend/requirements.txt

# Create backend/.env separately and add OPENWEATHER_API_KEY.
cd backend
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

The API will be available at:

- API root: `http://127.0.0.1:8000/`
- Health check: `http://127.0.0.1:8000/health`
- Interactive docs: `http://127.0.0.1:8000/docs`

Keep the backend terminal running while using the Flutter app.

## 📲 Running Flutter Frontend

Open a second terminal and run:

```bash
cd frontend
flutter pub get
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

For an Android emulator:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

For a physical device, replace the host with the development computer's LAN IP address and make sure the device can reach that computer over the network.

To build a release APK:

```bash
flutter build apk --release
```

To build for Flutter web:

```bash
flutter build web --release
```

A web deployment on a different origin may require CORS middleware and an explicit allowed-origin configuration in the FastAPI backend. CORS middleware is not present in the current backend source.

## ☁️ Deployment on Render

The repository contains a FastAPI backend; deploy the `backend` directory as a Render Web Service.

1. Push the repository to GitHub.
2. In Render, create a **New > Web Service** and connect the repository.
3. Set the **Root Directory** to `backend`.
4. Choose a Python runtime supported by the dependencies.
5. Set the **Build Command** to:

   ```bash
   pip install -r requirements.txt
   ```

6. Set the **Start Command** to:

   ```bash
   uvicorn app.main:app --host 0.0.0.0 --port $PORT
   ```

7. Add the environment variable `OPENWEATHER_API_KEY` in Render's Environment settings.
8. Deploy the service.
9. After deployment, open `/health` on the assigned service URL and confirm that it returns `{"status":"healthy"}`.

Do not add the API key to the Build Command or Start Command. Keep it in Render's private environment-variable settings.

## 🔗 Connecting Frontend to Deployed Backend

The Flutter app currently has this production backend URL configured as its default:

```text
https://weather-app-5fmx.onrender.com
```

To use another backend URL, provide it at build/run time:

```bash
cd frontend
flutter run --dart-define=API_BASE_URL=https://your-backend.onrender.com
```

For a release Android APK:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://your-backend.onrender.com
```

Replace the example URL with the actual Render service URL. The `API_BASE_URL` value is a public service address, not a secret.

## 🛡️ Security Considerations

- Keep `OPENWEATHER_API_KEY` on the backend only.
- Never commit `.env`, credentials, or private configuration files.
- Keep `.env` and `.env.*` in `.gitignore`; retain the `!.env.example` exception for a safe template.
- Configure secrets through Render's environment-variable settings.
- If an API key is ever committed or exposed, revoke/rotate it through the provider and update the backend environment variable.
- Avoid logging API keys or full request URLs containing credentials.
- Use HTTPS for deployed frontend-to-backend communication.

## ⚠️ Error Handling

The backend catches HTTP status errors and connection errors from OpenWeather and returns appropriate `502` or `503` responses. It returns `404` when the current-weather provider reports that a city does not exist.

The Flutter API client:

- Applies a request timeout.
- Handles connection and timeout failures.
- Parses JSON responses and reports invalid/unexpected payloads.
- Displays server-provided error details when available, with fallback messages for common statuses.

## 🛣️ Future Improvements

Potential next steps (not currently implemented):

- Add a forecast data source/endpoint and return real hourly and daily forecast arrays.
- Implement weather maps or radar using a suitable provider.
- Implement actual severe-weather and rain notifications.
- Add automated backend and Flutter tests for API parsing, error handling, and state management.
- Add request validation, rate limiting, and structured logging.
- Add configurable CORS origins if the Flutter web app is hosted on a separate domain.
- Pin and maintain dependency versions and add CI checks.

## 🤝 Contributing

Contributions are welcome.

1. Fork the repository.
2. Create a feature branch.
3. Make your changes and add or update tests where appropriate.
4. Run the relevant checks locally.
5. Open a pull request describing the change.

Please do not include API keys, credentials, or local environment files in commits.

## 📄 License

No license file was present in the reviewed project snapshot. Until a license is added to the repository, the project should not be assumed to be open source or available for reuse.

To make the repository's reuse terms clear, add a `LICENSE` file containing the license you choose.
