# Kokugo Curriculum Plan (Kumon-Style) — iPad App

Original curriculum, structured to mirror the Kumon Method's pedagogy (mastery-based
leveling, small incremental steps, timed accuracy review). Content itself is
newly authored — not reproduced from Kumon's copyrighted worksheets — but the
kanji progression follows the public MEXT *kyōiku kanji* (grade-allocated kanji)
list, which is freely usable curriculum data.

## Pedagogical model

- **Mastery-based, not grade-based.** Students advance on demonstrated skill, not age.
- **Small incremental steps.** Each worksheet changes one variable at a time.
- **Repetition + timed accuracy.** Level-end review sets require an accuracy
  threshold (default 90%+) *and* a time-per-question benchmark before the
  system flags a student as "ready to advance."
- **Teacher-approved progression.** The system never auto-unlocks a level.
  Meeting the threshold puts the student in the teacher's approval queue;
  the teacher reviews recent worksheets (and, from level A+, stroke-order
  results) and confirms or holds back.
- **Self-learning first.** Instructions/examples live in the worksheet;
  the teacher's role is marking and correction, not lecturing.

## Level map (this doc details 7A–D; E+ shown for context)

| Level | Approx. age | New kanji this level | Cumulative kanji | Core focus |
|---|---|---|---|---|
| 7A | 2–3 | — | 0 | Pencil control, picture/word matching, listening |
| 6A | 3–4 | — | 0 | Hiragana part 1 (あ–そ, 15 chars) |
| 5A | 4 | — | 0 | Hiragana part 2 (remaining base + dakuten/handakuten) |
| 4A | 4–5 | — | 0 | Hiragana fluency, katakana intro (ア–ソ) |
| 3A | 5 | — | 0 | Katakana mastery, first particles (は・を) |
| 2A | 5–6 | — | 0 | Simple sentence reading, particles に・へ |
| A | 6–7 (Gr.1) | 80 | 80 | Grade-1 kanji, sentence construction, 2–3 sentence passages |
| B | 7–8 (Gr.2) | 160 | 240 | Grade-2 kanji, paragraph passages, sequencing tasks |
| C | 8–9 (Gr.3) | 200 | 440 | Grade-3 kanji, verb conjugation, main-idea questions |
| D | 9–10 (Gr.4) | 202 | 642 | Grade-4 kanji, inference/cause-effect, summary writing intro |
| E–F | 10–12 (Gr.5–6) | 384 | 1026 | Full kyōiku kanji, multi-paragraph texts, compare/contrast |
| G–H | 12–14 | jōyō expansion | — | Expository/argumentative texts, structured essays |
| I–J | 14–16 | jōyō expansion | — | Literary texts, critical reading |
| K–L | 16+ | — | — | Classical Japanese (kobun), advanced critical reading |

Detailed level content below. See `worksheet-format.md` for the shared
worksheet schema all levels use (drives the app's data model).

---

## Level 7A — Pre-literacy (target: ~20 worksheets)

No characters yet. Goal is pencil control and the concept that a mark stands
for a word.

- **Strand: Pencil control** — trace straight lines, curves, spirals, circles
  (foundational strokes that reappear in hiragana).
- **Strand: Picture–word matching** — shown 3 pictures + 1 spoken/read-aloud
  word (via TTS in-app), tap the matching picture.
- **Strand: Listening sequencing** — hear a 2-step instruction, tap items in
  the order named.

*Sample worksheet 7A-08:* Trace 5 wavy horizontal lines (left→right), then
trace 5 vertical lines (top→bottom) — matches the stroke directions used in
あ, い, う later.

No timed review at this level — completion-based only, teacher spot-checks.

## Level 6A — Hiragana Part 1 (~25 worksheets)

Introduces あ行–た行 (15 base characters): あいうえお かきくけこ さしすせそ

- Worksheets 1–3 per character: (1) trace over dotted guide with stroke-order
  arrows, (2) trace with guide fading out, (3) write unaided in a grid, plus
  matching the character to its sound (audio) and to one example word.
- Every 5th worksheet is a mixed review of characters seen so far.

*Sample worksheet 6A-11 (character か):*
1. Trace か 4 times over a numbered stroke-order guide.
2. Circle the か among a row of similar-looking characters (か, が, さ, き).
3. Write か unaided in 3 boxes.
4. Match: 🍊(orange, かき — persimmon) image → correct hiragana word from 2 choices.

## Level 5A — Hiragana Part 2 (~25 worksheets)

Introduces な行–ん (remaining base set) plus dakuten/handakuten (が, ざ, だ,
ば, ぱ etc.) and small っ/ゃゅょ combinations.

- Same 3-step trace→fade→unaided pattern per character.
- New: minimal-pair listening drills (か vs が, は vs ば vs ぱ) to reinforce
  that dakuten changes meaning.
- Level-end review: write all 46 base hiragana + 5 dakuten from audio prompt,
  timed (e.g. target ≤3 sec/character), 90% accuracy to flag for teacher review.

## Level 4A — Hiragana fluency + Katakana intro (~25 worksheets)

- **Fluency block:** short 2–3 character real words (たまご, いぬ, さかな),
  read-aloud recording compared against reference audio (self-check, not
  auto-graded).
- **Katakana intro:** ア行–ソ行 (15 characters), same trace→fade→unaided
  pattern as 6A, plus "why katakana" mini-lesson (loanwords, sound effects,
  emphasis) with 3 example words per character (e.g. コ + example コアラ).

## Level 3A — Katakana mastery + first particles (~25 worksheets)

- Complete remaining katakana (タ行–ン) + katakana dakuten/combinations
  (ファ, ティ, etc. for loanword sounds).
- **Grammar strand begins:** particles は (topic) and を (object) in
  minimal sentences: これは　ほんです。 / りんごを　たべます。
- Worksheet pattern: read sentence aloud (self-check) → fill correct
  particle in blank → construct sentence from 3 shuffled word cards.

*Sample worksheet 3A-19:*
1. わたし＿がっこうへ　いきます。 (fill: は)
2. ねこ＿さかな＿たべます。 (fill: は, を)
3. Reorder cards [を／たべます／りんご／わたしは] into a correct sentence.

## Level 2A — Simple sentence reading (~25 worksheets)

- Particles expand: に (target/location), へ (direction), で (place of action).
- Sentences grow to 6–10 characters, first micro-passages (2 linked
  sentences) with a single comprehension question (multiple choice, 2 options).
- No new kanji yet — pure hiragana/katakana reading fluency at sentence level.

*Sample worksheet 2A-14:*
> あさ、こうえんに　いきました。とりが　うたって　いました。
> Q: どこに　いきましたか？　①こうえん　②がっこう

Level-end review: 10 sentences read + comprehension Q's, timed, 90%/target-time
to flag for teacher approval into Level A.

---

## Level A — Grade-1 kanji (~30 worksheets)

Introduces all 80 Grade-1 kyōiku kanji (e.g. 一二三四五六七八九十人大小
中山川口目耳手足...), each with reading (音読み/訓読み as applicable at this
level, kun-heavy), stroke-order trace, and usage in a sentence already seen
in hiragana form.

- Pattern per kanji batch (5 kanji/worksheet): stroke trace → reading match
  → fill-in-blank sentence using the kanji → mixed review of prior kanji.
- Passages: 2–3 sentences, now mixing kanji + hiragana, 1–2 comprehension
  questions (multiple choice).
- Composition: sentence-reordering tasks graduate to writing one original
  sentence using a given kanji + particle.

*Sample worksheet A-22 (kanji 目, 耳, 手, 足, 口):*
1. Stroke-trace each kanji (numbered guide, 3 reps).
2. Match kanji → body part picture.
3. Fill blank: わたしは＿で　ほんを　よみます。(手)
4. Passage: いぬは　みみが　おおきいです。め も　おおきいです。
   Q: いぬの　どこが　おおきいですか？（２つ）

Level-end review: 80-kanji recognition/writing drill (timed) + 5 passages
with comprehension questions. 90%+ and target time → flagged for teacher
approval to Level B.

## Level B — Grade-2 kanji (~30 worksheets)

Adds 160 Grade-2 kyōiku kanji (cumulative 240): 万数分聞書話教室理科…

- Same trace/read/use pattern, now 6–8 kanji per worksheet batch.
- **New: sequencing tasks** — 4 sentences of a short passage given out of
  order, student numbers them 1–4 by logical/temporal order.
- **New grammar:** past tense (〜ました), negative (〜ません), て-form intro.
- Passages grow to 4–5 sentences; comprehension questions add "why" (理由)
  alongside "what/where."

*Sample worksheet B-18:*
> Passage (order scrambled, student sequences):
> [ ] さいごに、みんなで　しゃしんを　とりました。
> [ ] あさ、どうぶつえんに　いきました。
> [ ] きりんと　ぞうを　みました。
> [ ] おひるに　おべんとうを　たべました。
>
> Q: どうぶつえんで　なにを　みましたか？

## Level C — Grade-3 kanji (~35 worksheets)

Adds 200 Grade-3 kyōiku kanji (cumulative 440): 曲有服返平返業帳問…

- Verb conjugation strand deepens: plain/polite forms, te-form for
  requests/sequencing (〜てから、〜ている).
- Passages become multi-paragraph (2 short paragraphs), narrative and
  simple expository (e.g. "how X works" at a child's level) both appear.
- **New: main-idea questions** — "この　はなしで　いちばん　だいじな　
  ことは　なんですか？" with 3 plausible distractor options, not just factual recall.
- Composition: write a 2–3 sentence response to a prompt, not just fill-in-blank.

*Sample worksheet C-27 (excerpt):*
> Passage: たろうさんは　まいあさ　はしって　います。さいしょは　
> つかれて　すぐに　やめたく　なりました。でも、まいにち　すこしずつ
> つづけていたら、げんきに　なりました。いまは　はしることが
> だいすきです。
>
> Q1 (main idea): この　はなしが　いちばん　いいたいことは　なんですか？
> 　①たろうさんは　あさが　すき　②つづけることは　たいせつ
> 　③はしるのは　たいへん
> Q2 (composition): あなたが　つづけたいと　おもうことを　２ぶんで
> 　かきましょう。

## Level D — Grade-4 kanji (~35 worksheets)

Adds 202 Grade-4 kyōiku kanji (cumulative 642): 印英議求類散賛低末…

- Passages extend to full multi-paragraph texts (both narrative and
  expository/informational), approaching the length of a short article.
- **New: inference & cause-effect questions** — "なぜ〜と　おもいますか"
  requiring reasoning beyond the literal text.
- **New: summary writing intro** — after a passage, write a 2–3 sentence
  summary in the student's own words (this is the first free-text task a
  teacher must mark qualitatively rather than via answer-key matching).
- Vocabulary strand adds basic yojijukugo/set phrases appropriate to the
  level and simple synonym/antonym matching.

*Sample worksheet D-31 (excerpt):*
> Passage (informational, ~150 characters): [original short piece on, e.g.,
> why leaves change color in autumn, written at Gr.4 reading level]
>
> Q1 (cause-effect): はっぱの　いろが　かわるのは　なぜですか？
> Q2 (inference): この　ぶんしょうを　かいた　ひとは　なにに　
> 　きょうみが　あると　おもいますか？
> Q3 (summary, free text, teacher-marked): この　ぶんしょうを　
> 　２〜３つの　ぶんで　まとめましょう。

Level-end review: 40-kanji rotating sample + 2 full passages with mixed
question types + 1 summary task. Meets threshold → flagged for teacher
approval into Level E (kanji continues toward full 1,026 kyōiku set).

---

## Content authoring notes

- All passages/sentences above are original, written to target the stated
  reading level — none are transcribed from existing Kumon materials.
- Kanji lists follow MEXT's public kyōiku kanji grade allocation (post-2020
  revision, 1,026 total through Grade 6).
- From Level D onward, worksheets include at least one free-text response
  the auto-grader cannot fully score — this is intentional, to keep the
  teacher's marking role substantive as students advance (ties into the
  app's marking queue design).
