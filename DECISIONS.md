# Decisions Log

## D001 — Points stored as integer x2
**Date:** 2026-02-14
**Decision:** All point values stored as integers multiplied by 2 (e.g., 4.5 → 9).
**Reason:** Avoids floating-point rounding bugs. Display = value / 2.

## D002 — Flutter SDK path
**Date:** 2026-02-14
**Decision:** Flutter SDK located at `D:\cody\Flutter\flutter\` (v3.35.6).
**Reason:** No FVM configured; using system Flutter directly.

## D003 — Step 1 uses mock repository (no Drift yet)
**Date:** 2026-02-14
**Decision:** Athletes data stored in-memory via MockAthletesRepository. Drift DB deferred to later step.
**Reason:** Establishes working vertical (routing + state + UI) before adding persistence complexity.
