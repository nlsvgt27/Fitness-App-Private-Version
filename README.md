# 🏋️ FitnessApp — Private Version

Private iOS-App + FastAPI-Backend + (optionaler) FastMCP-Server zur Erstellung, Strukturierung und Verfolgung von Fitnessplänen.

Vollständige Spezifikation: [FITNESS_APP_SPEC.md](FITNESS_APP_SPEC.md)

## Schnellstart

### Backend + MongoDB (Docker)

```bash
cp backend/.env.example backend/.env
make backend-docker
# → http://localhost:8000/docs
# → http://localhost:8000/health
```

### Backend lokal (ohne Docker)

```bash
make setup-venv               # erstellt venv & installiert deps
cp backend/.env.example backend/.env
# eigene MongoDB unter mongodb://localhost:27017 voraussetzen
make backend
```

### iOS App (Standalone, Mock-Modus)

Da macOS keine `.xcodeproj`-Datei per CLI erzeugt, ist die Initialisierung in Xcode nötig:

1. **Xcode öffnen** → File → New → Project → iOS / App
2. Product Name: `FitnessApp`, Interface: SwiftUI, Language: Swift
3. Speicherort: `ios-app/FitnessApp/`
4. Im Projekt-Navigator die generierten Default-Dateien (`ContentView.swift`, `FitnessAppApp.swift`) **löschen**
5. Die bereits angelegten Ordner aus `ios-app/FitnessApp/FitnessApp/` per Drag&Drop ins Projekt ziehen (Option "Create groups", "Copy items if needed" **aus**)
6. In den Build Settings: Deployment Target **iOS 17.0+** setzen (wegen `@Observable`)
7. Run

Standardmäßig läuft die App im **Mock-Modus** (DEBUG-Build, keine Backend-Verbindung).
In den App-Einstellungen kann auf Live-Backend umgeschaltet werden.

## Status der Implementierung

| Phase | Status |
|-------|--------|
| 1. Grundstruktur + Backend-Skeleton + iOS Mock | ✅ |
| 2. Core CRUD Backend | ✅ (inkl. Plans, Workouts, Exercises, Progress, Media, Notifications) |
| 3. iOS Frontend (Mock + Live) | ✅ (alle Tabs vorhanden) |
| 4. Push & APNS | ⏳ (Service vorhanden, APNS-Setup folgt) |
| 5. MCP Server | ⏳ |
| 6. KI-Agent | ⏳ |

## Wichtige Befehle

```bash
make help                 # Übersicht
make backend-docker       # nur Backend + MongoDB
make up                   # alle Services (Docker)
make up-mcp               # alle Services inkl. MCP
make down                 # alle Services stoppen
make logs                 # Logs anzeigen
make test                 # Backend-Tests
```

## API

Nach Start des Backends:

- Swagger UI: <http://localhost:8000/docs>
- ReDoc:      <http://localhost:8000/redoc>
- Health:     <http://localhost:8000/health>

Alle Endpoints unter `/api/v1` erfordern den Header `X-API-Key: <key>` (Default: `dev-key-change-me`, in `.env` änderbar).

## Projektstruktur

```
backend/      FastAPI + MongoDB
mcp-server/   FastMCP (Phase 5)
ios-app/      SwiftUI-Sources (Xcode-Projekt manuell anlegen)
docker/       docker-compose Definitionen
```
