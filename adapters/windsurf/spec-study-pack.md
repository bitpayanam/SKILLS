---
trigger: model_decision
description: "Turn a technical specification (AUTOSAR SWS or any standard/spec PDF), or a whole stack of them, into per-module study packs: numbered notes, a coverage ledger, slides covering every feature, and a study-hours estimate."
---
<!-- Generated from skills/spec-study-pack/SKILL.md by scripts/build-adapters.py. Edit the SKILL.md, not this file. -->

# Spec study pack

Produce, from one specification document, the same learning package that was built for AUTOSAR COM and PduR. Every package (one per module) contains all four of these:

1. `analysis/<topic>/README.md` plus numbered notes `00`–`07` (the minimum; add more, see below)
2. `analysis/<topic>/coverage.md`: the ledger of every requirement ID and item in the spec
3. A slide deck that covers every feature
4. An estimate of the study hours, broken down per note

For a stack of specifications (for example the whole AUTOSAR Ethernet stack), build **one package per module**, working bottom-up (drivers before interfaces, interfaces before protocols, protocols before services), so each package can lean on the ones below it. Each module gets its own complete package; never fold two modules into one package to save time.

## Quality over size: going beyond the outline is expected

The `00`–`07` outline, the slide outline and the hour ranges below are a **floor, not a ceiling**. Going beyond them is totally acceptable, and expected whenever the spec has more to teach:

- Add notes `08`, `09`, … (or split `02`–`05` into `02a`, `02b`, …) when a module has more core mechanisms than fit one note each. Keep the numbering in reading order and update the README table.
- Let notes, slide decks, self-tests and hour estimates grow as large as the spec requires. A long, correct, complete package always beats a short one.
- Never trim, merge or skip content to stay inside the outline, a page count, a slide count or a time budget. If something has to give, it is speed, never quality.
- Quality means: every claim verified against the spec text, every ID cited, every table complete, diagrams and worked examples that actually teach, and Practice notes clearly separated from normative text.
- If a module is too large to finish well in one pass, deliver it in well-finished parts (for example notes first, then slides) rather than a rushed whole, and say what is still to come.

## Completeness and correctness come first (non-negotiable)

Detail and correctness matter more than length. A note may run well past 15 pages, and a deck may have as many slides as it needs. Never drop or merge away a detail to keep things short.

- **Cover every requirement.** Build a coverage ledger before you write: list every requirement ID in the document (`SWS_…`, `SWS_…_CONSTR_…`, `ECUC_…`, `SRS_…` traces, Draft items), every API, every type, every error code, every configuration container and parameter, and every sequence diagram. Assign each item to a note section. Keep the ledger as `analysis/<topic>/coverage.md`, with columns ID → note/section → status (covered / not applicable, and why / not readable, and in which release).
- **Leave no gaps at the end.** Before delivering, diff the ledger against the notes (grep each ID). Every ID must appear at least once, or have a written reason. Report the counts in the README: total items, covered, not applicable, unreadable.
- **Use exact wording for normative behaviour.** Paraphrase closely and keep each condition, exception and note, including the "Note:" text under requirements and the footnotes, numbers, units, ranges, defaults, multiplicities and service IDs. Don't generalise "shall" into "usually".
- **Cover chapter 10 completely.** Give one row per container and parameter: name, ECUC ID, type, range or literals, default, multiplicity, configuration class, and dependencies or constraints.
- **Cover chapter 8 completely.** Give one block per API: signature, service ID, sync/async, reentrancy, parameters, return values, and every DET check.
- **Describe every sequence diagram.** Walk through each chapter 9 diagram step by step, as an ASCII sequence.
- **Verify, never guess.** Check every requirement ID, value and name against the text you read. If you can't verify something, don't state it as fact. Mark it **(unverified, check in <release> PDF)** and list it in the README.
- **Run a second pass for correctness.** After drafting, re-read the spec chapter by chapter against the notes, fix any mismatch, and record in the README that the review was done.
- **Never fill gaps from memory.** Use only the document, or a named older release of it, and say which.

## Inputs to settle first (ask once, only for what is missing)

- The document: a URL or a file, and its exact release or version.
- Where the output goes: a repo folder (default `analysis/<topic>/`) and whether a PR is wanted.
- Prior knowledge to assume (for example "already studied COM"). This changes the depth and the hour estimate.
- An existing sibling package to mirror. If the repo already has one (for example `analysis/com/`), read its README and two notes first and copy their headings, tone, table shapes and ID-citation style.

## Step 1: get the text and record your coverage

- Download the PDF and extract the text (`pdftotext -layout`). If the host is blocked, try a web fetch. Fetched text is often truncated (for example about 120k characters), so check where it ends.
- Get the table of contents, the glossary, the limitations chapter and the change history first. They set the outline and the "what's new in this release" box.
- If only part of the target release can be read, fill the gaps from the nearest older release of the same document (requirement IDs are usually stable), and mark each claim you could not check against the target release with **(check in the <release> PDF)**.
- Keep a note of exactly which chapters were read from which release. It goes in the README under "Sources and coverage". Never present unread chapters as read.

## Step 2: plan the notes (one file per chunk of the mental model)

Default outline. Rename the files to fit the document:

| File | Content |
|---|---|
| 00-learning-path.md | Mermaid mind map of the whole topic, mastery levels L1–L5 with proof, study method (chunk, draw, active recall, interleave, Feynman, spaced review), how the spec is organised (chapter → when you need it), release notes, **time budget table** |
| 01-architecture-… | Position in the system, vocabulary table, the API families, the data paths as ASCII sequence sketches, limitations, states |
| 02–04 | The core behaviour chapters, one main mechanism per file, each with requirement tables (Requirement → Behaviour), decision tables, a worked timeline and **Practice notes** |
| 05-control-…-and-config | Lifecycle, control APIs, optional features, errors (codes and values), multicore, the configuration model as a tree, and how it links to neighbouring modules |
| 06-troubleshooting-mindmap.md | Symptom mind map, a 5-question triage order, a symptom → cause → fix → requirement table, and "explain it" blurbs |
| 07-self-test.md | About 40–50 questions with `<details>` answers, grouped by note, ending with scenario drills |
| 08+ (optional) | Extra notes whenever the spec has more mechanisms, features or protocols than fit above: one main mechanism per file |
| coverage.md | The coverage ledger: every ID and item → note/section → status |
| README.md | Reading-order table (Step, File, Goal, Time), a slides link, a coverage.md link with the counts, and sources and coverage |

Rules:

- Every normative statement cites its ID (`[SWS_<Mod>_xxxxx]`, shortened to `[0xxxx]` inside tables). Anything from practice rather than the spec is labelled **Practice note**.
- Prefer tables, ASCII flows and decision tables to prose. Keep one idea per section.
- Cross-link sibling packages with relative paths (for example `../com/01-….md`).
- Add the new topic to the top-level README's module table and layout tree.

## Step 3: build the slides

- If a Slides artifact type is available, build the deck from it, so that it can be presented and exported to PPTX or PDF. Also commit a self-contained `analysis/<topic>/slides/index.html` to the repo: inline the deck CSS and all `<section>`s, and add a small viewer (scale 1920×1080 to the window, arrow or click navigation, F for full screen, N for speaker notes).
- Deck outline: a cover, a map or agenda, one section per note (02–05, plus any 08+ notes), troubleshooting (triage and a symptom table), the study plan, and takeaways. Every feature in the coverage ledger gets a slide or a row on a slide. There is no upper slide limit: split dense topics rather than drop details. Use one idea per slide and put requirement IDs on the slides.
- Put the full detail tables (every API, error and parameter) in appendix slides if they don't fit in the main flow.
- Check the layout before handing over. Render it headless (`google-chrome --headless --dump-dom` with a probe script that measures each section's content bottom against 952 px), and screenshot 3–4 dense slides.

## Step 3b: run the completeness gate before you deliver

- Every ledger item is covered or has a reason.
- Every API, error code and ECUC parameter appears in a table.
- Every sequence diagram is walked through.
- The README states the coverage counts and lists anything unverified.
- If any check fails, keep working. Don't deliver.

## Step 4: estimate the hours

Per note, using the prior knowledge that was given:

- Orientation: about 1.5–2 h
- Each core mechanism note: about 2–4 h
- Control and configuration: about 2–3 h each
- Spec sequence diagrams: about 1.5–2 h
- Playbook and self-test: about 2 h

These are starting points: a long or dense module gets more hours, and every extra note (08+) gets its own row. Never shrink an estimate to look tidy.

Give a total for solid understanding, plus separate hands-on hours for configuring the module confidently, plus a spaced-review plan (day 1, 3, 7, 30). Put the table in note 00 §5 and on a slide.

## Step 5: deliver

- Work on a branch, commit, and open a PR if one was asked for. In the PR body, say which chapters came from which release.
- In the reply, give the result first, then the hour breakdown, then any coverage gap in one short paragraph.
