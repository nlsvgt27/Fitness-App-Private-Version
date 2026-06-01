# 🚀 RunApp — Wie starte ich was?

Praktischer Run-Guide für lokale Entwicklung. Es gibt drei Komponenten, die getrennt oder zusammen laufen:

| Komponente | Port | Zweck |
|---|---|---|
| **MongoDB** | 27017 | Datenbank (in Docker) |
| **Backend** (FastAPI) | 8000 | REST-API + APNS + Scheduler |
| **iOS-App** (SwiftUI) | — | Frontend im Xcode-Simulator |

---

## Voraussetzungen (einmalig)

Prüfe, ob du alles hast:

```bash
docker --version          # → Docker Desktop muss laufen (Wal-Icon in der Menüleiste)
python3 --version         # → 3.11+ empfohlen
xcodegen --version        # → 2.45+ (für Xcode-Projekt aus project.yml)
ls /Applications/Xcode.app # → Xcode muss installiert sein
```

Fehlt etwas?

```bash
# Homebrew (falls noch nicht da)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Tools
brew install --cask docker
brew install xcodegen python@3.11
```

Außerdem **einmalig**: Backend-venv anlegen:

```bash
cd /Users/nlsvgt27/Documents/Coding/FittnessAPP/Fitness-App-Private-Version
make setup-venv
```

---

## Variante A — Empfohlener Standard-Workflow

**MongoDB in Docker, Backend lokal (mit `--reload`), iOS-App im Simulator.**
So entwickelst du am angenehmsten: Backend-Code-Änderungen werden live reloaded, MongoDB läuft stabil im Container, App lebt im Xcode-Simulator.

### 1) MongoDB starten

```bash
docker compose -f docker/docker-compose.backend.yml up -d mongodb
```

Prüfen:

```bash
docker ps                                   # → fitness_mongodb läuft
docker logs fitness_mongodb --tail 5        # → "Waiting for connections" o.ä.
```

Die Datenbank `fitnessapp` wird **automatisch beim ersten Schreibzugriff erstellt** — du musst nichts manuell anlegen. MongoDB ist schemalos.

### 2) Backend starten (lokal mit venv)

```bash
make backend
```

Erwartete Ausgabe:
```
INFO:     Uvicorn running on http://127.0.0.1:8000
INFO:apscheduler.scheduler:Scheduler started
INFO:app.main:FitnessApp Backend gestartet
INFO:     Application startup complete.
```

Smoke-Test in einem zweiten Terminal:

```bash
curl http://localhost:8000/health
# → {"status":"ok","version":"1.0.0","app":"FitnessApp"}

curl http://localhost:8000/docs
# → HTML der Swagger-UI
```

Im Browser: <http://localhost:8000/docs> → interaktive API-Doku.

> **Hinweis:** Alle Endpoints unter `/api/v1` benötigen den Header `X-API-Key: dev-key-change-me` (siehe [backend/.env](backend/.env)).

### 3) iOS-App starten

```bash
open ios-app/FitnessApp/FitnessApp.xcodeproj
```

In Xcode:
1. Oben in der Toolbar **iPhone-Simulator** wählen (z.B. "iPhone 15 Pro")
2. ⌘R → Run

Beim ersten Start ist die App im **Mock-Modus** (Default im DEBUG-Build, keine Backend-Verbindung).

### 4) App auf Live-Backend umschalten

In der laufenden App im Simulator:

1. Tab **"Einstellungen"** öffnen
2. **"Mock-Modus (kein Backend)"** → AUS
3. **API URL:** `http://localhost:8000`
4. **API Key:** `dev-key-change-me`
5. Oben rechts **"Speichern"** tippen
6. **App komplett neu starten:** im Simulator zweimal die Home-Geste (oder ⌘⇧H) → App nach oben wischen → in Xcode erneut ⌘R

Danach steht in den Einstellungen unten **"Aktueller Modus: Live"**.

> **Warum funktioniert `localhost`?**  
> Der iOS-Simulator teilt sich das Netzwerk mit dem Mac — `localhost` aus dem Simulator zeigt auf den Mac. Bei einem **echten iPhone** musst du stattdessen die LAN-IP deines Macs nutzen, z.B. `http://192.168.1.42:8000` (siehe [Troubleshooting](#auf-echtem-iphone-statt-simulator)).

---

## Variante B — Alles in Docker (Backend + DB als Container)

Praktisch, wenn du das Backend nicht lokal debuggen, sondern nur "es soll laufen" willst.

```bash
make backend-docker
# oder explizit:
docker compose -f docker/docker-compose.backend.yml up -d
```

Stoppen:
```bash
docker compose -f docker/docker-compose.backend.yml down
```

Nachteil: Backend-Code-Änderungen erfordern Rebuild des Containers (`docker compose ... up -d --build`). Für aktive Entwicklung lieber Variante A.

iOS-App: gleiche Schritte wie in Variante A, Schritt 3 + 4.

---

## Datenbank ansehen, bearbeiten, zurücksetzen

### Mit `mongosh` im Container

```bash
docker exec -it fitness_mongodb mongosh fitnessapp
```

In der Shell:
```javascript
show collections                    // alle Collections auflisten
db.plans.find().pretty()            // alle Pläne ansehen
db.plans.countDocuments()           // Anzahl Dokumente
db.plans.deleteMany({})             // alle Pläne löschen (Vorsicht!)
exit
```

### Mit GUI (MongoDB Compass)

```bash
brew install --cask mongodb-compass
```

Verbinden mit: `mongodb://localhost:27017` → DB `fitnessapp` auswählen.

### Datenbank komplett resetten

```bash
docker compose -f docker/docker-compose.backend.yml down -v
# das -v löscht das mongodb_data Volume!
docker compose -f docker/docker-compose.backend.yml up -d mongodb
```

### Daten persistieren

MongoDB-Daten liegen im **Docker-Volume `docker_mongodb_data`** — bleiben also auch nach `docker compose down` (ohne `-v`) erhalten.

```bash
docker volume ls | grep mongodb     # Volume anzeigen
docker volume inspect docker_mongodb_data
```

---

## Tägliche Befehle (Cheatsheet)

```bash
# Starten
docker compose -f docker/docker-compose.backend.yml up -d mongodb   # nur DB
make backend                                                         # Backend lokal
open ios-app/FitnessApp/FitnessApp.xcodeproj                        # iOS in Xcode

# Stoppen
# Backend: Ctrl+C im Terminal
docker compose -f docker/docker-compose.backend.yml stop             # DB pausieren
docker compose -f docker/docker-compose.backend.yml down             # DB stoppen + Container weg (Volume bleibt)

# Logs
docker logs -f fitness_mongodb                                       # MongoDB-Logs
make logs-backend                                                    # nur wenn Backend in Docker läuft

# Status
docker ps                                                            # laufende Container
curl http://localhost:8000/health                                    # Backend ok?

# Tests
make test
```

---

## Xcode-Projekt aktualisieren (nach Source-Änderungen)

Wenn du neue Swift-Dateien oder Ordner hinzufügst:

```bash
cd ios-app/FitnessApp && xcodegen generate
```

Xcode merkt die Änderung beim nächsten Öffnen. Falls offen: einmal schließen und neu öffnen.

Die Source of Truth ist [ios-app/FitnessApp/project.yml](ios-app/FitnessApp/project.yml) — das `.xcodeproj` ist gitignored und wird generiert.

---

## Troubleshooting

### `make backend` schlägt fehl mit "ModuleNotFoundError"
```bash
make setup-venv     # venv & requirements installieren
```

### Backend startet, aber `/api/v1/...` gibt 401 zurück
Header fehlt. Mit curl testen:
```bash
curl -H "X-API-Key: dev-key-change-me" http://localhost:8000/api/v1/plans
```

### iOS-App zeigt nach Live-Umschaltung "Network Error" / leere Listen
1. Backend wirklich erreichbar? → `curl http://localhost:8000/health`
2. API-Key in Settings korrekt? → Default ist `dev-key-change-me`
3. App **vollständig neu gestartet**? AppEnvironment wird nur beim Launch initialisiert (siehe [AppEnvironment.swift](ios-app/FitnessApp/FitnessApp/App/AppEnvironment.swift)).
4. Letzte Hilfe: Backend-Terminal beobachten — kommen die Requests an?

### "Docker daemon not running"
Docker Desktop starten (Applications → Docker.app oder `open -a Docker`). Auf das Wal-Icon in der Menüleiste warten, bis es nicht mehr animiert ist.

### Port 27017 oder 8000 bereits belegt
```bash
lsof -i :8000                       # wer hört auf dem Port?
lsof -i :27017
kill -9 <PID>                       # oder den anderen Prozess sauber beenden
```

### Auf echtem iPhone statt Simulator
1. Mac-IP herausfinden:
   ```bash
   ipconfig getifaddr en0           # WLAN, z.B. 192.168.1.42
   ```
2. In iOS-App-Settings statt `http://localhost:8000` → `http://192.168.1.42:8000`
3. **App Transport Security**: HTTP zu Nicht-localhost-Adressen ist standardmäßig blockiert. Für Dev kannst du in [project.yml](ios-app/FitnessApp/project.yml) unter `settings.base` ergänzen:
   ```yaml
   INFOPLIST_KEY_NSAppTransportSecurity:
     NSAllowsLocalNetworking: YES
   ```
   Dann `xcodegen generate` und neu builden.
4. iPhone muss im **selben WLAN** wie der Mac sein.

### Schema-Migration / "veraltete" Daten
MongoDB ist schemalos — wenn sich Felder im Pydantic-Model ändern, sind Altdaten ggf. inkompatibel. Einfachster Fix in Dev: DB resetten (siehe oben "Datenbank komplett resetten").

---

## Hinter den Kulissen

- **Default `dev-key-change-me`** ist in [backend/.env](backend/.env) und in [AppEnvironment.swift:31](ios-app/FitnessApp/FitnessApp/App/AppEnvironment.swift#L31) festgelegt — vor jedem Production-Deploy ändern!
- Der **Scheduler** (täglicher Reminder 08:00) startet automatisch mit dem Backend, siehe [scheduler_service.py](backend/app/services/scheduler_service.py).
- Mock vs. Live entscheidet sich in [AppEnvironment.swift:24](ios-app/FitnessApp/FitnessApp/App/AppEnvironment.swift#L24): wenn `apiBaseURL` in den iOS-Settings *nicht* gesetzt ist, fällt der DEBUG-Build auf Mock zurück.
