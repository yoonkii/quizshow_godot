# USER_GUIDE.md — Testing the BrainSical Run Prototype

> **Version:** Phase 1 MVP (Single-Player Flying Chair Quiz)
> **Last Updated:** 2026-02-15

---

## Prerequisites

### Required Software

| Software | Version | Download |
|----------|---------|----------|
| **Godot Engine** | 4.4+ (standard) | https://godotengine.org/download |
| **Operating System** | macOS, Windows 10+, or Linux | — |

> **Important:** Use the standard Godot 4.4 build (not .NET). The project uses GDScript, not C#.

### Hardware Requirements (Minimum)

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| CPU | Any modern dual-core | Quad-core |
| RAM | 4 GB | 8 GB |
| GPU | OpenGL 3.3 / Vulkan 1.0 | Vulkan 1.2+ |
| Disk Space | 100 MB | 500 MB |
| Display | 1280x720 | 1920x1080 |

---

## Setup Instructions

### Step 1: Clone or Download the Project

```bash
# If using git:
git clone <repository-url>
cd quizshow_godot

# Or download and extract the ZIP to any folder
```

### Step 2: Open in Godot

1. Launch **Godot 4.4**
2. Click **"Import"** in the Project Manager
3. Navigate to the `quizshow_godot` folder
4. Select `project.godot` and click **"Import & Edit"**

### Step 3: Verify Project Settings

Godot should auto-detect all configurations, but verify:

1. **Project → Project Settings → Physics → 3D:**
   - Physics Engine should be set to **JoltPhysics3D**
   - If not available, the default GodotPhysics3D will work (less stable ragdolls)

2. **Project → Project Settings → Autoload:**
   - You should see 6 autoloads: EventBus, GameManager, QuizManager, JuiceManager, AudioManager, SettingsManager

3. **Project → Project Settings → Input Map:**
   - WASD movement, Shift (dash), E (grab), F (interact), Enter (submit answer)

### Step 4: Run the Game

1. Press **F5** (or the Play button ▶) to run
2. The main scene (`flying_chair_arena.tscn`) will launch automatically

---

## How to Play

### Controls

| Key | Action |
|-----|--------|
| **W/A/S/D** | Move forward/left/back/right |
| **F** | Interact (sit in chair) |
| **Enter** | Submit answer |
| **Shift** | Dash forward |
| **E** | Grab (not yet implemented) |

### Game Flow

1. **Game starts** → Your character spawns near a chair
2. **Auto-seat** → The game automatically seats you in the chair
3. **Quiz appears** → A Korean quiz question appears at the bottom of the screen
4. **Type your answer** → Click the text input field and type
5. **Submit** → Press Enter or click "제출 (Enter)"
6. **Judgment** → The game grades your answer:

| Result | What Happens |
|--------|-------------|
| **Correct** (green) | "핵심은 맞췄네. 통과." — You stay seated, next question |
| **Wrong** (red) | Roast caption → hit-stop freeze → camera shake → slow-motion → chair catapults you → ragdoll flies through air → camera tracks you → splash into pool |
| **Time Expired** | Auto-submitted as wrong answer |

7. **After Wrong Answer** → You recover, re-seat, and get the next question
8. **Evil Queue** → Wrong questions come back later! You must learn them

### Sample Quiz Questions (Korean)

The prototype includes 10 hardcoded Korean quiz questions:

| Question | Accepted Answers |
|----------|-----------------|
| 대한민국의 수도는? | 서울, 서울특별시, Seoul |
| 물의 화학식은? | H2O, h2o |
| 지구에서 가장 큰 대양은? | 태평양, Pacific |
| 1 + 1 = ? | 2, 이, two |
| 세종대왕이 만든 문자는? | 한글, 훈민정음, Hangul |
| 빛의 속도는 초속 약 몇 km? | 30만, 300000 |
| DNA 이중나선 구조를 발견한 과학자는? | 왓슨, 크릭, Watson, Crick |
| 대한민국의 국화(國花)는? | 무궁화, Rose of Sharon |
| 파이(π)의 소수점 둘째 자리까지의 값은? | 3.14 |
| 광합성에 필요한 기체는? | 이산화탄소, CO2 |

> **Tip:** The grading uses fuzzy matching — partial matches and substrings are accepted.

---

## What to Test

### Core Gameplay Loop
- [ ] Character moves smoothly with WASD
- [ ] Character auto-seats in chair on game start
- [ ] Quiz panel appears with question text and timer
- [ ] Text input accepts Korean and English text
- [ ] Correct answer shows green "통과" caption
- [ ] Wrong answer triggers the full punishment sequence:
  - [ ] Hit-stop (brief freeze)
  - [ ] Camera shake
  - [ ] Slow-motion effect
  - [ ] Chair catapult animation
  - [ ] Ragdoll physics launch
  - [ ] Camera tracks the flying ragdoll
  - [ ] Pool splash on landing
- [ ] After recovery, player re-seats and gets the next question
- [ ] Evil Queue: previously wrong questions reappear

### Game Juice Quality
- [ ] Hit-stop feels punchy (not too long, not too short)
- [ ] Slow-motion creates tension
- [ ] Camera shake intensity feels right
- [ ] Launch trajectory looks satisfying (arc, height, distance)
- [ ] Camera tracking follows the ragdoll smoothly
- [ ] FOV zoom-in during launch tracking works

### Timer Behavior
- [ ] 30-second timer counts down visually
- [ ] Timer bar animates from full to empty
- [ ] Time expiration auto-submits empty answer (triggers wrong)

### Edge Cases
- [ ] Submitting empty answer (just press Enter)
- [ ] Submitting answer with extra whitespace
- [ ] Submitting answer with mixed case (e.g., "h2o" vs "H2O")
- [ ] Rapidly pressing Enter multiple times
- [ ] What happens when all 10 questions are exhausted?
- [ ] What happens with Evil Queue questions (answer wrong repeatedly)?

---

## Known Limitations (Phase 1)

| Limitation | Description | Planned Fix |
|-----------|-------------|-------------|
| **Single-player only** | No multiplayer networking | Phase 3 |
| **No audio** | Sound effects and music not yet imported | Phase 6 |
| **No particle effects** | Pool splash particles not configured | Phase 6 |
| **Hardcoded quiz** | Only 10 Korean questions, no AI generation | Phase 2 |
| **Local grading only** | Simple string matching, no AI humor detection | Phase 2 |
| **No scoreboard UI** | Score tracked internally but not displayed | Phase 6 |
| **No main menu** | Game starts directly in the arena | Phase 6 |
| **Placeholder graphics** | CSG primitives (boxes, capsules) instead of 3D models | Art pipeline |
| **No gamepad support** | Keyboard only | Phase 8 |
| **One chair only** | Arena has a single chair (multiplayer will have 2-8) | Phase 4 |

---

## Troubleshooting

### "JoltPhysics3D not found"
- Godot 4.4 includes Jolt as a built-in module. If using an older version, the project falls back to GodotPhysics3D automatically.
- To manually switch: Project → Project Settings → Physics → 3D → Physics Engine

### Game doesn't start (no main scene)
- Verify `project.godot` has: `run/main_scene="res://scenes/stages/flying_chair/flying_chair_arena.tscn"`
- If missing, go to Project → Project Settings → Application → Run → Main Scene

### Character falls through floor
- Check the ArenaFloor StaticBody3D has a CollisionShape3D enabled
- Verify player's CollisionShape3D is not disabled

### Quiz panel doesn't appear
- Ensure the QuizPanel instance exists under UILayer in `flying_chair_arena.tscn`
- Check Godot Output panel for script errors

### Ragdoll doesn't fly
- Verify RagdollBody (RigidBody3D) exists in `player_character.tscn`
- Check that `freeze` property is toggled correctly by RagdollController
- In Godot, select RagdollBody → verify collision_layer=4, collision_mask=1

### No sound
- Expected! Audio files are not yet imported. The AudioManager gracefully handles missing files.

---

## Project File Map

```
quizshow_godot/
├── project.godot          ← Godot project config
├── PRD.md                 ← Product Requirements Document (Korean)
├── PLANS.md               ← Development plan & status tracking
├── USER_GUIDE.md          ← This file
├── CLAUDE.md              ← AI assistant instructions
├── scenes/
│   ├── player/
│   │   └── player_character.tscn   ← Player body + ragdoll
│   ├── stages/flying_chair/
│   │   ├── flying_chair_arena.tscn ← MAIN SCENE (run this)
│   │   ├── chair.tscn              ← Catapult chair prefab
│   │   └── pool_zone.tscn          ← Water landing zone
│   └── ui/
│       ├── quiz_panel.tscn         ← Question + answer input
│       └── result_overlay.tscn     ← PASS/FAIL caption overlay
├── scripts/
│   ├── autoload/           ← 6 singleton managers
│   ├── player/             ← Character controller + state machine
│   ├── stages/             ← Stage controllers
│   ├── camera/             ← Camera system
│   ├── quiz/               ← Quiz data structures
│   └── ui/                 ← UI controllers
└── assets/                 ← (mostly empty, awaiting art/audio)
```

---

## Feedback Channels

When testing, please note:
1. **Bug reports**: Describe what you expected vs. what happened
2. **Game feel**: Does the launch feel satisfying? Too fast? Too slow?
3. **Quiz UX**: Is the quiz panel readable? Is the timer visible enough?
4. **Camera**: Does the tracking feel cinematic or jarring?
5. **Physics**: Does the ragdoll look funny/entertaining or broken?

---

## Next Steps After Phase 1

| Priority | Feature | When |
|----------|---------|------|
| 1 | AI-powered quiz generation + grading (Gemini) | Phase 2 |
| 2 | Multiplayer (2-8 players in same arena) | Phase 3 |
| 3 | Eject neighbor mechanic | Phase 4 |
| 4 | 3 additional stage modes | Phase 5 |
| 5 | Full audio + visual polish | Phase 6 |
