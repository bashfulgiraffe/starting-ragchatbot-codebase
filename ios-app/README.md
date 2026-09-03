# KokugoApp (iPad)

Native SwiftUI/SwiftData/PencilKit implementation of the Kumon-style Kokugo
app designed in `docs/curriculum/README.md` and `docs/architecture/README.md`.
Fully local — no backend, no cloud, single shared iPad with a teacher profile
and one or more student profiles.

**This source was written without access to Xcode or a Swift toolchain**
(this session runs in a Linux container). It has not been compiled. Treat it
as a real, complete first draft — not pseudocode — but budget time for the
usual first-build fixes (typos, an API signature drift between Swift/SDK
versions, etc.) when you open it on a Mac.

## Opening the project

You'll need a Mac with Xcode 15+ (iPadOS 17 deployment target, for SwiftData).

```bash
brew install xcodegen
cd ios-app
xcodegen generate
open KokugoApp.xcodeproj
```

`project.yml` describes the target; XcodeGen produces the `.xcodeproj` from
it deterministically, so the project file itself isn't checked in (avoids
the usual merge-conflict pain with hand-edited `.xcodeproj` files). Re-run
`xcodegen generate` any time you add/remove source files.

Run on an iPad Simulator or device. For stroke-tracing tasks, the Simulator
supports Apple Pencil input by holding Option while dragging with the mouse.

## What's implemented

- **Profile switcher**: avatar grid, PIN gate (numeric keypad), teacher
  setup and student creation flows. No teacher exists on first launch —
  the switcher prompts you to set one up.
- **Local persistence**: full SwiftData model set from the architecture
  doc, seeded on first launch from bundled JSON (`Resources/SeedContent`).
- **Worksheet rendering engine**: all six task types from the architecture
  doc (`trace_stroke`, `match`, `fill_blank`, `multiple_choice`,
  `passage_question`, `free_text`) with one dispatch view
  (`TaskContainerView`) mapping task type to SwiftUI view.
- **Stroke capture + grading**: `PencilKitCanvas` captures ink,
  `StrokeGradingService` compares it against KanjiVG-format reference paths
  on stroke count / order / direction, and produces a confidence score.
  High confidence auto-marks; below 0.85 confidence, the response is left
  unscored (`isCorrect == nil`) and the whole attempt routes to the
  teacher's queue — matching the "objective geometry vs. teacher's eye"
  split from the architecture doc.
- **Teacher flows**: roster with pending-review counts, cross-roster
  marking queue, task-by-task marking screen (including a stroke replay
  view with a scrubber), and a level-up approval screen that only advances
  a student's level on explicit teacher approval.
- **Content-pack import**: `ContentPackImportService` validates a
  checksummed JSON pack and applies it as one atomic transaction; wired to
  a Files-app picker in the teacher UI.
- **Two demo worksheets** seeded end-to-end (6A-11: か, and A-22: 目・耳・
  手・足・口 with body-part matching), enough to exercise every task type
  in the running app.

## What's stubbed or deliberately deferred

- **KanjiVG data**: only two characters (か, 目) have real (simplified,
  hand-authored placeholder) stroke path data in
  `Resources/SeedContent/kanji_reference.json`. Importing the actual
  [KanjiVG](https://kanjivg.tagaini.net/) dataset (CC BY-SA) for every
  character in levels 7A–D is a content task, not a code task — the loader
  and grading service already expect that exact path format.
- **Curriculum content**: only the two demo worksheets above are seeded.
  The full worksheet set for 7A–D (per `docs/curriculum/README.md`) needs
  authoring into the same JSON schema (`WorksheetTemplateSeed` in
  `SeedDataLoader.swift`).
- **Level-end review time benchmark**: `LevelProgressionEvaluator` flags a
  student ready to advance once they've completed every worksheet in their
  current level with average accuracy ≥ 90% (wired into `WorksheetView`'s
  submit path). It only checks accuracy, not the "target time" half of the
  threshold from the curriculum doc — attempts don't yet track a
  per-worksheet time budget to compare `submittedAt - startedAt` against.
  Accuracy-only is a reasonable v1; timing can be added once there's real
  usage data to calibrate a target time against.
- **Content-pack format**: v1 is a single checksummed JSON file, not the
  `.kokugopack` zip sketched in the architecture doc (zip needs a
  dependency; the validate/apply logic is identical once one's added).
- **Match-task drag gesture**: implemented as tap-left-then-tap-right
  rather than actual drag-and-drop — simpler to get right first, easy to
  upgrade later.
- Only one automated test file exists (`PINAuthServiceTests`), as a
  starting point — this is a scaffold, not a fully tested app.

## Project layout

```
KokugoApp/
  App/            Entry point, AppState (profile/session), RootView
  Models/         SwiftData @Model types (see docs/architecture data model)
  Persistence/    ModelContainer setup, first-launch seed loader
  Repositories/   Protocol-based data access (kept CloudKit-friendly)
  Services/       PIN hashing, stroke grading, content-pack import
  Views/
    ProfileSwitcher/   Avatar grid, PIN entry, teacher/student creation
    Student/            Worksheet flow + one view per task type
    Teacher/            Roster, marking queue, marking detail, approvals
  Resources/SeedContent/  Bundled default curriculum (JSON)
KokugoAppTests/
```
