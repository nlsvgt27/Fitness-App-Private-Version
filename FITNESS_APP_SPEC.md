# 🏋️ FitnessApp — Vollständige Projektspezifikation

> **Zweck dieser Datei:** Diese Spezifikation enthält alle notwendigen Informationen, Design Patterns, Code Rules und Architekturentscheidungen, um die FitnessApp vollständig zu implementieren. Sie ist für eine KI zur Implementierung gedacht.

---

## 📋 Inhaltsverzeichnis

1. [Projektübersicht](#1-projektübersicht)
2. [Gesamtarchitektur](#2-gesamtarchitektur)
3. [Projektstruktur](#3-projektstruktur)
4. [Design Patterns & Code Rules](#4-design-patterns--code-rules)
5. [Frontend — iOS (SwiftUI)](#5-frontend--ios-swiftui)
6. [Backend — FastAPI](#6-backend--fastapi)
7. [MCP Server — FastMCP](#7-mcp-server--fastmcp)
8. [Datenmodelle](#8-datenmodelle)
9. [API-Dokumentation](#9-api-dokumentation)
10. [Docker & Deployment](#10-docker--deployment)
11. [Umgebungsvariablen](#11-umgebungsvariablen)
12. [Implementierungsreihenfolge](#12-implementierungsreihenfolge)

---

## 1. Projektübersicht

### Ziel
Private iOS-App zur Erstellung, Strukturierung und Verfolgung von Fitnessplänen mit:
- Video-Hinterlegung für Übungen
- Push-Benachrichtigungen (Apple APNS)
- KI-gestütztem Training-Agent (zukünftig)
- MCP-Server-Anbindung für Agent-Tools (zukünftig)

### Technologie-Stack

| Schicht | Technologie |
|---|---|
| iOS Frontend | Swift 5.9+, SwiftUI, AVKit, Combine |
| Backend API | Python 3.11+, FastAPI, Uvicorn |
| Datenbank | MongoDB 7+ (via Motor, async) |
| MCP Server | Python, FastMCP |
| Container | Docker, Docker Compose |
| Push | Apple APNS (via `apns2`) |
| Video Storage | Lokal (uploads/) oder S3-kompatibel |
| Agent (später) | LangChain / LangGraph |

### Betriebsmodi

```
┌──────────────────────────────────────────────────────────┐
│  Modus 1: Frontend Standalone (Mock-Daten, kein Backend) │
│  Modus 2: Frontend + Backend (vollständig)               │
│  Modus 3: Backend + MCP Server (Agent-Modus)             │
│  Modus 4: Alles zusammen                                 │
└──────────────────────────────────────────────────────────┘
```

---

## 2. Gesamtarchitektur

```
┌─────────────────────────────────────────────────────────────────┐
│                        iOS App (SwiftUI)                        │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌────────────────┐  │
│  │Dashboard │  │  Plans   │  │ Workout  │  │   Progress     │  │
│  └──────────┘  └──────────┘  └──────────┘  └────────────────┘  │
│                    ┌──────────────────┐                         │
│                    │   APIClient      │ ← Mock-fähig (Protocol) │
│                    └────────┬─────────┘                         │
└─────────────────────────────┼───────────────────────────────────┘
                              │ REST / HTTP
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     FastAPI Backend (:8000)                      │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌────────────────┐  │
│  │ /plans   │  │/workouts │  │/exercises│  │  /media        │  │
│  └──────────┘  └──────────┘  └──────────┘  └────────────────┘  │
│  ┌──────────┐  ┌──────────┐  ┌──────────────────────────────┐   │
│  │/progress │  │ /notify  │  │    Training Agent (später)   │   │
│  └──────────┘  └──────────┘  └──────────────────────────────┘   │
│                    ┌──────────────────┐                         │
│                    │    MongoDB       │                         │
│                    └──────────────────┘                         │
└─────────────────────────────┬───────────────────────────────────┘
                              │ MCP Protocol
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                   FastMCP Server (:8001)                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐  │
│  │ fitness_tools│  │ progress_tools│  │   plan_tools         │  │
│  └──────────────┘  └──────────────┘  └──────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 3. Projektstruktur

```
fitness-app/
│
├── 📱 ios-app/                          # SwiftUI iOS App
│   └── FitnessApp/
│       ├── FitnessApp.xcodeproj
│       └── FitnessApp/
│           ├── App/
│           │   ├── FitnessApp.swift          # @main entry point
│           │   ├── AppDelegate.swift          # APNS registration
│           │   └── AppEnvironment.swift       # DI Container / Environment
│           │
│           ├── Core/
│           │   ├── Networking/
│           │   │   ├── APIClientProtocol.swift   # Protocol (Mock-fähig)
│           │   │   ├── LiveAPIClient.swift        # Echter HTTP Client
│           │   │   ├── MockAPIClient.swift         # Mock für Standalone
│           │   │   ├── APIEndpoint.swift           # Endpoint Definitionen
│           │   │   └── NetworkError.swift          # Error Types
│           │   ├── Storage/
│           │   │   ├── LocalStorage.swift          # UserDefaults Wrapper
│           │   │   └── CacheManager.swift
│           │   └── Notifications/
│           │       ├── NotificationManager.swift
│           │       └── NotificationPermission.swift
│           │
│           ├── Features/
│           │   ├── Dashboard/
│           │   │   ├── DashboardView.swift
│           │   │   └── DashboardViewModel.swift
│           │   ├── Plan/
│           │   │   ├── PlanListView.swift
│           │   │   ├── PlanDetailView.swift
│           │   │   ├── PlanEditorView.swift
│           │   │   └── PlanViewModel.swift
│           │   ├── Workout/
│           │   │   ├── WorkoutListView.swift
│           │   │   ├── WorkoutDetailView.swift
│           │   │   ├── WorkoutPlayerView.swift
│           │   │   └── WorkoutViewModel.swift
│           │   ├── Exercise/
│           │   │   ├── ExerciseListView.swift
│           │   │   ├── ExerciseDetailView.swift
│           │   │   ├── VideoPlayerView.swift       # AVKit wrapper
│           │   │   └── ExerciseViewModel.swift
│           │   ├── Progress/
│           │   │   ├── ProgressView.swift
│           │   │   ├── ChartView.swift             # Swift Charts
│           │   │   └── ProgressViewModel.swift
│           │   └── Settings/
│           │       ├── SettingsView.swift
│           │       └── SettingsViewModel.swift
│           │
│           ├── Models/
│           │   ├── FitnessPlan.swift
│           │   ├── Workout.swift
│           │   ├── Exercise.swift
│           │   ├── ProgressEntry.swift
│           │   └── Notification.swift
│           │
│           ├── DesignSystem/
│           │   ├── Colors.swift                   # App-Farben
│           │   ├── Typography.swift               # Font-Stile
│           │   ├── Components/
│           │   │   ├── FitnessCard.swift
│           │   │   ├── ProgressBar.swift
│           │   │   ├── ExerciseRow.swift
│           │   │   └── LoadingView.swift
│           │   └── Modifiers/
│           │       └── CardStyle.swift
│           │
│           ├── Resources/
│           │   ├── Assets.xcassets
│           │   ├── Info.plist
│           │   └── Localizable.strings
│           │
│           └── Preview Content/
│               └── MockData.swift                  # Preview-Daten
│
├── ⚙️ backend/                          # FastAPI Backend
│   ├── app/
│   │   ├── __init__.py
│   │   ├── main.py                      # FastAPI App Entry Point
│   │   ├── database.py                  # MongoDB Verbindung (Motor)
│   │   │
│   │   ├── api/
│   │   │   ├── __init__.py
│   │   │   ├── deps.py                  # Dependency Injection
│   │   │   └── v1/
│   │   │       ├── __init__.py
│   │   │       ├── router.py            # Haupt-Router
│   │   │       └── endpoints/
│   │   │           ├── __init__.py
│   │   │           ├── plans.py
│   │   │           ├── workouts.py
│   │   │           ├── exercises.py
│   │   │           ├── progress.py
│   │   │           ├── media.py
│   │   │           └── notifications.py
│   │   │
│   │   ├── core/
│   │   │   ├── __init__.py
│   │   │   ├── config.py                # Settings (Pydantic BaseSettings)
│   │   │   ├── security.py             # API Key Auth
│   │   │   └── exceptions.py           # Custom Exceptions
│   │   │
│   │   ├── models/
│   │   │   ├── __init__.py
│   │   │   ├── plan.py                  # Pydantic Models
│   │   │   ├── workout.py
│   │   │   ├── exercise.py
│   │   │   ├── progress.py
│   │   │   └── notification.py
│   │   │
│   │   ├── repositories/               # Repository Pattern
│   │   │   ├── __init__.py
│   │   │   ├── base.py                  # BaseRepository
│   │   │   ├── plan_repository.py
│   │   │   ├── workout_repository.py
│   │   │   ├── exercise_repository.py
│   │   │   └── progress_repository.py
│   │   │
│   │   ├── services/
│   │   │   ├── __init__.py
│   │   │   ├── plan_service.py
│   │   │   ├── workout_service.py
│   │   │   ├── exercise_service.py
│   │   │   ├── progress_service.py
│   │   │   ├── apns_service.py          # Apple Push Notifications
│   │   │   ├── media_service.py         # Video Upload/Streaming
│   │   │   └── scheduler_service.py     # APScheduler Cron Jobs
│   │   │
│   │   └── agent/                       # Training Agent (Platzhalter)
│   │       ├── __init__.py
│   │       ├── training_agent.py        # LangChain Agent (später)
│   │       └── prompts.py
│   │
│   ├── uploads/                         # Lokale Video-Dateien
│   ├── tests/
│   │   ├── __init__.py
│   │   ├── conftest.py
│   │   ├── test_plans.py
│   │   └── test_workouts.py
│   │
│   ├── .env.example
│   ├── requirements.txt
│   ├── requirements-dev.txt
│   └── Dockerfile
│
├── 🤖 mcp-server/                       # FastMCP Server
│   ├── app/
│   │   ├── __init__.py
│   │   ├── main.py                      # FastMCP Entry Point
│   │   │
│   │   ├── tools/
│   │   │   ├── __init__.py
│   │   │   ├── fitness_tools.py         # Übungs-Tools
│   │   │   ├── plan_tools.py            # Plan-Tools
│   │   │   ├── progress_tools.py        # Fortschritts-Tools
│   │   │   └── notification_tools.py    # Benachrichtigungs-Tools
│   │   │
│   │   ├── resources/
│   │   │   ├── __init__.py
│   │   │   └── fitness_resources.py     # MCP Resources
│   │   │
│   │   └── prompts/
│   │       ├── __init__.py
│   │       └── training_prompts.py      # MCP Prompt Templates
│   │
│   ├── tests/
│   ├── .env.example
│   ├── requirements.txt
│   └── Dockerfile
│
├── 🐳 docker/
│   ├── docker-compose.yml               # Alles zusammen
│   ├── docker-compose.backend.yml       # Nur Backend + DB
│   └── docker-compose.mcp.yml          # Nur MCP Server
│
├── 📝 docs/
│   ├── api.md
│   ├── architecture.md
│   └── setup.md
│
├── .gitignore
├── README.md
└── Makefile                             # Dev-Shortcuts
```

---

## 4. Design Patterns & Code Rules

### 4.1 Universelle Regeln (alle Schichten)

```
✅ DRY — Don't Repeat Yourself
✅ SOLID Prinzipien
✅ Dependency Injection überall
✅ Keine hardcodierten Werte (immer Konstanten / Config)
✅ Fehlerbehandlung immer explizit (kein silent fail)
✅ Englische Variablen-/Funktionsnamen, deutsche Kommentare erlaubt
✅ Jede Datei max. 300 Zeilen (sonst aufteilen)
✅ Alle async-Funktionen wirklich async
```

### 4.2 iOS Frontend — Patterns

#### MVVM (Model-View-ViewModel)
```swift
// ✅ RICHTIG: ViewModel ist @Observable, kein Business-Logic in Views
@Observable
final class WorkoutViewModel {
    var workouts: [Workout] = []
    var isLoading: Bool = false
    var error: Error?
    
    private let apiClient: APIClientProtocol  // ← Immer Protocol, nie konkrete Klasse
    
    init(apiClient: APIClientProtocol = AppEnvironment.shared.apiClient) {
        self.apiClient = apiClient
    }
    
    func loadWorkouts() async {
        isLoading = true
        defer { isLoading = false }
        do {
            workouts = try await apiClient.fetchWorkouts()
        } catch {
            self.error = error
        }
    }
}

// ✅ View: nur UI, keine Logik
struct WorkoutListView: View {
    @State private var viewModel = WorkoutViewModel()
    
    var body: some View {
        List(viewModel.workouts) { workout in
            WorkoutRow(workout: workout)
        }
        .task { await viewModel.loadWorkouts() }
    }
}
```

#### Protocol-basierter API Client (Standalone-fähig)
```swift
// Protocol → ermöglicht Mock-Betrieb ohne Backend
protocol APIClientProtocol {
    func fetchPlans() async throws -> [FitnessPlan]
    func fetchWorkouts() async throws -> [Workout]
    func fetchExercises() async throws -> [Exercise]
    func createPlan(_ plan: FitnessPlan) async throws -> FitnessPlan
    // ...
}

// Live-Implementierung
final class LiveAPIClient: APIClientProtocol {
    private let baseURL: URL
    private let session: URLSession
    
    func fetchPlans() async throws -> [FitnessPlan] {
        let endpoint = APIEndpoint.plans
        return try await session.decode([FitnessPlan].self, from: endpoint.request(baseURL: baseURL))
    }
}

// Mock-Implementierung (kein Netzwerk nötig)
final class MockAPIClient: APIClientProtocol {
    func fetchPlans() async throws -> [FitnessPlan] {
        // Simuliert Netzwerk-Latenz
        try await Task.sleep(nanoseconds: 500_000_000)
        return MockData.plans
    }
}
```

#### AppEnvironment (DI Container)
```swift
// Zentrale Dependency-Verwaltung
final class AppEnvironment {
    static let shared = AppEnvironment()
    
    let apiClient: APIClientProtocol
    let notificationManager: NotificationManager
    
    private init() {
        // Umschalten zwischen Mock und Live via Build-Flag oder UserDefaults
        #if DEBUG
        let useMock = ProcessInfo.processInfo.environment["USE_MOCK_API"] == "1"
        self.apiClient = useMock ? MockAPIClient() : LiveAPIClient()
        #else
        self.apiClient = LiveAPIClient()
        #endif
        
        self.notificationManager = NotificationManager()
    }
}
```

#### iOS Code Rules
```
✅ @Observable statt ObservableObject (iOS 17+)
✅ async/await überall, kein Combine für Netzwerk
✅ Alle Views sind structs
✅ ViewModels sind final class mit @Observable
✅ Keine Business-Logik in Views — nur UI-Code
✅ Konstanten in enums (nie String-Literale direkt)
✅ Preview für JEDE View mit MockAPIClient
✅ Fehler immer via .alert() dem User zeigen
✅ Kein force-unwrap (!), nur guard let / if let
```

### 4.3 Backend — Patterns

#### Repository Pattern
```python
# base.py — Alle Repositories erben davon
from typing import Generic, TypeVar, Optional, List
from motor.motor_asyncio import AsyncIOMotorCollection
from bson import ObjectId

T = TypeVar("T")

class BaseRepository(Generic[T]):
    def __init__(self, collection: AsyncIOMotorCollection):
        self.collection = collection
    
    async def find_by_id(self, id: str) -> Optional[dict]:
        return await self.collection.find_one({"_id": ObjectId(id)})
    
    async def find_all(self, skip: int = 0, limit: int = 100) -> List[dict]:
        cursor = self.collection.find().skip(skip).limit(limit)
        return await cursor.to_list(length=limit)
    
    async def create(self, data: dict) -> dict:
        result = await self.collection.insert_one(data)
        return await self.find_by_id(str(result.inserted_id))
    
    async def update(self, id: str, data: dict) -> Optional[dict]:
        await self.collection.update_one(
            {"_id": ObjectId(id)},
            {"$set": data}
        )
        return await self.find_by_id(id)
    
    async def delete(self, id: str) -> bool:
        result = await self.collection.delete_one({"_id": ObjectId(id)})
        return result.deleted_count > 0
```

#### Service Layer
```python
# plan_service.py — Business-Logik, keine HTTP-Logik
class PlanService:
    def __init__(self, repo: PlanRepository):
        self.repo = repo
    
    async def create_plan(self, plan_data: PlanCreate) -> PlanResponse:
        # Validierung & Business-Logik hier
        data = plan_data.model_dump()
        data["created_at"] = datetime.utcnow()
        result = await self.repo.create(data)
        return PlanResponse(**result)
    
    async def get_all_plans(self) -> List[PlanResponse]:
        plans = await self.repo.find_all()
        return [PlanResponse(**p) for p in plans]
```

#### Dependency Injection in FastAPI
```python
# deps.py
from functools import lru_cache
from app.database import get_database
from app.repositories.plan_repository import PlanRepository
from app.services.plan_service import PlanService

async def get_plan_service(db=Depends(get_database)) -> PlanService:
    repo = PlanRepository(db.plans)
    return PlanService(repo)

# In Endpoint nutzen:
@router.get("/plans", response_model=List[PlanResponse])
async def get_plans(service: PlanService = Depends(get_plan_service)):
    return await service.get_all_plans()
```

#### Backend Code Rules
```
✅ Pydantic für ALLE Ein- und Ausgaben
✅ Getrennte Schemas: CreateSchema, UpdateSchema, ResponseSchema
✅ Alle DB-Operationen über Repository (nie direkt in Endpoints)
✅ Alle Endpoints haben response_model
✅ HTTP-Statuscodes explizit setzen (status_code=201 bei POST)
✅ Fehler via HTTPException mit detail
✅ Logging überall (structlog oder Python logging)
✅ Keine Secrets in Code — immer aus .env via Settings
✅ Typ-Annotationen ÜBERALL (mypy-kompatibel)
✅ Docstrings für alle Services und Repositories
```

### 4.4 MCP Server — Patterns

#### Tool-Definition
```python
# fitness_tools.py
from fastmcp import FastMCP

mcp = FastMCP("FitnessAgent")

@mcp.tool()
async def get_workout_plan(plan_id: str) -> dict:
    """
    Gibt einen spezifischen Fitnessplan zurück.
    
    Args:
        plan_id: Die ID des Fitnessplans
        
    Returns:
        Dict mit Plandetails inkl. Übungen und Zeitplan
    """
    async with httpx.AsyncClient() as client:
        response = await client.get(f"{BACKEND_URL}/api/v1/plans/{plan_id}")
        return response.json()

@mcp.tool()
async def log_workout_completion(
    workout_id: str,
    duration_minutes: int,
    notes: str = ""
) -> dict:
    """Loggt eine abgeschlossene Trainingseinheit."""
    ...
```

#### MCP Code Rules
```
✅ Jedes Tool hat einen klaren Docstring (wird als Tool-Beschreibung genutzt)
✅ Klare Typen für alle Parameter
✅ Tools sind zustandslos (stateless)
✅ Fehler als Return-Wert, nicht als Exception (Agent-freundlich)
✅ Ressourcen für Lesezugriffe, Tools für Aktionen
```

---

## 5. Frontend — iOS (SwiftUI)

### 5.1 Standalone-Modus

Das Frontend MUSS ohne Backend funktionieren. Steuerung via:

```swift
// MockData.swift — vollständige Test-Daten
enum MockData {
    static let plans: [FitnessPlan] = [
        FitnessPlan(
            id: "mock-1",
            name: "Push/Pull/Legs",
            daysPerWeek: 6,
            goal: .muscleGain,
            workouts: [MockData.pushWorkout, MockData.pullWorkout]
        )
    ]
    
    static let pushWorkout = Workout(
        id: "mock-w1",
        name: "Push Day",
        exercises: [MockData.benchPress, MockData.shoulderPress]
    )
    
    static let benchPress = Exercise(
        id: "mock-e1",
        name: "Bankdrücken",
        sets: 4,
        reps: 8,
        videoURL: nil,   // Lokal: Bundle-Video oder nil
        muscleGroups: [.chest, .triceps]
    )
}
```

### 5.2 Feature: Video-Player

```swift
// VideoPlayerView.swift
import SwiftUI
import AVKit

struct VideoPlayerView: View {
    let url: URL
    @State private var player: AVPlayer?
    
    var body: some View {
        Group {
            if let player {
                VideoPlayer(player: player)
                    .onDisappear { player.pause() }
            } else {
                ProgressView("Video wird geladen...")
            }
        }
        .task {
            player = AVPlayer(url: url)
        }
    }
}
```

### 5.3 Feature: Push Notifications

```swift
// NotificationManager.swift
import UserNotifications
import UIKit

final class NotificationManager: NSObject {
    
    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .badge, .sound])
        } catch { return false }
    }
    
    func registerForAPNS() {
        DispatchQueue.main.async {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }
    
    // Wird in AppDelegate aufgerufen:
    // func application(_ application: UIApplication,
    //   didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data)
    func sendTokenToBackend(_ token: Data) async {
        let tokenString = token.map { String(format: "%02.2hhx", $0) }.joined()
        // POST /api/v1/notifications/register mit { "device_token": tokenString }
    }
}
```

### 5.4 Navigation

```swift
// Haupt-Navigation mit TabView
struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Dashboard", systemImage: "house.fill") }
            
            PlanListView()
                .tabItem { Label("Pläne", systemImage: "list.bullet") }
            
            WorkoutPlayerView()
                .tabItem { Label("Training", systemImage: "figure.strengthtraining.traditional") }
            
            ProgressView()
                .tabItem { Label("Fortschritt", systemImage: "chart.line.uptrend.xyaxis") }
            
            SettingsView()
                .tabItem { Label("Einstellungen", systemImage: "gear") }
        }
    }
}
```

---

## 6. Backend — FastAPI

### 6.1 main.py (Entry Point)

```python
# app/main.py
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from app.api.v1.router import api_router
from app.core.config import settings
from app.database import connect_db, close_db
from app.services.scheduler_service import start_scheduler, stop_scheduler

@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup
    await connect_db()
    await start_scheduler()
    yield
    # Shutdown
    await stop_scheduler()
    await close_db()

app = FastAPI(
    title="FitnessApp API",
    version="1.0.0",
    description="Backend für die private FitnessApp",
    lifespan=lifespan
)

# CORS für iOS-Entwicklung
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Statische Files (Video-Streaming)
app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")

# API Routes
app.include_router(api_router, prefix="/api/v1")

@app.get("/health")
async def health_check():
    return {"status": "ok", "version": "1.0.0"}
```

### 6.2 config.py (Settings)

```python
# app/core/config.py
from pydantic_settings import BaseSettings
from typing import List

class Settings(BaseSettings):
    # App
    APP_NAME: str = "FitnessApp"
    DEBUG: bool = False
    API_KEY: str  # Pflichtfeld, muss in .env gesetzt sein
    
    # Datenbank
    MONGODB_URL: str = "mongodb://localhost:27017"
    MONGODB_DB: str = "fitnessapp"
    
    # APNS (Apple Push)
    APNS_KEY_ID: str = ""
    APNS_TEAM_ID: str = ""
    APNS_BUNDLE_ID: str = "com.private.fitnessapp"
    APNS_KEY_PATH: str = "config/apns_key.p8"
    APNS_USE_SANDBOX: bool = True
    
    # Storage
    UPLOAD_DIR: str = "uploads"
    MAX_VIDEO_SIZE_MB: int = 500
    
    # CORS
    ALLOWED_ORIGINS: List[str] = ["http://localhost:3000"]
    
    class Config:
        env_file = ".env"

settings = Settings()
```

### 6.3 database.py

```python
# app/database.py
from motor.motor_asyncio import AsyncIOMotorClient, AsyncIOMotorDatabase
from app.core.config import settings

client: AsyncIOMotorClient = None

async def connect_db():
    global client
    client = AsyncIOMotorClient(settings.MONGODB_URL)

async def close_db():
    global client
    if client:
        client.close()

async def get_database() -> AsyncIOMotorDatabase:
    return client[settings.MONGODB_DB]
```

### 6.4 APNS Service

```python
# app/services/apns_service.py
from apns2.client import APNsClient, NotificationPriority
from apns2.payload import Payload
from app.core.config import settings
import logging

logger = logging.getLogger(__name__)

class APNSService:
    def __init__(self):
        self.client = APNsClient(
            credentials=settings.APNS_KEY_PATH,
            use_sandbox=settings.APNS_USE_SANDBOX
        )
    
    async def send_notification(
        self,
        device_token: str,
        title: str,
        body: str,
        data: dict = None
    ) -> bool:
        try:
            payload = Payload(
                alert={"title": title, "body": body},
                sound="default",
                badge=1,
                custom=data or {}
            )
            self.client.send_notification(
                token_hex=device_token,
                notification=payload,
                topic=settings.APNS_BUNDLE_ID
            )
            return True
        except Exception as e:
            logger.error(f"APNS Fehler: {e}")
            return False

apns_service = APNSService()
```

### 6.5 Media Service (Video Upload)

```python
# app/services/media_service.py
import shutil
import uuid
from pathlib import Path
from fastapi import UploadFile, HTTPException
from app.core.config import settings

class MediaService:
    def __init__(self):
        self.upload_dir = Path(settings.UPLOAD_DIR)
        self.upload_dir.mkdir(exist_ok=True)
    
    async def save_video(self, file: UploadFile) -> str:
        """Speichert Video und gibt öffentliche URL zurück."""
        # Validierung
        if not file.content_type.startswith("video/"):
            raise HTTPException(400, "Nur Video-Dateien erlaubt")
        
        # Eindeutiger Dateiname
        suffix = Path(file.filename).suffix
        filename = f"{uuid.uuid4()}{suffix}"
        filepath = self.upload_dir / filename
        
        # Speichern
        with filepath.open("wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
        
        # Öffentliche URL zurückgeben
        return f"/uploads/{filename}"
    
    def delete_video(self, url: str) -> bool:
        """Löscht Video-Datei."""
        filename = url.split("/")[-1]
        filepath = self.upload_dir / filename
        if filepath.exists():
            filepath.unlink()
            return True
        return False

media_service = MediaService()
```

### 6.6 Scheduler Service

```python
# app/services/scheduler_service.py
from apscheduler.schedulers.asyncio import AsyncIOScheduler
from apscheduler.triggers.cron import CronTrigger
import logging

logger = logging.getLogger(__name__)
scheduler = AsyncIOScheduler()

async def start_scheduler():
    scheduler.add_job(
        send_daily_reminders,
        CronTrigger(hour=8, minute=0),  # Täglich 8:00 Uhr
        id="daily_reminder",
        replace_existing=True
    )
    scheduler.start()
    logger.info("Scheduler gestartet")

async def stop_scheduler():
    scheduler.shutdown()

async def send_daily_reminders():
    """Sendet tägliche Workout-Erinnerungen."""
    from app.database import get_database
    from app.services.apns_service import apns_service
    
    db = await get_database()
    # Alle Nutzer-Tokens holen und Notifications senden
    tokens = await db.device_tokens.find().to_list(length=None)
    for token_doc in tokens:
        await apns_service.send_notification(
            device_token=token_doc["token"],
            title="💪 Zeit für dein Training!",
            body="Dein heutiges Workout wartet auf dich."
        )
```

---

## 7. MCP Server — FastMCP

### 7.1 main.py (Entry Point)

```python
# mcp-server/app/main.py
from fastmcp import FastMCP
from app.tools.fitness_tools import register_fitness_tools
from app.tools.plan_tools import register_plan_tools
from app.tools.progress_tools import register_progress_tools
from app.core.config import settings

# MCP Server erstellen
mcp = FastMCP(
    name="FitnessApp MCP Server",
    version="1.0.0"
)

# Tools registrieren
register_fitness_tools(mcp)
register_plan_tools(mcp)
register_progress_tools(mcp)

if __name__ == "__main__":
    mcp.run(
        transport="stdio",  # oder "sse" für HTTP
        host="0.0.0.0",
        port=settings.MCP_PORT
    )
```

### 7.2 Fitness Tools

```python
# mcp-server/app/tools/fitness_tools.py
import httpx
from fastmcp import FastMCP
from app.core.config import settings

BACKEND_URL = settings.BACKEND_URL

def register_fitness_tools(mcp: FastMCP):
    
    @mcp.tool()
    async def get_all_exercises() -> dict:
        """
        Gibt alle verfügbaren Übungen zurück.
        Nützlich um dem Nutzer Übungen für seinen Plan vorzuschlagen.
        """
        async with httpx.AsyncClient() as client:
            response = await client.get(f"{BACKEND_URL}/api/v1/exercises")
            return response.json()
    
    @mcp.tool()
    async def get_exercise_by_muscle_group(muscle_group: str) -> dict:
        """
        Gibt Übungen für eine spezifische Muskelgruppe zurück.
        
        Args:
            muscle_group: z.B. "chest", "back", "legs", "shoulders", "arms"
        """
        async with httpx.AsyncClient() as client:
            response = await client.get(
                f"{BACKEND_URL}/api/v1/exercises",
                params={"muscle_group": muscle_group}
            )
            return response.json()
    
    @mcp.tool()
    async def create_exercise(
        name: str,
        muscle_groups: list[str],
        sets: int,
        reps: int,
        description: str = ""
    ) -> dict:
        """
        Erstellt eine neue Übung in der Datenbank.
        
        Args:
            name: Name der Übung (z.B. "Bankdrücken")
            muscle_groups: Beanspruchte Muskeln (z.B. ["chest", "triceps"])
            sets: Anzahl Sätze
            reps: Anzahl Wiederholungen
            description: Optionale Beschreibung der Ausführung
        """
        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"{BACKEND_URL}/api/v1/exercises",
                json={
                    "name": name,
                    "muscle_groups": muscle_groups,
                    "sets": sets,
                    "reps": reps,
                    "description": description
                },
                headers={"X-API-Key": settings.BACKEND_API_KEY}
            )
            return response.json()
```

### 7.3 Plan Tools

```python
# mcp-server/app/tools/plan_tools.py

def register_plan_tools(mcp: FastMCP):
    
    @mcp.tool()
    async def create_fitness_plan(
        name: str,
        goal: str,
        days_per_week: int,
        experience_level: str
    ) -> dict:
        """
        Erstellt einen neuen personalisierten Fitnessplan.
        
        Args:
            name: Name des Plans (z.B. "Push Pull Legs")
            goal: Ziel ("muscle_gain", "fat_loss", "endurance", "strength")
            days_per_week: Trainingstage pro Woche (1-7)
            experience_level: Erfahrungslevel ("beginner", "intermediate", "advanced")
        """
        ...
    
    @mcp.tool()
    async def suggest_workout_split(
        days_per_week: int,
        goal: str
    ) -> dict:
        """
        Schlägt eine optimale Trainingsaufteilung vor.
        
        Args:
            days_per_week: Verfügbare Trainingstage
            goal: Trainingsziel
            
        Returns:
            Vorgeschlagene Split-Struktur mit Begründung
        """
        splits = {
            2: {"name": "Full Body", "days": ["Ganzkörper A", "Ganzkörper B"]},
            3: {"name": "Push/Pull/Legs", "days": ["Push", "Pull", "Legs"]},
            4: {"name": "Upper/Lower", "days": ["Oberkörper A", "Unterkörper A", "Oberkörper B", "Unterkörper B"]},
            5: {"name": "PPL + Upper/Lower", "days": ["Push", "Pull", "Legs", "Upper", "Lower"]},
            6: {"name": "PPL x2", "days": ["Push A", "Pull A", "Legs A", "Push B", "Pull B", "Legs B"]},
        }
        return splits.get(days_per_week, splits[3])
```

### 7.4 MCP Resources

```python
# mcp-server/app/resources/fitness_resources.py

def register_resources(mcp: FastMCP):
    
    @mcp.resource("fitness://muscle-groups")
    async def get_muscle_groups() -> str:
        """Liste aller verfügbaren Muskelgruppen."""
        return """
        Verfügbare Muskelgruppen:
        - chest (Brust)
        - back (Rücken)
        - shoulders (Schultern)
        - biceps (Bizeps)
        - triceps (Trizeps)
        - legs (Beine: Quadrizeps, Hamstrings, Waden)
        - glutes (Gesäß)
        - core (Rumpf/Bauch)
        """
    
    @mcp.resource("fitness://training-principles")
    async def get_training_principles() -> str:
        """Grundlegende Trainingsprinzipien für den Agenten."""
        return """
        Trainingsprinzipien:
        1. Progressive Überlastung: Gewicht/Reps steigern
        2. Volumen: Sätze x Reps x Gewicht
        3. Intensität: % des 1RM
        4. Frequenz: Wie oft pro Muskelgruppe pro Woche
        5. Erholung: Mindestens 48h zwischen Einheiten pro Muskelgruppe
        """
```

---

## 8. Datenmodelle

### 8.1 iOS Models (Swift)

```swift
// Models/FitnessPlan.swift
struct FitnessPlan: Identifiable, Codable {
    let id: String
    var name: String
    var goal: TrainingGoal
    var daysPerWeek: Int
    var workouts: [Workout]
    var createdAt: Date
    var updatedAt: Date
    
    enum TrainingGoal: String, Codable, CaseIterable {
        case muscleGain = "muscle_gain"
        case fatLoss = "fat_loss"
        case strength = "strength"
        case endurance = "endurance"
        
        var displayName: String {
            switch self {
            case .muscleGain: return "Muskelaufbau"
            case .fatLoss: return "Fettabbau"
            case .strength: return "Kraft"
            case .endurance: return "Ausdauer"
            }
        }
    }
}

// Models/Exercise.swift
struct Exercise: Identifiable, Codable {
    let id: String
    var name: String
    var muscleGroups: [MuscleGroup]
    var sets: Int
    var reps: Int
    var restSeconds: Int
    var videoURL: URL?
    var description: String
    
    enum MuscleGroup: String, Codable, CaseIterable {
        case chest, back, shoulders, biceps, triceps, legs, glutes, core
    }
}

// Models/ProgressEntry.swift
struct ProgressEntry: Identifiable, Codable {
    let id: String
    let workoutId: String
    let date: Date
    var durationMinutes: Int
    var exerciseLogs: [ExerciseLog]
    var notes: String
    
    struct ExerciseLog: Codable {
        let exerciseId: String
        var sets: [SetLog]
    }
    
    struct SetLog: Codable {
        var reps: Int
        var weightKg: Double
        var completed: Bool
    }
}
```

### 8.2 Backend Models (Pydantic)

```python
# app/models/plan.py
from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime
from enum import Enum
from bson import ObjectId

class TrainingGoal(str, Enum):
    MUSCLE_GAIN = "muscle_gain"
    FAT_LOSS = "fat_loss"
    STRENGTH = "strength"
    ENDURANCE = "endurance"

class PlanBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    goal: TrainingGoal
    days_per_week: int = Field(..., ge=1, le=7)

class PlanCreate(PlanBase):
    workout_ids: List[str] = []

class PlanUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=100)
    goal: Optional[TrainingGoal] = None
    days_per_week: Optional[int] = Field(None, ge=1, le=7)

class PlanResponse(PlanBase):
    id: str
    workout_ids: List[str]
    created_at: datetime
    updated_at: datetime
    
    class Config:
        populate_by_name = True

# app/models/exercise.py
class MuscleGroup(str, Enum):
    CHEST = "chest"
    BACK = "back"
    SHOULDERS = "shoulders"
    BICEPS = "biceps"
    TRICEPS = "triceps"
    LEGS = "legs"
    GLUTES = "glutes"
    CORE = "core"

class ExerciseBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    muscle_groups: List[MuscleGroup]
    sets: int = Field(..., ge=1, le=10)
    reps: int = Field(..., ge=1, le=100)
    rest_seconds: int = Field(default=90, ge=0, le=600)
    description: str = ""

class ExerciseCreate(ExerciseBase):
    pass

class ExerciseResponse(ExerciseBase):
    id: str
    video_url: Optional[str] = None
    created_at: datetime
```

---

## 9. API-Dokumentation

### Basis-URL
```
http://localhost:8000/api/v1
```

### Authentifizierung
```
Header: X-API-Key: <dein-api-key>
```

### Endpunkte

#### Plans
```
GET    /plans              → Alle Pläne
POST   /plans              → Plan erstellen
GET    /plans/{id}         → Plan Details
PUT    /plans/{id}         → Plan aktualisieren
DELETE /plans/{id}         → Plan löschen
```

#### Workouts
```
GET    /workouts           → Alle Workouts
POST   /workouts           → Workout erstellen
GET    /workouts/{id}      → Workout Details
PUT    /workouts/{id}      → Workout aktualisieren
DELETE /workouts/{id}      → Workout löschen
```

#### Exercises
```
GET    /exercises          → Alle Übungen (Filter: ?muscle_group=chest)
POST   /exercises          → Übung erstellen
GET    /exercises/{id}     → Übung Details
PUT    /exercises/{id}     → Übung aktualisieren
DELETE /exercises/{id}     → Übung löschen
```

#### Media (Videos)
```
POST   /media/upload       → Video hochladen (multipart/form-data)
DELETE /media/{filename}   → Video löschen
```

#### Progress
```
GET    /progress           → Fortschrittseinträge (Filter: ?workout_id=..&limit=30)
POST   /progress           → Trainingseinheit loggen
GET    /progress/stats     → Statistiken (Gesamtvolumen, Frequenz, etc.)
```

#### Notifications
```
POST   /notifications/register   → Device-Token registrieren
POST   /notifications/schedule   → Erinnerung planen
DELETE /notifications/unregister → Token entfernen
```

### Automatische Docs
```
http://localhost:8000/docs      → Swagger UI
http://localhost:8000/redoc     → ReDoc
```

---

## 10. Docker & Deployment

### 10.1 docker-compose.yml (Alles zusammen)

```yaml
# docker/docker-compose.yml
version: "3.9"

services:
  mongodb:
    image: mongo:7
    container_name: fitness_mongodb
    restart: unless-stopped
    environment:
      MONGO_INITDB_DATABASE: fitnessapp
    volumes:
      - mongodb_data:/data/db
    ports:
      - "27017:27017"
    networks:
      - fitness_network

  backend:
    build:
      context: ../backend
      dockerfile: Dockerfile
    container_name: fitness_backend
    restart: unless-stopped
    environment:
      - MONGODB_URL=mongodb://mongodb:27017
      - MONGODB_DB=fitnessapp
      - DEBUG=false
    env_file:
      - ../backend/.env
    ports:
      - "8000:8000"
    volumes:
      - ../backend/uploads:/app/uploads
    depends_on:
      - mongodb
    networks:
      - fitness_network

  mcp-server:
    build:
      context: ../mcp-server
      dockerfile: Dockerfile
    container_name: fitness_mcp
    restart: unless-stopped
    environment:
      - BACKEND_URL=http://backend:8000
    env_file:
      - ../mcp-server/.env
    ports:
      - "8001:8001"
    depends_on:
      - backend
    networks:
      - fitness_network

volumes:
  mongodb_data:

networks:
  fitness_network:
    driver: bridge
```

### 10.2 Backend Dockerfile

```dockerfile
# backend/Dockerfile
FROM python:3.11-slim

WORKDIR /app

# System-Abhängigkeiten
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Python-Abhängigkeiten
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# App-Code
COPY . .

# Uploads-Ordner
RUN mkdir -p uploads

# Nicht-Root-User für Sicherheit
RUN useradd -m -u 1000 appuser && chown -R appuser /app
USER appuser

EXPOSE 8000

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

### 10.3 MCP Server Dockerfile

```dockerfile
# mcp-server/Dockerfile
FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

RUN useradd -m -u 1000 appuser && chown -R appuser /app
USER appuser

EXPOSE 8001

CMD ["python", "-m", "app.main"]
```

### 10.4 requirements.txt (Backend)

```txt
# backend/requirements.txt
fastapi==0.111.0
uvicorn[standard]==0.29.0
motor==3.4.0
pydantic==2.7.0
pydantic-settings==2.2.1
python-multipart==0.0.9
apns2==0.7.2
APScheduler==3.10.4
python-dotenv==1.0.1
httpx==0.27.0
structlog==24.1.0
```

### 10.5 requirements.txt (MCP Server)

```txt
# mcp-server/requirements.txt
fastmcp==0.4.0
httpx==0.27.0
pydantic-settings==2.2.1
python-dotenv==1.0.1
```

### 10.6 Makefile (Dev-Shortcuts)

```makefile
# Makefile

.PHONY: help up down backend mcp logs clean

help:  ## Zeigt diese Hilfe
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

up:  ## Startet alle Services (Docker)
	docker compose -f docker/docker-compose.yml up -d

down:  ## Stoppt alle Services
	docker compose -f docker/docker-compose.yml down

backend:  ## Startet nur Backend (ohne Docker, mit venv)
	cd backend && source venv/bin/activate && uvicorn app.main:app --reload --port 8000

mcp:  ## Startet nur MCP Server (ohne Docker, mit venv)
	cd mcp-server && source venv/bin/activate && python -m app.main

backend-docker:  ## Startet nur Backend + MongoDB (Docker)
	docker compose -f docker/docker-compose.backend.yml up -d

logs:  ## Zeigt alle Logs
	docker compose -f docker/docker-compose.yml logs -f

logs-backend:  ## Zeigt nur Backend-Logs
	docker compose -f docker/docker-compose.yml logs -f backend

setup-venv:  ## Erstellt venv für Backend und MCP
	cd backend && python3 -m venv venv && source venv/bin/activate && pip install -r requirements.txt
	cd mcp-server && python3 -m venv venv && source venv/bin/activate && pip install -r requirements.txt

clean:  ## Löscht Docker-Container und Volumes
	docker compose -f docker/docker-compose.yml down -v --remove-orphans
```

---

## 11. Umgebungsvariablen

### Backend `.env.example`

```env
# backend/.env.example
# ── App ──────────────────────────────────────────
API_KEY=dein-sicherer-api-key-hier
DEBUG=true

# ── Datenbank ─────────────────────────────────────
MONGODB_URL=mongodb://localhost:27017
MONGODB_DB=fitnessapp

# ── Apple Push Notifications ──────────────────────
# Aus dem Apple Developer Portal
APNS_KEY_ID=ABCDEF1234
APNS_TEAM_ID=XXXXXXXXXX
APNS_BUNDLE_ID=com.private.fitnessapp
APNS_KEY_PATH=config/apns_key.p8
APNS_USE_SANDBOX=true

# ── Storage ───────────────────────────────────────
UPLOAD_DIR=uploads
MAX_VIDEO_SIZE_MB=500

# ── CORS ──────────────────────────────────────────
ALLOWED_ORIGINS=["http://localhost:3000"]
```

### MCP Server `.env.example`

```env
# mcp-server/.env.example
BACKEND_URL=http://localhost:8000
BACKEND_API_KEY=dein-sicherer-api-key-hier
MCP_PORT=8001
MCP_TRANSPORT=sse
```

---

## 12. Implementierungsreihenfolge

### Phase 1: Grundstruktur (Woche 1)
```
1. [ ] Projektordner anlegen (exakt wie in Abschnitt 3)
2. [ ] Backend: FastAPI Grundgerüst (main.py, config.py, database.py)
3. [ ] Backend: MongoDB-Verbindung testen
4. [ ] Backend: Health-Endpoint (/health)
5. [ ] Docker Compose für Backend + MongoDB aufsetzen
6. [ ] iOS: Xcode-Projekt erstellen, Ordnerstruktur anlegen
7. [ ] iOS: MockAPIClient implementieren (alle Methoden mit Mock-Daten)
8. [ ] iOS: AppEnvironment mit Mock-Modus
```

### Phase 2: Core Features Backend (Woche 2)
```
9.  [ ] Models: Pydantic Schemas für alle Entitäten
10. [ ] Repositories: BaseRepository + alle spezifischen Repos
11. [ ] Services: Alle Business-Logic Services
12. [ ] Endpoints: CRUD für Plans, Workouts, Exercises, Progress
13. [ ] Media: Video-Upload Endpoint mit Multer
14. [ ] Tests: pytest für alle Endpoints
```

### Phase 3: iOS Frontend (Woche 3)
```
15. [ ] iOS: Alle Datenmodelle (Codable Structs)
16. [ ] iOS: LiveAPIClient (echte HTTP-Calls)
17. [ ] iOS: Dashboard, Plan, Workout Views
18. [ ] iOS: Exercise mit VideoPlayer (AVKit)
19. [ ] iOS: Progress mit Charts
20. [ ] iOS: Settings View
```

### Phase 4: Push & Notifications (Woche 4)
```
21. [ ] Backend: APNS Service konfigurieren (Apple Dev Account benötigt)
22. [ ] Backend: Scheduler für tägliche Reminders
23. [ ] iOS: NotificationManager, AppDelegate
24. [ ] iOS: Device-Token an Backend senden
25. [ ] Notification Settings View
```

### Phase 5: MCP Server (Woche 5)
```
26. [ ] MCP: Grundstruktur, main.py
27. [ ] MCP: Fitness Tools (CRUD über Backend)
28. [ ] MCP: Plan Tools + Suggestions
29. [ ] MCP: Progress Tools
30. [ ] MCP: Resources und Prompts
31. [ ] Docker: MCP Server integrieren
```

### Phase 6: Agent (Woche 6+, optional)
```
32. [ ] LangChain/LangGraph Setup im Backend
33. [ ] Agent mit MCP-Tools verbinden
34. [ ] Chat-Interface in iOS App
35. [ ] Agent-Endpoint im Backend
```

---

## Schnellstart

### Option A: Docker (empfohlen, plattformunabhängig)
```bash
git clone <repo>
cd fitness-app
cp backend/.env.example backend/.env  # .env anpassen!
cp mcp-server/.env.example mcp-server/.env
make up
# Backend: http://localhost:8000/docs
# MCP: http://localhost:8001
```

### Option B: Lokal mit venv (ohne Docker)
```bash
# Backend
cd backend
python3 -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env            # .env anpassen
uvicorn app.main:app --reload

# MCP Server (neues Terminal)
cd mcp-server
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python -m app.main
```

### iOS Frontend — Standalone (kein Backend nötig)
```
1. FitnessApp.xcodeproj in Xcode öffnen
2. Schema: "FitnessApp (Mock)" auswählen
   ODER in Scheme: Environment Variable USE_MOCK_API=1 setzen
3. Auf Simulator oder Gerät ausführen
```

---

*Erstellt für private Nutzung — iOS + FastAPI + FastMCP — Stand: 2025*
