# CLAUDE.md — BrainSical Run (뇌지컬 런)

## Project Overview
3D multiplayer edu-party survival game built with Godot 4.4 (GDScript) + Jolt Physics.
Korean K-variety show style: quiz → wrong answer → ragdoll launch → pool splash.

## Tech Stack
- **Client:** Godot 4.4, GDScript, Jolt Physics 3D, Forward Plus renderer
- **Backend (Phase 2+):** Python FastAPI + Google Gemini 2.5 Flash
- **Database (Phase 7+):** Supabase (PostgreSQL)
- **Multiplayer (Phase 3+):** Godot ENet (High-Level Multiplayer API)

## Key Architecture Patterns

### EventBus Signal Pattern
All cross-system communication goes through `EventBus` autoload (scripts/autoload/event_bus.gd).
Never connect signals directly between distant systems. Emit to EventBus, listen from EventBus.

### Autoload Singletons
- `EventBus` — Signal hub only, no state
- `GameManager` — Game state machine, scoring, round progression
- `QuizManager` — Quiz queue with Evil Queue, grading dispatch
- `JuiceManager` — Hit-stop, slow-motion, screen effects
- `AudioManager` — Pooled SFX + BGM with tempo control
- `SettingsManager` — User preferences persistence

### Player Physics
Dual-mode: CharacterBody3D for movement → RigidBody3D ragdoll for punishment.
Ragdoll toggle managed by `ragdoll_controller.gd`.

### State Machines
Player states: IDLE, WALKING, SEATED, ANSWERING, LAUNCHED, RAGDOLL, ELIMINATED.
Stage phases: INTRO, QUESTION, ANSWERING, JUDGING, PUNISHMENT, NEXT_QUESTION, ROUND_COMPLETE.
Always validate transitions. Invalid transitions are logged and rejected.

## Development Commands

```bash
# Open project in Godot (macOS)
open -a Godot quizshow_godot/project.godot

# Run the game from CLI (if Godot is in PATH)
godot --path . --main-scene res://scenes/stages/flying_chair/flying_chair_arena.tscn

# Start the backend server (Phase 2+)
cd server && uvicorn main:app --reload --port 8000

# Run backend tests (Phase 2+)
cd server && pytest tests/ -v
```

## Code Style Rules
- GDScript: follow official Godot style guide (snake_case functions/variables, PascalCase classes)
- Use `class_name` for all scripts that need cross-referencing
- Use `@onready` with unique name references (`%NodeName`) for UI nodes
- Prefer signals over direct node references for cross-system communication
- Use `Resource` subclasses for data objects (QuizData, GradingResult, PlayerData)
- Typed GDScript: always declare parameter and return types

## File Organization
- Scenes go in `scenes/<feature>/` — one .tscn per prefab
- Scripts go in `scripts/<system>/` — organized by system, not by scene
- Each script should have a class_name and a docstring comment

## Important Notes
- Godot .tscn files use unique UIDs. When creating new scenes, let Godot assign UIDs or use the `uid://` format
- Phase 1 uses hardcoded quiz data (no server needed). Backend grading toggles via `QuizManager.use_backend`
- Audio files are not yet imported. AudioManager gracefully handles missing files with `ResourceLoader.exists()` checks
- All physics forces are tunable via @export variables on PlayerCharacter and FlyingChairController

## Documentation
- `PRD.md` — Full product requirements (Korean)
- `PLANS.md` — Development plan with phase status tracking
- `USER_GUIDE.md` — How to set up and test the prototype
- `.claude/plans/serialized-dancing-gem.md` — Detailed technical implementation plan

## IMPORTANT: Documentation Maintenance
After completing any development task that changes project status:
1. Update `PLANS.md` — Mark completed items, update status dashboard
2. Update `USER_GUIDE.md` — If new features are testable, add testing instructions
3. If a new phase begins, update the "Current Status Dashboard" at the top of PLANS.md
