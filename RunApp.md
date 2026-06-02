# 🚀 RunApp — Wie starte ich was?

Praktischer Run-Guide für lokale Entwicklung. Komponenten, die getrennt oder zusammen laufen:

| Komponente | Port | Zweck |
|---|---|---|
| **MongoDB** | 27017 | Datenbank (in Docker) |
| **Backend** (FastAPI) | 8000 | REST-API + APNS + Scheduler + **Gymbo Chat** (`/api/v1/chat`) |
| **iOS-App** (SwiftUI) | — | Frontend im Xcode-Simulator (Dark Theme + Gymbo-Tab) |
| **MCP-Server** | stdio | Trainings-Tools für Claude Desktop / Cursor (optional) |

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

### API-Keys / Tokens — Was du brauchst und wo

| Token | Wofür | Wo eintragen | Default-Wert |
|---|---|---|---|
| **`X-API-Key`** | Auth zwischen iOS/MCP und Backend | [backend/.env](backend/.env) als `API_KEY` | `dev-key-change-me` (schon gesetzt) |
| **`ANTHROPIC_API_KEY`** | Gymbo-Chat (wenn `LLM_PROVIDER=anthropic`) | [backend/.env](backend/.env) | leer — kostet pro Token |
| **`OPENAI_API_KEY`** | Gymbo-Chat (wenn `LLM_PROVIDER=openai`) | [backend/.env](backend/.env) | leer — kostet pro Token |
| **`GOOGLE_API_KEY`** | Gymbo-Chat (wenn `LLM_PROVIDER=gemini`) | [backend/.env](backend/.env) | leer — **kostenlos im Free Tier** (15 req/min, 1500/Tag) |
| **Anthropic-Login** | Claude Desktop (Host für MCP) | Login in der Claude-App | — (kein Key nötig) |

Du brauchst **mindestens einen** der beiden LLM-Keys (Anthropic ODER OpenAI). Die Wahl steuert `LLM_PROVIDER`.

> ⚠ **Wichtig zur Unterscheidung:** Der `ANTHROPIC_API_KEY` (für Gymbo) und dein **Login in Claude Desktop** (für MCP) sind **zwei verschiedene Dinge**. Der Konsole-Key wird auf <https://console.anthropic.com/> erstellt und kostet Geld pro Token; das Desktop-Login ist Teil deines Claude-Abos.

### Provider wählen: Anthropic ODER OpenAI

Gymbo kann mit beiden LLM-Providern arbeiten. In [backend/.env](backend/.env):

```bash
# Provider-Switch: anthropic | openai
LLM_PROVIDER=anthropic

# Bei LLM_PROVIDER=anthropic relevant:
ANTHROPIC_API_KEY=sk-ant-...
ANTHROPIC_MODEL=claude-haiku-4-5-20251001

# Bei LLM_PROVIDER=openai relevant:
OPENAI_API_KEY=sk-proj-...
OPENAI_MODEL=gpt-4o-mini
```

Beide Key-Plätze dürfen leer sein, solange für den **aktiven** Provider ein Key gesetzt ist. Provider-Wechsel = `.env` ändern + Backend neu starten.

#### Variante A — Anthropic Claude (Default)

1. Account/Key auf <https://console.anthropic.com/settings/keys> erstellen → **Create Key** → Name z.B. `fitnessapp-gymbo` → kopieren (beginnt mit `sk-ant-…`).
2. **Billing aufladen** unter <https://console.anthropic.com/settings/billing> (mind. 5 $; Claude Haiku 4.5 ≈ < 0,002 $ pro Antwort — 5 $ reichen für tausende Chats).
3. In [backend/.env](backend/.env) sicherstellen:
   ```bash
   LLM_PROVIDER=anthropic
   ANTHROPIC_API_KEY=sk-ant-...
   ANTHROPIC_MODEL=claude-haiku-4-5-20251001    # optional, das ist der Default
   ```

**Modell-Optionen für Anthropic:**
- `claude-haiku-4-5-20251001` — **Default**, schnell + günstig (~$1/$5 pro Mio Tokens), top Tool-Calling
- `claude-sonnet-4-6` — besser bei komplexem Reasoning / mehrstufigen Agent-Plänen, ~5× teurer
- `claude-opus-4-7` — premium, maximale Qualität (für diesen Use Case meist Overkill)

#### Variante B — OpenAI GPT

1. Key auf <https://platform.openai.com/api-keys> erstellen (beginnt mit `sk-proj-…`).
2. **Billing aufladen** unter <https://platform.openai.com/account/billing> (mind. 5 $; gpt-4o-mini ≈ < 0,001 $ pro Antwort).
3. In [backend/.env](backend/.env) eintragen:
   ```bash
   LLM_PROVIDER=openai
   OPENAI_API_KEY=sk-proj-...
   OPENAI_MODEL=gpt-4o-mini               # optional, das ist der Default
   ```

**Modell-Optionen für OpenAI:**
- `gpt-4o-mini` — Default, schnell + günstig (empfohlen)
- `gpt-4o` — höhere Qualität, teurer
- `o1-mini` — Reasoning-optimiert (eingeschränktes Tool-Calling)

#### Variante C — Google Gemini (FREE TIER, keine Kreditkarte nötig)

Die günstigste Variante: Gemini hat einen großzügigen Free Tier ohne Billing-Setup.

1. Key auf <https://aistudio.google.com/apikey> erstellen — einfach mit Google-Account einloggen, **Create API Key** klicken.
2. **Kein Billing nötig** — Free Tier gibt dir:
   - `gemini-2.5-flash`: **15 Anfragen/Minute, 1500 Anfragen/Tag**
   - `gemini-2.5-pro`: ~2 Anfragen/Minute, geringerer Tages-Quota
3. In [backend/.env](backend/.env) eintragen:
   ```bash
   LLM_PROVIDER=gemini
   GOOGLE_API_KEY=AIza...
   GEMINI_MODEL=gemini-2.5-flash       # optional, das ist der Default
   ```

**Modell-Optionen für Gemini:**
- `gemini-2.5-flash` — **Default**, schnell, sehr gutes Tool-Calling, free
- `gemini-2.5-pro` — höhere Qualität, langsamer, free aber niedrigere Quota
- `gemini-2.0-flash` — stabile Variante falls 2.5 zickt

**Quota erschöpft?** Du bekommst HTTP 429 mit „Gemini Free-Tier Rate-Limit erreicht". Entweder warten (Reset täglich um Mitternacht UTC) oder kurzfristig auf `LLM_PROVIDER=anthropic` umschalten.

#### Alle drei Provider parallel konfigurieren

Du kannst alle Keys in der `.env` stehen lassen und nur über `LLM_PROVIDER` umschalten — kein erneutes Eintragen nötig:

```bash
LLM_PROVIDER=gemini             # ← einfach umschalten und Backend neu starten (anthropic | openai | gemini)
ANTHROPIC_API_KEY=sk-ant-...
OPENAI_API_KEY=sk-proj-...
GOOGLE_API_KEY=AIza...
```

Backend neu starten, damit `.env` neu gelesen wird:
```bash
# im Backend-Terminal: Ctrl+C, dann
make backend
```

Schnell prüfen, welche Variablen gerade gesetzt sind:
```bash
grep -E "^(LLM_PROVIDER|ANTHROPIC|OPENAI|GOOGLE|GEMINI)" backend/.env
```

### Backend-Dependencies aktualisieren (nach Gymbo-Update)

Wenn du das Repo gerade gepullt hast und vorher schon ein `venv` da war, fehlen die neuen Pakete (`langchain`, `anthropic`, neuere `h2`/`hyperframe`). Sauberster Weg — venv neu bauen:

```bash
cd /Users/nlsvgt27/Documents/Coding/FittnessAPP/Fitness-App-Private-Version
make reinstall      # löscht backend/venv und baut frisch mit pip 26.1.1
```

Alternativ ohne venv-Neuanlage (nur upgraden):

```bash
backend/venv/bin/pip install --upgrade pip==26.1.1
backend/venv/bin/pip install -r backend/requirements-dev.txt
```

> **APNS bewusst ausgelagert:** Das alte `apns2`-Paket zieht den ungepflegten `hyper`-Stack nach und kollidiert mit modernem httpx/anthropic. Es ist nicht mehr in `requirements.txt`. Wenn du echte Push-Notifications testen willst:
> ```bash
> backend/venv/bin/pip install -r backend/requirements-apns.txt --no-deps
> ```
> Im Dev-Modus (kein APNS-Key) ist das nicht nötig — [apns_service.py](backend/app/services/apns_service.py) lädt `apns2` lazy.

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

### 5) Gymbo-Chat testen (optional, braucht ANTHROPIC_API_KEY oder OPENAI_API_KEY)

Im Simulator: mittlerer Tab **"Gymbo"** (runder orange Button) → Frage stellen, z.B. *"Welche Workouts habe ich?"*.

Vom Terminal:
```bash
curl -X POST http://localhost:8000/api/v1/chat \
  -H "X-API-Key: dev-key-change-me" \
  -H "Content-Type: application/json" \
  -d '{"message": "Welche Pläne habe ich?", "history": []}'
```

Antwort enthält `reply` (Text für den User) und `tool_calls` (welche DB-Tools Gymbo benutzt hat).

> Wenn du `{"detail":"…_API_KEY ist nicht gesetzt …"}` mit Status 503 bekommst → siehe Abschnitt [Provider wählen: Anthropic ODER OpenAI](#provider-wählen-anthropic-oder-openai).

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

## Variante C — MCP-Server in Claude Desktop / Cursor einbinden

Der MCP-Server stellt **23 Trainings-Tools** (Plans, Workouts, Exercises, Progress, PRs, Stats) für Claude Desktop oder Cursor bereit. So kannst du **außerhalb der iOS-App** mit Claude über dein Training reden und Daten lesen/schreiben.

**Voraussetzung:** Backend (Variante A oder B) läuft auf `http://localhost:8000`.

### 1) MCP-venv einmalig anlegen

```bash
cd /Users/nlsvgt27/Documents/Coding/FittnessAPP/Fitness-App-Private-Version/mcp-server
python3 -m venv venv
venv/bin/pip install -r requirements.txt
```

Smoke-Test (sollte „23 Tools registriert" zeigen):
```bash
PYTHONPATH=. venv/bin/python -c "
import asyncio
from app.main import mcp
async def go():
    tools = await mcp.list_tools()
    print(f'{len(tools)} Tools registriert')
asyncio.run(go())
"
```

### 2) MCP-Server manuell starten (zum Testen)

```bash
cd /Users/nlsvgt27/Documents/Coding/FittnessAPP/Fitness-App-Private-Version/mcp-server
PYTHONPATH=. venv/bin/python -m app.main
```

Der Server kommuniziert über **stdio** — du siehst keinen Output, das ist normal. Beenden mit `Ctrl+C`.

### 3) In Claude Desktop registrieren — Schritt für Schritt

> **Wichtig:** Die Datei, die du in Claude Desktop unter „Settings → Developer" siehst oder die deine *Präferenzen* enthält (`preferences: {...}`), ist **NICHT** die MCP-Config. Du brauchst eine **separate** Datei mit dem genauen Namen `claude_desktop_config.json`.

#### a) Brauchst du einen API-Token? — Nein.

Der MCP-Server selbst braucht keinen separaten LLM-API-Key:
- **Claude Desktop** ist über deinen Account-Login authentifiziert (kein API-Key).
- **MCP → Backend** authentifiziert sich mit dem `X-API-Key` aus [backend/.env](backend/.env) — Default `dev-key-change-me`.
- **`ANTHROPIC_API_KEY`** oder **`OPENAI_API_KEY`** brauchst du nur für den Gymbo-Chat **im iOS-App**, nicht für MCP — die Konsole-Keys sind eine **andere** Auth-Schiene als dein Claude-Desktop-Login.

#### b) Config-Datei finden oder anlegen

```bash
# Existiert sie?
ls -la "$HOME/Library/Application Support/Claude/claude_desktop_config.json"

# Falls nicht: leer anlegen
touch "$HOME/Library/Application Support/Claude/claude_desktop_config.json"

# Im Editor öffnen
code "$HOME/Library/Application Support/Claude/claude_desktop_config.json"
# alternativ: open -e ".../claude_desktop_config.json"
```

#### c) Block einfügen

Drei mögliche Ausgangssituationen:

**i) Datei ist leer** → kompletten Block einfügen:

```json
{
  "mcpServers": {
    "fitnessapp": {
      "command": "/Users/nlsvgt27/Documents/Coding/FittnessAPP/Fitness-App-Private-Version/mcp-server/venv/bin/python",
      "args": ["-m", "app.main"],
      "cwd": "/Users/nlsvgt27/Documents/Coding/FittnessAPP/Fitness-App-Private-Version/mcp-server",
      "env": {
        "PYTHONPATH": "/Users/nlsvgt27/Documents/Coding/FittnessAPP/Fitness-App-Private-Version/mcp-server",
        "BACKEND_URL": "http://localhost:8000",
        "BACKEND_API_KEY": "dev-key-change-me"
      }
    }
  }
}
```

**ii) Datei hat schon andere Top-Level-Keys** (z.B. `preferences`) → `mcpServers` als zweiten Key **neben** dem Bestehenden anlegen. Wichtig: Komma nach dem vorherigen Block, dann neuer Key:

```json
{
  "preferences": { ...dein bestehender Inhalt... },
  "mcpServers": {
    "fitnessapp": {
      "command": "/Users/nlsvgt27/Documents/Coding/FittnessAPP/Fitness-App-Private-Version/mcp-server/venv/bin/python",
      "args": ["-m", "app.main"],
      "cwd": "/Users/nlsvgt27/Documents/Coding/FittnessAPP/Fitness-App-Private-Version/mcp-server",
      "env": {
        "PYTHONPATH": "/Users/nlsvgt27/Documents/Coding/FittnessAPP/Fitness-App-Private-Version/mcp-server",
        "BACKEND_URL": "http://localhost:8000",
        "BACKEND_API_KEY": "dev-key-change-me"
      }
    }
  }
}
```

**iii) Datei hat schon `mcpServers`** mit anderen Servern drin → nur den `"fitnessapp": { … }`-Eintrag **innerhalb** des bestehenden `mcpServers`-Objekts ergänzen (vorherigen Eintrag mit Komma trennen).

#### c.1) JSON-Validität prüfen

JSON ist pingelig — ein fehlendes Komma killt alles. Nach dem Speichern:

```bash
python3 -m json.tool "$HOME/Library/Application Support/Claude/claude_desktop_config.json" > /dev/null && echo "JSON ok" || echo "JSON kaputt"
```

Output muss `JSON ok` sein. Wenn `kaputt`, gibt der Befehl die genaue Zeile aus, wenn du das `> /dev/null` weglässt.

#### d) Backend muss laufen

MCP läuft nur, wenn das Backend auf `http://localhost:8000` erreichbar ist. **Vor** dem Claude-Desktop-Start in zwei Terminals:

```bash
# Terminal 1
docker compose -f docker/docker-compose.backend.yml up -d mongodb

# Terminal 2
make backend
```

#### e) Claude Desktop komplett neu starten

`⌘Q` **drücken** (Window-Close oder Reload reicht nicht!), dann Claude neu öffnen. Oder per Terminal:

```bash
osascript -e 'quit app "Claude"'
sleep 2
open -a Claude
```

In einem neuen Chat sollte unten das 🔨-Werkzeug-Icon auftauchen mit „fitnessapp" und 23 Tools (`list_plans`, `log_workout`, `find_personal_records`, …).

Du musst den MCP-Server **nicht manuell starten** — Claude Desktop spawnt ihn automatisch als Subprozess, wenn ein Chat öffnet.

#### f) Wenn nichts erscheint — Logs prüfen

```bash
tail -f "$HOME/Library/Logs/Claude/mcp.log"
tail -f "$HOME/Library/Logs/Claude/mcp-server-fitnessapp.log"
```

Typische Fehler:
- `ModuleNotFoundError: No module named 'app'` → `cwd` oder `PYTHONPATH` falsch.
- `No such file or directory: '.../venv/bin/python'` → MCP-venv fehlt, `make setup-venv` laufen lassen.
- `ConnectionRefused localhost:8000` → Backend läuft nicht.

### 4) In Cursor registrieren

In Cursor: **Settings → MCP → Add MCP Server**. Den gleichen JSON-Eintrag wie oben einfügen (nur den `fitnessapp`-Block, ohne den umschließenden `mcpServers`-Key).

### 5) MCP-Server in Docker (optional)

```bash
cd mcp-server
docker build -t fitnessapp-mcp .
# Lokal manuell (stdio): kein klassischer "docker run -d", sondern als Subprocess in Claude einbinden
```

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
# === Starten ===
docker compose -f docker/docker-compose.backend.yml up -d mongodb   # 1) DB
make backend                                                         # 2) Backend lokal (lädt LLM_PROVIDER + Keys aus .env)
open ios-app/FitnessApp/FitnessApp.xcodeproj                        # 3) iOS in Xcode → ⌘R
# Optional: MCP-Server wird automatisch von Claude Desktop / Cursor gestartet (Variante C)

# === Stoppen ===
# Backend: Ctrl+C im Terminal
docker compose -f docker/docker-compose.backend.yml stop             # DB pausieren
docker compose -f docker/docker-compose.backend.yml down             # DB stoppen + Container weg (Volume bleibt)

# === Logs ===
docker logs -f fitness_mongodb                                       # MongoDB-Logs
make logs-backend                                                    # nur wenn Backend in Docker läuft

# === Status ===
docker ps                                                            # laufende Container
curl http://localhost:8000/health                                    # Backend ok?
curl -H "X-API-Key: dev-key-change-me" -X POST \
  http://localhost:8000/api/v1/chat -H "Content-Type: application/json" \
  -d '{"message":"hi","history":[]}'                                 # Gymbo ok? (braucht Key für aktiven Provider)

# === Tests ===
make test                                                            # alle Backend-Tests (32)
backend/venv/bin/python -m pytest backend/tests/                     # alternativ direkt

# === MCP smoke check ===
cd mcp-server && PYTHONPATH=. venv/bin/python -m app.main            # MCP-Server stdio (Ctrl+C zum Stop)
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

### `make backend` crasht mit `AttributeError: module 'collections' has no attribute 'MutableSet'`
Im venv steckt noch das alte `hyperframe<4` (durch früher installiertes `apns2 → hyper`). Sauberster Fix:
```bash
make reinstall      # backend/venv löschen und frisch bauen
```

### `pip install` läuft ewig oder schreibt „looking at multiple versions"
Das passiert nur, wenn `apns2`/`hyper` im venv noch liegen — sie zwingen den Resolver in Backtracking. `make reinstall` räumt das auf.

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

### Gymbo-Chat antwortet mit 503 / "…_API_KEY ist nicht gesetzt"
Der Backend-Prozess sieht den Key des aktiven Providers nicht:
```bash
grep -E "^(LLM_PROVIDER|ANTHROPIC|OPENAI|GOOGLE|GEMINI)" backend/.env
# Beispiel-Output:
#   LLM_PROVIDER=anthropic
#   ANTHROPIC_API_KEY=sk-ant-...    ← muss zur LLM_PROVIDER-Wahl passen
#   OPENAI_API_KEY=                  ← darf leer bleiben, wenn anthropic aktiv ist
# Backend neu starten — .env wird nur beim Start gelesen!
```

### Gymbo antwortet mit 502 / "Guthaben aufgebraucht"
Konto des aktiven Providers hat 0 €/$ Guthaben:
- Anthropic: <https://console.anthropic.com/settings/billing>
- OpenAI: <https://platform.openai.com/account/billing>

Alternativ Provider wechseln (`LLM_PROVIDER` in `.env` umschalten + Backend neu starten).

### Gymbo antwortet, aber sagt immer das Gleiche ("Hey ich bin Gymbo…")
Die App läuft im **Mock-Modus**. In Settings → "Mock-Modus" ausschalten und App neu starten (siehe Variante A, Schritt 4).

### MCP-Server in Claude Desktop taucht nicht auf
1. Pfade in `claude_desktop_config.json` **absolut** angeben (keine `~`-Tilde).
2. Claude Desktop **vollständig beenden** (⌘Q) und neu starten — Reload reicht nicht.
3. Logs prüfen: `~/Library/Logs/Claude/mcp*.log`.
4. venv-Python existiert? → `ls mcp-server/venv/bin/python`

---

## Hinter den Kulissen

- **Default `dev-key-change-me`** ist in [backend/.env](backend/.env) und in [AppEnvironment.swift:31](ios-app/FitnessApp/FitnessApp/App/AppEnvironment.swift#L31) festgelegt — vor jedem Production-Deploy ändern!
- Der **Scheduler** (täglicher Reminder 08:00) startet automatisch mit dem Backend, siehe [scheduler_service.py](backend/app/services/scheduler_service.py).
- Mock vs. Live entscheidet sich in [AppEnvironment.swift:24](ios-app/FitnessApp/FitnessApp/App/AppEnvironment.swift#L24): wenn `apiBaseURL` in den iOS-Settings *nicht* gesetzt ist, fällt der DEBUG-Build auf Mock zurück.
- **Gymbo-Agent** ([backend/app/agent/gymbo.py](backend/app/agent/gymbo.py)) ist ein LangChain-Tool-Calling-Agent über die Anthropic Claude API. Er nutzt 21 in-process Tools, die direkt über die Services auf MongoDB zugreifen — kein HTTP-Roundtrip.
- **MCP-Server** ([mcp-server/app/main.py](mcp-server/app/main.py)) spiegelt dieselben Operationen über HTTP gegen die Backend-API, sodass auch externe Clients (Claude Desktop, Cursor) Trainingsdaten lesen/schreiben können.

---

## Startreihenfolge in einer Sitzung (Quick-Reference)

Wenn alles eingerichtet ist, brauchst du täglich nur:

```bash
# Terminal 1 — DB
docker compose -f docker/docker-compose.backend.yml up -d mongodb

# Terminal 2 — Backend (Foreground, lädt LLM_PROVIDER + Keys aus backend/.env)
make backend

# Terminal 3 (optional) — falls du Gymbo per curl testen willst
curl http://localhost:8000/health
```

```bash
# iOS-App
open ios-app/FitnessApp/FitnessApp.xcodeproj    # in Xcode ⌘R
```

**MCP-Server musst du nicht selbst starten** — Claude Desktop / Cursor starten den Subprocess automatisch, sobald er in der jeweiligen Config registriert ist (siehe Variante C).
