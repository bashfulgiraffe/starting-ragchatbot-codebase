# iPad App Architecture — Kokugo Kumon-Style App

Companion to `docs/curriculum/README.md`. Covers auth/roles, worksheet
rendering, PencilKit stroke capture + grading, the teacher marking queue,
and offline/sync.

## Stack recommendation

| Layer | Choice | Why |
|---|---|---|
| Client | Native iPadOS, Swift + SwiftUI | PencilKit only ships fully-featured natively; Apple Pencil latency matters for handwriting |
| Ink capture | PencilKit (`PKCanvasView`/`PKDrawing`) | Gives per-stroke timestamped points for free |
| Local store | SwiftData | Offline-first cache of templates + in-progress/queued attempts |
| Backend API | REST (FastAPI or Node/TS — team's call), JWT auth | Simple CRUD + a few scoring endpoints; no need for GraphQL complexity here |
| DB | Postgres | Relational fit for rosters/levels/progression |
| Blob storage | S3-compatible bucket | Raw ink JSON, audio (read-aloud self-check clips), teacher voice notes |
| Push | APNs | "Student submitted work" / "Level-up approved" notifications |

Backend is intentionally decoupled from this repo's existing RAG chatbot
stack — different product, own service.

## Roles & auth

Two distinct login flows, because the users are fundamentally different:

- **Teacher**: standard email + password (or Sign in with Apple), full
  account. A teacher owns a **roster** of student profiles — mirrors how a
  real Kumon center/instructor works, and also covers the parent-at-home
  case (parent = "teacher" role for their own kids).
- **Student**: no email. Teacher creates the student profile from their
  roster screen; student logs in on the shared/家庭 iPad via **avatar tap +
  4-digit PIN** (or QR code scan for younger kids who can't reliably type a
  PIN). This keeps it COPPA-friendly — no student PII beyond a first name
  and avatar — and fast enough for a 4-year-old to self-serve.
- Device can hold multiple student profiles (Netflix-style profile
  switcher) since one iPad is often shared by siblings or a classroom station.

**Session scope**: student session = read/write only their own attempts.
Teacher session = read all students in their roster, write to marking
records and progression approvals. No student ever sees another student's
data or the teacher's marking view.

## Data model (core entities)

```
User            (id, role[teacher|student], name, credential)
TeacherProfile  (user_id, roster: [StudentProfile])
StudentProfile  (id, teacher_id, name, avatar, pin_hash, current_level_id)
Level           (id, code[7A..L], sequence_order)
WorksheetTemplate
  (id, level_id, sequence_in_level, task[] — JSON schema, see below)
WorksheetAttempt
  (id, student_id, template_id, started_at, submitted_at,
   task_responses[], auto_score, status[in_progress|pending_review|
   needs_teacher|approved|returned])
StrokeCapture
  (attempt_id, task_id, raw_ink[PKDrawing serialized],
   auto_grade{stroke_count_match, order_match, direction_deviations, confidence})
MarkingRecord
  (attempt_id, teacher_id, marked_at, per_task_verdict[], note, voice_note_url)
ProgressionEvent
  (student_id, from_level, to_level, system_flagged_at,
   approved_by, approved_at, held_back_note)
KanjiReference
  (character, stroke_paths[from KanjiVG], grade, readings, example_words)
```

`WorksheetAttempt` and `StrokeCapture` are **append-only** — never mutated
after submission, only ever superseded by a new attempt. That's what makes
offline sync tractable (see below).

## Worksheet rendering

Templates are JSON, fetched from the backend and cached locally, so new
worksheets ship without an App Store update. Each task has a `type`; the
client maps type → SwiftUI view:

| Task type | Renders as | Input |
|---|---|---|
| `trace_stroke` | Reference kanji/kana with numbered stroke-order guide, guide opacity fades over reps | PencilKit canvas |
| `match` | Drag-drop or tap-pair grid | Touch |
| `fill_blank` | Sentence with blank + word bank / kana keyboard | Touch/keyboard |
| `multiple_choice` | Options list under prompt | Touch |
| `passage_question` | Scrollable passage pane + question panel | Touch/keyboard |
| `free_text` | Kana/kanji keyboard **or** PencilKit input (student's choice from level D+) | Keyboard or ink |

Same rendering engine serves 7A through the highest level — only the task
mix per template changes, per the curriculum doc.

## Stroke capture → auto-grading pipeline

1. Capture: `PKDrawing` gives ordered strokes, each an array of
   timestamped points.
2. Normalize: scale/translate student ink into the reference character's
   bounding box.
3. Compare against **KanjiVG** reference stroke data (CC BY-SA, public) on:
   - stroke count match
   - stroke order (sequence correspondence)
   - per-stroke start-point proximity (tolerance radius)
   - per-stroke direction vector (angle tolerance)
   - overall shape via simple DTW distance to the reference polyline
4. Produce a confidence score:
   - **High confidence pass/fail** → auto-marked, no teacher action needed
     unless they choose to spot-check.
   - **Borderline** → routed to the marking queue with a replay view
     (reference stroke animation overlaid on the student's ink, scrubber
     to step stroke-by-stroke).
5. Raw ink is always retained — teacher can override any auto-grade, and
   it's the dataset you'd need if you ever train a proper shape-quality
   model later.

This matches what we scoped last turn: objective geometry handles
order/direction/count automatically; the teacher's eye handles quality.

## Teacher marking queue

- **Roster view**: each student as a card — pending-review count,
  ready-to-advance flag, last-active date.
- **Queue**: cross-roster list of items needing a human — free-text
  responses (always queued), borderline stroke captures, and anything the
  teacher has opted to review 100% of for a given student.
- **Marking screen**, task by task:
  - Objective tasks (multiple-choice, fill-blank, match): auto-grade shown,
    one-tap accept/override.
  - Stroke tasks: replay animation + accept/adjust.
  - Free-text: shows handwritten or typed response; teacher marks
    correct/needs-work, can leave a text or recorded voice note.
- **Level-up approval card**: appears once a student's level-end review
  meets threshold. Shows accuracy/time trend for that level. Teacher taps
  **Approve** (writes a `ProgressionEvent`, unlocks next level) or **Hold
  back** with a note, which assigns a supplemental review set instead of
  advancing.

## Offline & sync

- **Templates**: fetched and cached on-device; app prefetches the next 2–3
  worksheets in the student's current level so a lost connection mid-session
  doesn't block work.
- **Attempts**: local SwiftData store is the source of truth while
  in-progress. On submit, the attempt is queued locally and pushed on next
  connectivity (background `URLSession` upload task); student sees
  "submitted" immediately regardless of network state — this matters a lot
  for take-home practice, which is most of Kumon's actual usage pattern.
- **Conflict handling**: since attempts are append-only, there's no merge
  conflict to resolve. If a student somehow attempts the same worksheet
  offline and online, both attempts sync and both are visible to the
  teacher — no data loss, no silent overwrite.
- **Teacher device**: assumed mostly online (center/home wifi); marking
  actions sync immediately with the same local-queue fallback for spotty
  connections.
- **Notifications**: APNs push to teacher ("3 new submissions from Yuki")
  and to student/parent ("Level B approved!") — not required for
  correctness, just UX polish, so it can slip to a later milestone.

## Open decisions

1. **One app, two modes** (student/teacher switch on the same device) vs.
   **two separate apps** (a lighter teacher app usable on iPhone too, for
   marking on the go)? Single app is simpler to build first; separate
   teacher app is nicer for a real multi-student center.
2. **Single-family/single-teacher** scope for v1, or **multi-teacher
   center** (would need a center/org entity above TeacherProfile, plus
   admin/billing concerns)?
3. Backend language — reuse Python (FastAPI, consistent with this repo's
   existing stack) or something else? No strong technical reason either
   way at this scale.
