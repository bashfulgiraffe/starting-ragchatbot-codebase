# iPad App Architecture — Kokugo Kumon-Style App

Companion to `docs/curriculum/README.md`. Covers auth/roles, worksheet
rendering, PencilKit stroke capture + grading, the teacher marking queue,
and local persistence.

**Fully local, no cloud backend.** Per decision below, this is a single
shared iPad: teacher and student are two profiles on the *same device*, all
data lives on-device. No AWS, no server of any kind, no network dependency
for the app to function. This also resolves the "one app vs. two" and
"backend language" questions from the last round — there's no backend, so
they're moot.

## Stack recommendation

| Layer | Choice | Why |
|---|---|---|
| Client | Native iPadOS, Swift + SwiftUI | PencilKit only ships fully-featured natively; Apple Pencil latency matters for handwriting |
| Ink capture | PencilKit (`PKCanvasView`/`PKDrawing`) | Gives per-stroke timestamped points for free |
| Persistence | SwiftData (on-device only, no CloudKit mirroring) | Single local store for every entity — profiles, templates, attempts, marking records |
| Blob storage | App's local `Application Support` directory | Raw ink (`PKDrawing.dataRepresentation()`), read-aloud audio clips, teacher voice notes — plain files on disk, referenced by path from SwiftData |
| Content | Bundled in the app (JSON + KanjiVG assets) | Worksheet templates and kanji reference data ship inside the app bundle — no content server to host or call |
| Notifications | Local notifications (`UNUserNotificationCenter`) | "Ready to mark" / "Level approved" reminders scheduled entirely on-device — no APNs, no push server |

Nothing in this stack talks to the network. The app works the same with
Wi-Fi off permanently.

## Roles & auth

Both roles are **local profiles on the same device** — there's no account
server to authenticate against, so "auth" here just means gating who can
see what on a shared iPad:

- **Teacher profile**: set up once during onboarding (name + a PIN, longer
  than the student one, e.g. 6 digits). Owns the roster of student profiles
  created locally on this device.
- **Student profile(s)**: teacher creates each one from the roster screen
  (name, avatar, starting level). Student logs in via **avatar tap + 4-digit
  PIN** or a simpler tap-only pattern for pre-readers. No email, no PII
  beyond a first name and avatar — everything stays on the device, nothing
  to be COPPA-cautious about sending anywhere because nothing is sent.
- Netflix-style profile switcher on launch: pick avatar → (PIN if set) →
  in.

**Access scope, enforced in the app's local session state**: student mode
= read/write only that student's own attempts, no visibility into other
profiles or the teacher's marking view. Switching into teacher mode
requires the teacher PIN, every time.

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

Templates are JSON, bundled inside the app (plus an optional local
**import** path — see below). Each task has a `type`; the client maps type
→ SwiftUI view:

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

**Content updates without an App Store release**: since there's no content
server, ship a lightweight "content pack" format (a signed/checksummed
`.json` bundle) that a teacher can load via the Files app or AirDrop —
useful for pushing new levels or fixing a worksheet without waiting on
App Store review. New app versions still carry the full bundled default.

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

## Local persistence & backup

There's no sync problem to solve — everything lives in one SwiftData store
on one device, so "submit" is just a local write, instant, always
available, no network state to reason about.

What replaces the old sync section:

- **Data safety**: app data is included in the device's normal iCloud
  device backup / Finder backup (that's Apple's OS-level backup, not
  something this app builds or depends on at runtime — the app itself never
  calls out to iCloud). If the device is lost or reset, restoring from that
  backup restores the app's data.
- **Manual export/backup**: worth adding an in-app "Export backup" action
  that writes an encrypted archive (SwiftData store + local ink/audio
  files) to the Files app, so a teacher can move data to a replacement
  device deliberately, without relying on the OS backup. Pure local file
  I/O — no server involved. (Flagged as an open decision below — is this
  needed for v1?)
- **Storage growth**: raw ink + audio accumulate over years of use.
  Straightforward mitigation: keep raw ink only for the current + prior
  level (older levels keep the auto-grade result and a lightweight
  thumbnail, not the full stroke replay data) — tune the retention window
  once real usage data exists.
- **Notifications**: local notifications only (`UNUserNotificationCenter`),
  scheduled on-device — e.g. remind the teacher profile there's unmarked
  work next time they open the app, no push infrastructure needed since
  there's no server to originate a push from.

## Open decisions

1. **Backup/export feature for v1?** Given everything is local to one
   device, losing or replacing the iPad without a prior OS-level backup
   means losing all history. Worth building manual export now, or is that
   acceptable to defer?
2. **Content-pack import mechanism**: is loading new/updated worksheets via
   a Files-app-imported JSON bundle sufficient, or do you want a simpler
   path (e.g. just ship everything in App Store updates and skip the
   import feature entirely for v1)?
3. If a second device (another iPad, or the teacher's iPhone) ever enters
   the picture later, the clean local-only path is Apple's own **CloudKit
   private/shared database** (still no AWS, but it is Apple's cloud) rather
   than building custom peer-to-peer sync — worth noting now even though
   v1 doesn't need it, since it affects how cleanly the data layer should
   be abstracted from day one.
