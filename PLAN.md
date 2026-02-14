# Karate Rating App — Execution Plan v1.0 (Claude Code / Opus 4.6)

## 0) Notes on safe prompt sizing (Claude Pro)
Opus 4.6 can generate long outputs, but Claude Pro limits can still interrupt long sessions. We will:
- keep each step small enough for one prompt,
- avoid doing architecture + UI + storage + tests in one step,
- run checks after every step,
- maintain `PROGRESS.md` and `DECISIONS.md` so we can resume cleanly.

## 1) Plan sanity check (patches to v1.0)
Your functional plan is solid. The weak spots that usually break such apps in practice, and our fixes:

1. **Season / time window**  
   Fix: define rating windows explicitly:
   - “All time”
   - “Season YYYY” (Jan 1 – Dec 31 by default, configurable later)
   - “Custom range”
   We store tournament date and compute totals by query filters.

2. **Age group rules**  
   Fix: age group is derived from `birthDate` at tournament date. For MVP we implement age filters as:
   - “All ages” or “age as of tournament date” with a simple group set (e.g., U10/U12/U14/U16/U18/Adult) configurable later.
   This avoids hardcoding federation-specific group logic too early.

3. **Tie-breakers**  
   Fix: define deterministic ordering:
   - primary: total points desc
   - secondary: number of 1st places desc
   - tertiary: number of 2nd places desc
   - then: athlete name asc
   This prevents “random swapping” in the UI.

4. **Rules change over time**  
   Fix: store a `rulesetVersion` on each computed result row.  
   MVP: version = `"v1"` constant, but the data model supports future changes.

5. **Decimal points (4.5, 1.5, …)**  
   Fix: use `Decimal`-like handling strategy:
   - store points in DB as `INTEGER` “tenths” (x10) or “halves” (x2).  
   MVP: use **x2** so 4.5 becomes 9, 1.5 becomes 3. Display = value/2.
   This avoids floating rounding bugs.

## 2) Target architecture (minimal but scalable)
- Flutter app (iOS/Android/Web)
- Offline-first local DB (SQLite via Drift)
- Clean separation:
  - `domain/` (entities, rules engine)
  - `data/` (drift tables, repositories)
  - `features/` (ui + riverpod)
  - `shared/` (widgets, formatting)

We skip backend in MVP. Later we can add Supabase sync.

## 3) Repository conventions
- `analysis_options.yaml` strict
- formatting via `dart format`
- tests for rules engine + repositories
- avoid extra abstractions unless needed

---

# 4) CLAUDE.md (project system prompt)
Create a file `CLAUDE.md` at repo root with the following content:

```md
# Project: Karate Rating App

You are Claude Code working inside this repository.
Goal: implement an offline-first Flutter app that tracks karate tournament results and computes ratings.

## Non-goals (avoid overengineering)
- Do not add backend, auth, or cloud sync unless explicitly requested.
- Do not introduce heavy abstractions or extra files unless required.
- Prefer simple, testable code over flexible frameworks.

## Workflow rules
1) Before changes: briefly state what files you will touch.
2) Make the smallest change that satisfies the step.
3) Run/check commands requested by the step and report results.
4) If something is unclear, make a reasonable assumption and write it into `DECISIONS.md`.

## Quality bar
- Keep business logic in `lib/domain/` (pure Dart).
- Rules engine must have unit tests.
- No floating-point for points: store as integer “half-points” (x2).
- Keep UI minimal and functional. Use Material 3.

## Commands
- `flutter test`
- `flutter analyze`
- `dart format .`
```

Also create `DECISIONS.md` and `PROGRESS.md` if missing.

---

# 5) Step-by-step execution (one Claude Code prompt each)

## How to use these steps
For each step below:
1) Copy the “Prompt for Claude Code” block into Claude Code.
2) Let it implement exactly that step.
3) Run the acceptance checks locally.
4) Commit (recommended) with message `step-X: <title>`.

---

## STEP 1 — Bootstrap Flutter project + strict linting
**Goal:** Create a new Flutter app and baseline structure.

**Prompt for Claude Code**
```
You are working in an empty repo (or existing repo for this project).
Task:
1) Create a Flutter app named `karate_rating_app` (or use existing if already created).
2) Create folder structure under `lib/`:
   - lib/domain/
   - lib/data/
   - lib/features/
   - lib/shared/
3) Add/adjust `analysis_options.yaml` for strict linting (use recommended lints + make common rules strict).
4) Add `CLAUDE.md`, `DECISIONS.md`, `PROGRESS.md` per the template in the execution plan.
5) Update `README.md` with how to run (flutter pub get, flutter run, flutter test).

Constraints:
- Keep it minimal. No backend.
- Use Material 3 by default.
Output:
- Show a concise summary of created/changed files.
```

**Acceptance checks**
- `flutter --version`
- `flutter pub get`
- `flutter analyze` (no errors)
- `flutter test` (passes, even if 0 tests)

---

## STEP 2 — Define domain models (entities) + points representation
**Goal:** Implement core domain models with x2 integer points.

**Prompt for Claude Code**
```
Task:
1) In `lib/domain/`, create:
   - athlete.dart
   - tournament.dart
   - result.dart
   - rules.dart
2) Define immutable models:
   Athlete: id, fullName, birthDate, optional clubId, optional belt
   Tournament: id, name, date, levelCode, locationRegion, isOutsideRegion, isOtherFederation
   Result: id, athleteId, tournamentId, discipline, place (nullable), winsCount, ipponCount, participationMark, computedPointsX2 (int), computedBreakdown (Map)
3) Define enums:
   Discipline { kumite, kata, functional, marathon }
   LevelCode { NL, ML, SL, PCHK, FO, VS, MS, ES, CHM, DS, FS }
4) Define Points as int x2 and helpers:
   - toDisplay(): string with .5 where needed
   - fromDoubleHalfSafe() if useful
5) Add basic unit tests for Points helpers.

Constraints:
- No Flutter imports in domain.
- Keep files small and clear.
```

**Acceptance checks**
- `flutter test`
- `flutter analyze`

---

## STEP 3 — Implement Ruleset table (in code) + tie-break config
**Goal:** Put the scoring table into code as a single source of truth.

**Prompt for Claude Code**
```
Task:
1) In `lib/domain/rules.dart`, define Ruleset:
   - placePointsX2: Map<int,int> for 1/2/3
   - winPointsX2
   - ipponPointsX2
   - participationPointsX2
   - outsideRegionAddToAllX2
   - participationCondition: never | onlyOutsideRegion | always
   - specialType: none | DS | FS
2) Add a constant map rulesByLevelCode for all level codes using the values from our plan:
   NL, ML, SL, PCHK, FO, VS, MS, ES, CHM, DS, FS
3) Define the level order array for “other federation => one step lower”.
4) Add tie-break ordering function config (not yet used by UI) that compares rating rows.
5) Write unit tests that verify:
   - ML has ippon=0.5 (X2 = 1)
   - ML place 4.5 (X2=9)
   - NL ipponPointsX2 == 0
   - other-federation downgrade does not go below NL
```

**Acceptance checks**
- `flutter test`

---

## STEP 4 — Build the Rules Engine (compute points + breakdown)
**Goal:** A pure function that takes Tournament + Result input and outputs computed points (x2) and breakdown.

**Prompt for Claude Code**
```
Task:
1) Create `lib/domain/rules_engine.dart` with a pure function:
   computeResultPoints({
     required Tournament tournament,
     required Discipline discipline,
     int? place,
     required int winsCount,
     required int ipponCount,
     required bool participationMark,
   }) -> (pointsX2:int, breakdown:Map<String,int>, effectiveLevel:LevelCode)
2) Implement logic:
   - effective level = downgrade one step if tournament.isOtherFederation
   - Kata: only place points (ignore wins/ippon)
   - Kumite: place + wins*winPoints + ippon*ipponPoints; if effective level NL => ipponPoints = 0
   - DS: if participationMark true => 2 points (X2=4), else 0
   - FS: place points only; add optional record flags later (leave TODO in breakdown but no UI yet)
   - Outside region: add outsideRegionAddToAllX2 to total; apply participation points based on condition
3) Breakdown keys:
   place, wins, ippon, participation, outside_bonus
4) Add thorough unit tests for:
   - kumite NL ignores ippon
   - kumite ML includes ippon 0.5 each
   - outside region adds +1/+2/+3/+4 as per rules
   - FO participation always applied even if not outside
   - other federation downgrade affects rules used
```

**Acceptance checks**
- `flutter test`

---

## STEP 5 — Drift database schema (local offline storage)
**Goal:** Local DB tables and DAOs for athletes, tournaments, results.

**Prompt for Claude Code**
```
Task:
1) Add dependencies for Drift + sqlite:
   drift, drift_flutter, sqlite3_flutter_libs (and build_runner/drift_dev for generation).
2) Create `lib/data/db/app_db.dart` with Drift database.
3) Create tables:
   athletes, tournaments, results
   - Use TEXT ids (uuid strings)
   - Store birthDate and tournament date as ISO8601 text or int epoch (choose one; document in DECISIONS.md)
   - Store points as INT (x2)
   - Store breakdown as JSON text
4) Create DAO methods:
   - CRUD athletes
   - CRUD tournaments
   - insert result
   - query results by athleteId, by tournamentId, and joined for leaderboard
5) Add a simple repository layer in `lib/data/repositories/` that wraps DAOs.
6) Add a couple of integration tests using Drift in memory:
   - insert athlete + tournament + result, then fetch joins.

Constraints:
- Keep schema minimal. No migrations beyond initial.
```

**Acceptance checks**
- `dart run build_runner build --delete-conflicting-outputs`
- `flutter test`

---

## STEP 6 — Riverpod app state + repository providers
**Goal:** Basic DI wiring so features can access repositories.

**Prompt for Claude Code**
```
Task:
1) Add Riverpod dependencies (flutter_riverpod, riverpod_annotation optional).
2) Create providers:
   - appDbProvider (singleton)
   - athleteRepoProvider, tournamentRepoProvider, resultRepoProvider
3) Create a basic `App` widget with Material 3 and go_router placeholder.
4) Ensure app starts and providers are usable.

Constraints:
- Minimal UI, just a home screen placeholder.
```

**Acceptance checks**
- `flutter run` (or `flutter run -d chrome`)
- `flutter analyze`

---

## STEP 7 — Athletes feature (list + add/edit)
**Goal:** CRUD athletes with a clean minimal UI.

**Prompt for Claude Code**
```
Task:
1) Implement Athletes feature under `lib/features/athletes/`:
   - athletes_list_screen.dart
   - athlete_form_screen.dart (add/edit)
2) Use Riverpod notifiers to load and mutate via repository.
3) UI:
   - list with search by name
   - FAB to add
   - tap to edit
4) Add basic validation (name required, birthDate required).
5) Add simple widget tests for form validation (optional if time; prioritize functionality).

Constraints:
- Keep navigation simple; can use Navigator for now if go_router not yet configured.
```

**Acceptance checks**
- `flutter run`
- Create 2 athletes, edit one, restart app, confirm persistence.

---

## STEP 8 — Tournaments feature (list + add/edit)
**Goal:** CRUD tournaments, including level codes and flags.

**Prompt for Claude Code**
```
Task:
1) Implement Tournaments feature under `lib/features/tournaments/`:
   - tournaments_list_screen.dart
   - tournament_form_screen.dart
2) Fields:
   name, date, levelCode (dropdown), locationRegion (text), isOutsideRegion (switch), isOtherFederation (switch)
3) Persist to DB via repository.
4) Add basic validation (name/date/level required).

Constraints:
- Minimal UI. No extra filtering yet.
```

**Acceptance checks**
- Add tournaments for NL and ML with different flags, restart app, confirm saved.

---

## STEP 9 — Results entry (single entry first, not grid yet)
**Goal:** Implement a reliable result entry flow before building Excel-like grid.

**Prompt for Claude Code**
```
Task:
1) Implement Results feature under `lib/features/results/`:
   - results_for_tournament_screen.dart (shows tournament + list of results)
   - result_form_screen.dart (add/edit a result)
2) Result form inputs:
   athlete (autocomplete from athletes)
   discipline dropdown
   place dropdown (1/2/3 or none)
   winsCount (int)
   ipponCount (int)
   participationMark (checkbox)
3) On save:
   - call rules_engine.computeResultPoints using tournament + form data
   - store computedPointsX2 + breakdown JSON + effectiveLevel into results table
4) In list screen, show:
   athlete name, discipline, place, points (display), and small breakdown tooltip/expander

Validation rules:
- Kata: wins/ippon disabled
- Kumite: wins/ippon enabled; allow 0+
- NL: ippon disabled or counted as 0 (but store 0)
- DS: ignore place/wins/ippon and rely on participationMark
- FS: place only (ignore wins/ippon)

Constraints:
- Keep it minimal, but correct.
```

**Acceptance checks**
- Create one tournament and 3 results with different disciplines and flags, verify computed points match expectations.
- `flutter test`

---

## STEP 10 — Leaderboard (rating) with filters + tie-break
**Goal:** Compute and display rating rows (sum of computed points) with deterministic ordering.

**Prompt for Claude Code**
```
Task:
1) Implement Leaderboard feature under `lib/features/leaderboard/`:
   - leaderboard_screen.dart
2) Query DB to build rating rows:
   - group by athleteId
   - sum computedPointsX2
   - also count 1st/2nd/3rd places for tie-break
3) Filters (simple):
   - discipline: All / Kumite / Kata / FS / DS
   - date range: All time / This year / Custom (custom can be simple date pickers)
4) Sorting:
   - total points desc
   - first places desc
   - second places desc
   - athlete name asc
5) UI: table-like list with rank, name, points, medals counts.

Constraints:
- Do not recalc points; rely on stored computed values.
```

**Acceptance checks**
- Add several results to force ties, confirm stable ordering.
- Restart app, leaderboard remains same.

---

## STEP 11 — Import/Export (CSV)
**Goal:** Export rating and results to CSV; optional import scaffold.

**Prompt for Claude Code**
```
Task:
1) Add CSV export:
   - Export leaderboard (current filters applied)
   - Export tournament results for a selected tournament
2) Implement in `lib/shared/export/` with a service that returns CSV string.
3) UI:
   - Add an export button on leaderboard screen and tournament results screen.
   - On mobile: share sheet (if simple), on web: download (basic).
4) Keep dependencies minimal.

Optional:
- Add an import screen placeholder that explains expected CSV columns (no parsing yet).

Constraints:
- Do not add PDF in this step.
```

**Acceptance checks**
- Export CSV, open file, verify rows and columns are correct.

---

## STEP 12 — Excel-like “fast entry” grid (optional but valuable)
**Goal:** Add a grid UI for quick batch entry, but only after single-entry is stable.

**Prompt for Claude Code**
```
Task:
1) Add a “Fast entry” screen for a tournament:
   - a grid where each row is a result
   - columns: athlete, discipline, place, wins, ippon, participation, computed points
2) Implement minimal grid behavior:
   - add row
   - edit cells
   - validate per discipline
   - save row writes to DB using rules engine
3) Prefer a lightweight approach:
   - If using a package (pluto_grid or similar), keep configuration minimal.
   - If custom, keep it simple (ListView + row widgets).

Constraints:
- Avoid big refactors.
- If package licensing is problematic, choose custom simple implementation.
```

**Acceptance checks**
- Enter 10 rows quickly, save, see them in results list and leaderboard.

---

## STEP 13 — Polish + QA pass
**Goal:** Clean up, remove obvious UX pain, add missing tests, stabilize.

**Prompt for Claude Code**
```
Task:
1) Run a QA sweep:
   - verify all feature flows work
   - fix crashes, null handling, date formatting, input edge cases
2) Add tests:
   - rules engine: add 3 more “golden” test cases with explicit expected totals
   - repository: ensure joins and filters work
3) Add `docs/examples.md` with 5 manual examples:
   - input row -> breakdown -> total points (display)
4) Ensure `flutter analyze` clean and `flutter test` green.

Constraints:
- No new features.
- Only bug fixes, tests, docs.
```

**Acceptance checks**
- `flutter analyze`
- `flutter test`
- Manual smoke test on one target device.

---

# 6) Prompt hygiene template (use every time)
When you write a Claude Code prompt, prefer this format (short, high-signal):

```
Context:
- We are building Karate Rating App (offline-first Flutter + Drift + Riverpod).
- Step: <X> from karate_project_execution_plan_v1.md

Task:
- (bullet list of exactly what to do)

Constraints:
- Minimal changes; no extra abstractions.
- Keep business logic in lib/domain.
- Add tests where specified.

Output:
- List files changed.
- List commands to run and expected result.
```

MD