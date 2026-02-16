# PLANS.md — BrainSical Run (뇌지컬 런) Development Plan & Status

> **Last Updated:** 2026-02-15
> **Phase:** 1 — Single-Player Flying Chair MVP
> **Overall Progress:** Phase 1 COMPLETE (15%)

---

## Current Status Dashboard

| Component | Status | Files | Lines |
|-----------|--------|-------|-------|
| Autoload Singletons | COMPLETE | 6 | 412 |
| Player Character | COMPLETE | 4 + 1 tscn | 284 + 57 |
| Quiz System | COMPLETE | 3 | 71 |
| Camera System | COMPLETE | 3 | 176 |
| Flying Chair Stage | COMPLETE | 3 + 3 tscn | 204 + 147 |
| Quiz UI | COMPLETE | 2 + 2 tscn | 153 + 109 |
| **TOTAL** | **Phase 1 Done** | **28 files** | **~1,650 lines** |

---

## Phase 1: Core Foundation & Single-Player Flying Chair MVP

**Status: COMPLETE** | **Complexity:** L | **Duration:** Done

### What's Working
- [x] Project config: Godot 4.4 + Jolt Physics + input map + 6 autoloads
- [x] EventBus: 30 cross-system signals declared
- [x] GameManager: State machine (MENU→LOBBY→LOADING→PLAYING→ROUND_END→RESULTS)
- [x] QuizManager: Quiz queue + Evil Queue (wrong answers re-queue every 3rd) + local string grading
- [x] JuiceManager: Hit-stop (0.15s freeze) + slow-motion (0.1x for 1.5s) + camera shake chain
- [x] AudioManager: 16-slot SFX pool + BGM with tempo control (awaiting audio files)
- [x] SettingsManager: Persist volume/fullscreen/vsync to user://settings.cfg
- [x] PlayerCharacter: CharacterBody3D + WASD movement + 7-state machine + RigidBody3D ragdoll
- [x] FlyingChairStage: Phase state machine (INTRO→QUESTION→ANSWERING→JUDGING→PUNISHMENT→NEXT)
- [x] Chair eject catapult animation + ragdoll launch (up:80, back:150)
- [x] Pool landing detection + splash event
- [x] Camera follow + trauma shake + launch tracking with dynamic FOV zoom
- [x] Quiz panel: question display + text input + 30s timer + submit
- [x] Result overlay: color-coded (green/yellow/red) captions with scale-in animation
- [x] 10 hardcoded Korean quiz questions with fuzzy matching

### Known Issues (Phase 1)
| ID | Severity | Issue | File | Fix |
|----|----------|-------|------|-----|
| P1-01 | LOW | No audio files exist | `assets/audio/` | Import .ogg files (code handles missing gracefully) |
| P1-02 | LOW | SplashParticles has no material | `pool_zone.tscn` | Configure GPUParticles3D material |
| P1-03 | LOW | VarietyCamDirector never instantiated | `variety_cam_director.gd` | Add to arena or integrate into GameCamera |
| P1-04 | LOW | AnimationPlayer in result_overlay unused | `result_overlay.tscn` | Using tweens instead — remove or populate |
| P1-05 | INFO | Many signals declared but not yet connected | `event_bus.gd` | Will be connected in later phases |

---

## Phase 2: AI Backend Server

**Status: NOT STARTED** | **Complexity:** L | **Est. Duration:** 2-3 weeks

### Objectives
Build Python FastAPI + Gemini 2.5 Flash backend for:
1. Quiz generation from pasted text
2. AI "나영석 PD" subjective answer grading (correct/entertainment/wrong)

### Key Deliverables
- [ ] `server/main.py` — FastAPI app with CORS
- [ ] `server/app/config.py` — pydantic-settings (GEMINI_API_KEY, etc.)
- [ ] `server/app/routers/quiz.py` — `POST /api/v1/quiz/generate`, `POST /api/v1/quiz/grade`
- [ ] `server/app/services/gemini_service.py` — Gemini 2.5 Flash wrapper
- [ ] `server/app/services/quiz_generator.py` — Text → structured quiz pipeline
- [ ] `server/app/services/answer_grader.py` — AI grading with Korean variety show persona
- [ ] `server/app/prompts/quiz_generation.py` — Jinja2-style prompt templates
- [ ] `server/app/prompts/answer_grading.py` — "나영석 PD" persona prompt
- [ ] `server/app/models/quiz.py` — Pydantic models (QuizSet, Question, GradingResult)
- [ ] `scripts/backend/api_client.gd` — Godot HTTPRequest wrapper
- [ ] `scripts/backend/quiz_api.gd` — Godot quiz API client
- [ ] Modify `quiz_manager.gd` — add `use_backend` toggle with backend grading

### API Design
```
POST /api/v1/quiz/generate
  Body: { source_text, num_questions, difficulty, language }
  Response: { quiz_id, title, questions[] }

POST /api/v1/quiz/grade
  Body: { question_text, correct_answers[], player_answer, language }
  Response: { verdict, message, score_delta, entertainment_score, explanation }
```

### Grading Persona Verdicts
| Verdict | Trigger | Example Response | Score |
|---------|---------|------------------|-------|
| **correct** | Matches semantically | "핵심은 맞췄네. 통과." | +100 |
| **entertainment** | Wrong but genuinely funny (~20%) | "어이없지만 웃겨서 살려줌 ㅋㅋ" | +50 |
| **wrong** | Wrong and not funny | "이걸 틀려? 초등학생도 아는 건데... 날아가라!" | 0 |

### Dependencies
- Gemini 2.5 Flash API key
- Python 3.11+ environment
- `fastapi`, `uvicorn`, `google-generativeai`, `pydantic-settings`

---

## Phase 3: Multiplayer Foundation

**Status: NOT STARTED** | **Complexity:** XL | **Est. Duration:** 3-4 weeks

### Objectives
Godot ENet P2P: lobby create/join, player spawning, movement sync, impulse sync.

### Key Deliverables
- [ ] `scripts/autoload/network_manager.gd` — ENet lifecycle, peer tracking
- [ ] `scripts/network/lobby_manager.gd` — Host/join room, 6-char room code
- [ ] `scripts/network/player_spawner.gd` — MultiplayerSpawner config
- [ ] `scenes/main/lobby.tscn` + `scenes/ui/lobby_ui.tscn`
- [ ] `scenes/main/game_session.tscn` — Top-level orchestrator
- [ ] Add MultiplayerSynchronizer to `player_character.tscn`
- [ ] Update `player_controller.gd` — authority checks, RPC dash/push

### Architecture Decisions
- **Host-as-authority P2P** (one player runs server + client)
- **MultiplayerSynchronizer** for continuous state (position, rotation, anim)
- **RPCs** for discrete events (answer submit, chair eject, impulse)
- **20Hz replication** (0.05s interval) with interpolation

---

## Phase 4: Flying Chair Multiplayer

**Status: NOT STARTED** | **Complexity:** L | **Est. Duration:** 2-3 weeks

### Key Deliverables
- [ ] Dynamic multi-chair spawning (2.5m spacing)
- [ ] Simultaneous answer submission with server tracking
- [ ] First-correct "Eject Neighbor" mechanic (3s window)
- [ ] Server-driven round flow state machine
- [ ] Synchronized punishment sequences (all clients see juice effects)
- [ ] Score/survival tracking + spectator mode for eliminated players

---

## Phase 5: Additional Stage Modes

**Status: NOT STARTED** | **Complexity:** XL | **Est. Duration:** 5-6 weeks

### Stage 2: Truth Door Rush (진실의 문 돌진)
- [ ] Auto-scroll runner track with bulldozer chaser
- [ ] 3 doors per question: correct=styrofoam (break), wrong=steel (CLANG + bounce)
- [ ] Dash push friends into steel doors
- [ ] Speed acceleration per cleared door set

### Stage 3: Collapsing Answer Ark (붕괴하는 정답 방주)
- [ ] Navigate obstacle course to A/B/C platforms
- [ ] Wrong platforms collapse into lava after timer
- [ ] Platform capacity = ceil(survivors * 0.5) → forces pushing/grabbing

### Stage 4: Hot Potato Time Bomb (시한폭탄 핫포테이토)
- [ ] Bomb holder sees question via targeted RPC
- [ ] Correct answer passes bomb, timer shrinks 15%
- [ ] BGM tempo += 10% each pass
- [ ] Explosion + elimination on timeout

### Stage Rotation System
- [ ] `game_manager.gd` stage cycling: flying_chair → truth_door → collapsing_ark → hot_potato
- [ ] `load_next_stage()`: clear → instantiate → initialize → start

---

## Phase 6: Polish, Juice & UX

**Status: NOT STARTED** | **Complexity:** L | **Est. Duration:** 3-4 weeks

- [ ] Full VarietyCamDirector: face zoom → arc track → FOV dynamics → splash hold
- [ ] Ragdoll squash/stretch on impact (scale 0.5x/1.3x elastic)
- [ ] Main menu with animated background
- [ ] Lobby UI: player avatars, room code, text paste area for quiz gen
- [ ] In-game HUD: lives, score, timer, round indicator
- [ ] Results screen with final rankings
- [ ] AudioManager: import all SFX/BGM, connect all events
- [ ] Post-game Shame Notes: SubViewport frame capture (480x270, 3s) + replay

---

## Phase 7: Database & Persistence

**Status: NOT STARTED** | **Complexity:** M | **Est. Duration:** 2 weeks

- [ ] Supabase schema: profiles, quiz_sets, matches, leaderboard_entries
- [ ] `POST /auth/signup`, `POST /auth/login` (Supabase Auth)
- [ ] `CRUD /ugc/quiz-sets` (community quiz sharing)
- [ ] `GET /leaderboard/rankings` + `POST /leaderboard/match-result`
- [ ] `scripts/backend/auth_api.gd` — Godot auth client

---

## Phase 8: Production & Launch Prep

**Status: NOT STARTED** | **Complexity:** L | **Est. Duration:** 3-4 weeks

- [ ] GodotSteam plugin: overlay, lobbies, achievements
- [ ] Performance: limit 2 simultaneous ragdolls, particle pools, LOD, delta compression
- [ ] Anti-cheat: server authority, answer timing validation (reject < 500ms)
- [ ] Streamer mode: WebSocket hooks for Twitch IRC (interface only)
- [ ] Educator dashboard: `/dashboard/{id}/analytics` API endpoints
- [ ] Export: Windows x86_64 (Steam), Linux, macOS

---

## Architecture Overview

### Folder Structure
```
res://
├── scenes/          # .tscn scene files organized by feature
│   ├── main/        # menu, lobby, game_session
│   ├── player/      # player_character
│   ├── stages/      # flying_chair/, truth_door/, collapsing_ark/, hot_potato/
│   ├── ui/          # quiz_panel, result_overlay, scoreboard, shame_notes
│   └── environment/ # arena_base, water_splash, lava
├── scripts/         # .gd scripts organized by system
│   ├── autoload/    # singletons (EventBus, GameManager, QuizManager, etc.)
│   ├── player/      # controller, state_machine, ragdoll, data
│   ├── stages/      # stage_base + per-stage controllers
│   ├── camera/      # game_camera, shake, variety_director
│   ├── quiz/        # quiz_data, quiz_queue, grading_result
│   ├── network/     # lobby, spawner, sync (Phase 3+)
│   ├── ui/          # panel controllers
│   └── backend/     # HTTP clients for FastAPI (Phase 2+)
├── assets/          # models, textures, audio, fonts, shaders, particles
├── resources/       # .tres data files (quiz sets, stage configs)
└── server/          # Python FastAPI backend (Phase 2+)
```

### Signal Flow (EventBus Pattern)
```
QuizManager.grade → EventBus.quiz_grading_complete
  → JuiceManager: hit-stop + slow-mo (if wrong)
  → AudioManager: SFX (ding/buzz/laugh)
  → ResultOverlay: caption display
  → FlyingChairStage: chair ejection (if wrong)
    → PlayerController.launch → EventBus.player_launched
      → GameCamera: track ragdoll with FOV zoom
      → AudioManager: launch SFX
      → PoolZone detects landing → EventBus.player_landed_in_pool
        → AudioManager: splash SFX
        → FlyingChairStage: recovery + re-seat + next question
```

### Tech Stack
| Layer | Technology | Notes |
|-------|-----------|-------|
| Client | Godot 4.4 (GDScript) | Forward Plus renderer |
| Physics | Jolt Physics 3D | Built-in Godot 4.4 module |
| Multiplayer | Godot ENet | High-Level Multiplayer API |
| Backend | Python FastAPI | Async, Gemini 2.5 Flash |
| AI | Google Gemini 2.5 Flash | Quiz gen + answer grading |
| Database | Supabase (PostgreSQL) | Auth + UGC + leaderboards |
| Target | PC (Steam) | Future: Mobile, WebGL |

---

## Timeline Summary

| Phase | Name | Size | Est. Duration | Status |
|-------|------|------|--------------|--------|
| **1** | Core + SP Flying Chair MVP | L | 3-4 wk | **COMPLETE** |
| **2** | AI Backend Server | L | 2-3 wk | NOT STARTED |
| **3** | Multiplayer Foundation | XL | 3-4 wk | NOT STARTED |
| **4** | Flying Chair Multiplayer | L | 2-3 wk | NOT STARTED |
| **5** | Additional Stage Modes | XL | 5-6 wk | NOT STARTED |
| **6** | Polish, Juice & UX | L | 3-4 wk | NOT STARTED |
| **7** | Database & Persistence | M | 2 wk | NOT STARTED |
| **8** | Production & Launch | L | 3-4 wk | NOT STARTED |
| | **TOTAL** | | **~23-32 wk** | **~15%** |
