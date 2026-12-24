---
name: "spec-study-pack"
description: "Turn a technical specification (AUTOSAR SWS or any standard/spec PDF), or a whole stack of them, into per-module study packs: numbered notes, a coverage ledger, slides, generated reference tables, a configuration knowledge base, and a study-hours estimate."
license: MIT
compatibility: "Tested with Claude Opus in Claude Code and claude.ai; other agents and models are untested. Needs a shell with pdftotext (Poppler), Python 3 and git; without a shell the user converts the PDF to text and attaches it (Step 0)."
metadata:
  version: "16"
  status: "new"
  stage: "Learn"
  area: "Automotive; Learning"
  input: "Spec PDF or its address; The exact release; What you already know"
  output: "Numbered notes 00–07+; Coverage ledger; Slides, HTML and PowerPoint, with speaker notes; Reference tables A1–A3; Configuration knowledge base; Foundations and hands-on labs; Study-hours estimate"
  example: "/spec-study-pack Make a study pack (notes, slides, study hours) for the R25-11 CanIf SWS"
---

# Spec study pack

Produce, from one specification document, a complete learning package for that module. Every package (one per module) contains all of these:

1. `analysis/<topic>/README.md` plus numbered notes `00`–`07` (the minimum; add more, see below)
2. `analysis/<topic>/coverage.md`: the ledger of every requirement ID and item in the spec
3. A slide deck that covers every feature
4. An estimate of the study hours, broken down per note
5. Generated reference appendices `A1` (every API), `A2` (every type), `A3` (every configuration container and parameter)
6. When the spec has a configuration chapter: a configuration-automation knowledge base `kb/<topic>/` (Step 3a)
7. An editable PowerPoint deck `analysis/<topic>/slides/<topic>-<release>.pptx` with presenter notes on every slide (Step 3)
8. A beginner-to-expert layer: reading tracks, an *In plain words* box per note, start-here slides and training-style speaker notes (Step 2b)
9. A path from theory to practice: a foundations note `00a` and slides part 0 where the spec builds on outside standards, and a hands-on labs note with slides part "Practice" (Step 2c)

For a stack of specifications (for example the whole AUTOSAR Ethernet stack), build **one package per module**, working bottom-up (drivers before interfaces, interfaces before protocols, protocols before services), so each package can lean on the ones below it. Each module gets its own complete package; never fold two modules into one package to save time.

## Quality over size: going beyond the outline is expected

The `00`–`07` outline, the slide outline and the hour ranges below are a **floor, not a ceiling**. Going beyond them is totally acceptable, and expected whenever the spec has more to teach:

- Add notes `08`, `09`, … (or split `02`–`05` into `02a`, `02b`, …) when a module has more core mechanisms than fit one note each. Keep the numbering in reading order and update the README table.
- Let notes, slide decks, self-tests and hour estimates grow as large as the spec requires. A long, correct, complete package always beats a short one.
- Never trim, merge or skip content to stay inside the outline, a page count, a slide count or a time budget. If something has to give, it is speed, never quality.
- Quality means: every claim verified against the spec text, every ID cited, every table complete, diagrams and worked examples that actually teach, and Practice notes clearly separated from normative text.
- If a module is too large to finish well in one pass, deliver it in well-finished parts (for example notes first, then slides) rather than a rushed whole, and say what is still to come.

## Keep token use low (never at the cost of quality)

Spend tokens on reading the spec and writing the pack, not on overhead. None of these rules may cost coverage or correctness.

- **Read the spec once, at the right size.** Extract and flatten the text, then read it in a few large ranges (whole chapters), not in many small slices; write what you learn into `<spec dir>/reading-notes.md` (facts, IDs, oddities) so later steps and resumed sessions read the notes, not the PDF again. Let the parsers carry the big tables; read their summaries, not their JSON.
- **Print summaries, not dumps.** Shell commands print counts, the first lines, or only the mismatches (`| head`, `wc -l`, a `diff` of what changed); never print a whole JSON file, ledger or deck into the conversation.
- **Write each file in one pass; check it with targeted reviews, not a blind re-read.** Plan a note's sections before writing it and edit with small targeted replacements. Re-reading a whole file only to confirm the write happened costs tokens and catches little, because the author sees what it meant to write. What keeps quality is checking against the **spec**, not against the draft: the mechanical checks (every cited ID, ECUC name and API exists in the parsed definitions; the coverage ledger; generators reproduce their output; slide cite check), `grep` for known risks (invented names, unverifiable values, "left/right"), the second correctness pass that re-reads the spec chapter by chapter against the notes, and the viewer check of every slide. Do re-read a file, or the part of it, whenever a check points at it or before a fix.
- **Generate, don't type.** Tables of APIs, types, parameters, ledgers, containers and reference appendices come from scripts; decks come from a deck module with builders; the Claude doc is imported from `.docx`. Copy the previous module's generator, deck module and KB as templates and change only what differs.
- **Batch.** Independent tool calls go in one message; uploads and publishes go in a few large batches; look-checks use contact sheets (six slides per image) and re-check only the slides that changed.
- **Resume from files, not from memory.** Keep `PROGRESS.md` current (step, line numbers of chapters, commands to re-create the work), so a new session or a scheduled resume starts from it with a few reads.
- **Do the work yourself.** Don't hand steps to subagents (each one re-reads the context), don't re-run a passing check without a change, and don't re-render the PPTX or republish the artifact until the content is final.
- **One module per session or slot** when the user schedules work in slots: finish it through the gate and stop, rather than starting the next module and leaving two half-done.

## Completeness and correctness come first (non-negotiable)

Detail and correctness matter more than length. A note may run well past 15 pages, and a deck may have as many slides as it needs. Never drop or merge away a detail to keep things short.

- **Cover every requirement.** Build a coverage ledger before you write: list every requirement ID in the document (`SWS_…`, `SWS_…_CONSTR_…`, `ECUC_…`, `SRS_…` traces, Draft items), every API, every type, every error code, every configuration container and parameter, and every sequence diagram. Assign each item to a note section. Keep the ledger as `analysis/<topic>/coverage.md`, with columns ID → note/section → status (covered / not applicable, and why / not readable, and in which release).
- **Leave no gaps at the end.** Before delivering, diff the ledger against the notes (grep each ID). Every ID must appear at least once, or have a written reason. Report the counts in the README: total items, covered, not applicable, unreadable.
- **Coverage counts in the study notes, not only in A1–A3.** After the ledger run, list items whose only locations are A-files and close them in the notes: the generated container index (`container_index.py`) in the configuration note names every ECUC definition; basic and imported types go in the errors/types note; API switches go next to their API. Target: 0 items covered only by the references.
- **Citations that count.** Cite `[xxxxx]` or the full ID. A bare backticked number (`` `00162` ``) is not counted, and a range `[A]`–`[B]` does not cover the IDs in between: spell them out. Use full IDs for other modules' requirements. Never invent literal meanings, ISO or RFC timing values or byte orders; if the document does not give them, label them **Practice note** or leave them out.
- **Use exact wording for normative behaviour.** Paraphrase closely and keep each condition, exception and note, including the "Note:" text under requirements and the footnotes, numbers, units, ranges, defaults, multiplicities and service IDs. Don't generalise "shall" into "usually".
- **Cover chapter 10 completely.** Give one row per container and parameter: name, ECUC ID, type, range or literals, default, multiplicity, configuration class, and dependencies or constraints.
- **Cover chapter 8 completely.** Give one block per API: signature, service ID, sync/async, reentrancy, parameters, return values, and every DET check.
- **Describe every sequence diagram.** Walk through each chapter 9 diagram step by step, as an ASCII sequence. Some specs have none (e.g. the Eth driver's chapter 9 only points to EthIf): then say so in the README and draw your own sequences from the requirements, labelled as such.
- **When the spec contradicts itself, follow the requirements.** Examples, figure captions and error tables are sometimes wrong (swapped names, typos in error codes, errors used but never listed). Record each one as a *spec oddity* in the note and the README; never silently "fix" or copy it.
- **Verify, never guess.** Check every requirement ID, value and name against the text you read. If you can't verify something, don't state it as fact. Mark it **(unverified, check in <release> PDF)** and list it in the README.
- **Run a second pass for correctness.** After drafting, re-read the spec chapter by chapter against the notes, fix any mismatch, and record in the README that the review was done. Also run a mechanical check: every requirement ID, ECUC parameter name and API name cited in the notes must exist in the parsed definitions (only deliberately cited *deleted* IDs and numeric values may remain).
- **Practice notes are not memory dumps.** A Practice note gives integration experience or an interpretation, clearly labelled; it never states a parameter name, API or behaviour of another module as fact unless it was read. Remove such claims or mark them unverified.
- **Never fill gaps from memory.** Use only the document, or a named older release of it, and say which.
- **Names of other modules come from their own SWS.** Fetch that SWS and check every mode, state, enum literal, callback and container that a note, rule, example or recipe borrows, before the pack is merged. Take the **path** of a borrowed container from the neighbour's own definitions of the same release too, not only its name: the Dcm pack put `DemPidClass` below `DemGeneralOBD`, but in R25-11 it lies below `DemConfigSet`. When a neighbour gets its own pack, check every reference, stub and example of the earlier packs against its new definitions, and correct them in the same delivery. A name built by analogy looks right and is wrong (`LINSM_BSWM_FULL_COM` was invented; LinSM defines `LINSM_FULL_COM`). Some modules have no SWS of their own (LinTp is in the LIN Interface SWS). When two SWS documents disagree on a name, record a spec oddity and use the name of the module that defines it.

## Teach every level, from beginner to expert

The goal is that a newcomer who works through the package alone reaches expert level: **theory first, then the spec, then practice, then configuration ownership**. Make the five levels explicit in note 00 and on a start-here slide:

| Level | The reader can… | Material |
|---|---|---|
| 1 · Theory | explain the concepts the spec assumes | primer, `00a` foundations note, slides part 0 |
| 2 · Spec view | say what the spec requires and why, with IDs | notes 01–NN, self-test |
| 3 · Practice | predict and read real traces and behaviour | labs note, slides "Practice" |
| 4 · Configuration | configure, validate and justify every parameter | configuration note, A3, `kb/<topic>`, demo stops, break-and-fix lab |
| 5 · Expert | size it, review a vendor release, argue with the spec | sizing, review checklist, spec oddities, coverage |

Depth stays; add layers on top of it:

- **Primer** (once per stack, e.g. `analysis/ethernet-primer.md`): the field's basics in plain words with pictures/analogies, a table of the stack's modules and packs, how to read the spec format, and a glossary. General background only; normative claims stay in the notes with their IDs.
- **Tracks** in note 00 §0: a table Beginner / Practitioner / Expert → who, what to read, what to skip on the first pass, hours.
- **In plain words** box (2–4 sentences, an image or analogy, no IDs) at the top of every note.
- **Slides**: two start-here slides after the map ("in plain words" with an analogy; "your path" through the five levels) and speaker notes on **every** slide in the training format below. Notes follow the same verification rules as the notes: nothing unverified, practice labelled.
  - `KEY MESSAGE:` the point of the slide in one line
  - `TALK TRACK:` what to say, 4–8 sentences: the plain picture or analogy for newcomers first, then the detail an expert checks (IDs, parameters, pitfalls, oddities). A one-line note is not a talk track.
  - `DEMO IN TOOL:` only where something can be shown live: the configuration tool, a `kb` command, a Wireshark filter, a debugger view. Aim for a demo on every configuration, data-path and practice slide.
  - `NEXT:` the title of the following slide, generated by `augment_deck.py`, never hand-written

## Step 2c: foundations and labs (theory before the spec, practice after it)

- **Foundations** (`00a-<topic>-foundations.md` + slides part 0): when the spec builds on outside standards (RFCs, IEEE, ISO, a PRS), explain them in the depth a newcomer needs (headers, state machines, timers, worked numbers) and map each concept to the parameter or requirement that implements it. Mark this material **Background (RFC …)** and keep it to what those standards say; never contradict the spec. End with a self-test.
- **Labs** (`NN-hands-on-labs.md` + slides part "Practice"): a set-up table (no-hardware level with the KB; bench level), a configuration walkthrough of about six demo stops, 4–6 labs (goal, filter or tool view, steps with the result to **predict before running**, the requirement behind each step, check-yourself questions with answers), a filter or tool cheat sheet, sizing, and a vendor-release review checklist with IDs. One lab is always break-and-fix on the KB's broken example. Tool-specific or measured values are **Practice notes**.
- Add both notes to the README table, the track table (via `levels.json`) and the hour estimate.

## Step 0: check what this environment can do (before anything else)

Tested with Claude Opus in Claude Code and claude.ai. Other agents and models (GitHub Copilot, OpenAI Codex, Gemini CLI, Cursor, Windsurf) can load this skill but have not been tested with it: when you run elsewhere, say so to the user and follow this step to the letter.

- Build the pack from the spec's **extracted text**, never from what a model sees when it reads a PDF itself: that view can skip pages, tables and figures without saying so, and not every model reads PDFs at all.
- Check, and report everything that is missing in one message:
  - a shell you can run commands in;
  - `pdftotext -v` (Poppler). If it is missing, ask the user to install it: Debian/Ubuntu `sudo apt install poppler-utils`, Fedora `sudo dnf install poppler-utils`, macOS `brew install poppler`, Windows `conda install -c conda-forge poppler` or a Poppler build with its `bin` folder added to `PATH`;
  - `python3` (for `tools/spec/`) and `git` (for delivery).
- Route through Word and pandoc (no Poppler or Python needed): pandoc cannot read a PDF itself, so first open the PDF in Microsoft Word (or Google Docs) and save it as `.docx`, then `pandoc spec.docx -t gfm --wrap=none -o spec.md`. The PDF-to-Word step can break tables, merge columns and split requirement IDs across lines: count the requirement IDs in the Markdown against `pdftotext` output or the PDF's own search before you trust it, and use it as the reading copy. The ledger and the `tools/spec/` generators still need `pdftotext -layout`.
- When the user wants the spec as Markdown, with headings and tables kept, as a reading copy: `pip install pymupdf4llm`, then `python3 -c "import pathlib, pymupdf4llm; pathlib.Path('spec.md').write_text(pymupdf4llm.to_markdown('spec.pdf'))"`. Its licence is AGPL-3.0: fine for the user's own study material; check it before building it into a product. Still run `pdftotext -layout` for `tools/spec/`, whose parsers expect that layout.
- A scanned PDF (pdftotext returns empty or garbled pages) needs OCR first: pymupdf4llm runs OCR when Tesseract is installed. Mark every claim taken from OCR text **(from OCR, check in the PDF)**.
- No shell at all (a chat without code execution, an IDE agent without a terminal): do not build from the model's own view of the PDF. Ask the user to make the text on their computer (`pdftotext -layout`, pymupdf4llm, or Word then pandoc as above) and attach the `.txt` or `.md` (split by chapter if it is large), and list in the README which checks (`tools/spec/`, coverage, completeness gate) could not run.
- Record in the pack's README which agent and model built it, and which tool and version extracted the text.

## Inputs to settle first (ask once, only for what is missing)

- The document: a URL or a file, and its exact release or version.
- Where the output goes: a repo folder (default `analysis/<topic>/`) and whether a PR is wanted.
- Prior knowledge to assume (for example "already studied the modules below this one"). This changes the depth and the hour estimate.
- An existing sibling package to mirror. If the repo already has one (for example `analysis/<sibling>/`), read its README and two notes first and copy their headings, tone, table shapes and ID-citation style.

## Step 1: get the text and record your coverage

- Test the download host first (`curl -sS -o /dev/null -w "%{http_code}"`). If the shell is blocked (e.g. autosar.org), ask the user once to allow the domain or attach the PDFs; a web fetch is only the last resort, because fetched text is truncated (about 120k characters) and whole chapters go unread.
- Download the PDF (for AUTOSAR: `https://www.autosar.org/fileadmin/standards/<release>/CP/AUTOSAR_CP_<SWS_Name>.pdf`; the release overview `AUTOSAR_CP_TR_ReleaseOverview.pdf` lists the exact names) and extract the text (`pdftotext -layout`; Step 0 checked that it is there).
- Use and extend the repo's `tools/spec/` scripts rather than re-inventing them: `clean.py` (drop page headers, squeeze blanks) then `flatten.py` (drop blank lines and change bars), `defs.py` (ledger of defined IDs), `reqtext.py` (one requirement per line, for grepping), `ecuc_parse.py` (chapter 10 → JSON), `api_parse.py` (chapter 8 tables → JSON), `coverage.py --names <ecuc.json> <api.json>` (ledger; also counts a parameter or API named in backticks), `gen_<topic>_refs.py` + `<topic>_extra.py` (A1–A3 + KB paramdef; hand-checked per-API text lives in the extra file), `container_index.py` (every container with its parameters, for the configuration note). Validate each parse: every container's included parameters must resolve, enum literals must be complete (including literals wrapped onto the next line), hyphenated line-break names must be joined, parameters shared by several containers keep all their parents, and a container's status comes from its own header, not from a row tag (`Tags: atp.Status=draft` belongs to a parameter row).
- Newer shared tools: `gen_refs.py <mod> <spec dir>` writes A1–A3 and the paramdef for any module (module data in `<mod>_extra.py`); `ecuc_parse.py … --fix <mod>` applies the `ECUC_FIX` entries of that file and completes names that the PDF cut off; `tools/ecuc/make_catalogue.py <mod>` writes the rule catalogue and the table for the configuration note; `check_pack.py <mod> <Module> <spec dir> [--deck <project>]` checks every ID, parameter, literal and function named in notes and slides. Also compare every parameter name with the ID written beside it, in the notes and in the rule messages: wrong pairs pass a check that only asks whether the ID exists.
- The change-history table centres the release cell vertically: assign the lines to a release by the middle of its row, not by the line that shows the number.
- Appendix A varies between documents ("Not applicable requirements" may be missing; the history may start with "Change History"); end the ledger at whichever comes first.
- Write the release history from the change-history appendix itself (added / changed / deleted per release, SWS and ECUC separately), never from memory, and re-check it in the second pass.
- Read narrative chapters (1–7, chapter 8 requirement text) in full; let the parsers carry the big tables (types, API tables, chapter 10) so they are complete and exact.
- Lessons from earlier stacks: run `defs.py` with `--icase` when the spec mixes prefixes (`SWS_TcpIp_` / `SWS_TCPIP_`); unwrap IDs split across lines (`SWS_X_-` + newline + `00123`); `defs.py` stops before Appendix A, so add the Appendix A not-applicable item (e.g. `SWS_<Mod>_NA_00999`) to the ledger by hand; collect the requirements per API (DET checks, behaviour) in `<topic>_extra.py`; model choice containers and their multiplicity; write state machines as a transition matrix; render sequence and state figures to images and read them, and recompute any arithmetic in figures and examples; when the SWS defers a format to a protocol spec (e.g. the NM control bit vector to PRS_Nm), fetch that PRS and cite it; check cross-module names in the sibling SWS; generator text such as the supported variants must come from the spec, not a copied template.
- Lessons from newer releases (R25-11): newer SWS use the `CP_SWS_<Mod>_` prefix, so every spec tool (`defs.py`, `reqtext.py`, `api_parse.py`, `coverage.py`, `checkcites.py`) must accept an optional `CP_`. Some specs use two module spellings in their IDs (`CP_SWS_Fw_` / `ECUC_Fw_` and `ECUC_Firewall_`): pass the module as an alternation (`"Fw|Firewall"`) and wrap it as `(?:…)` inside every regex. Count the Appendix A not-applicable items as NA in `coverage.py` rather than adding them by hand. Regenerate `coverage.md` (this pack's and the earlier packs') after the `00a` and labs notes exist, because they cite IDs too.
- Build the ledger from the IDs **defined** in the body (an ID at the start of a line, before Appendix A), deduplicated, with status (Draft / Obsolete) read only from the lines before the requirement's opening bracket. Appendix B's deleted IDs are not ledger items; cite them in the release notes. The coverage grep must accept the short `[xxxxx]` form for `SWS_` IDs and the full form for `ECUC_` IDs.
- **Module not in the target release.** Check the release's module list first. If the module was removed or merged (in R25-11, LdCom's job moved into COM as the Large Data Path), tell the user and ask which release to use. Build the pack on the last release that has the module (e.g. R24-11), say so in the cover, the README and note 00, and point to where the function lives in the target release. The tools must accept that release's ID prefix (`SWS_` as well as `CP_SWS_`). Older PDFs can render the requirement brackets ⌈ ⌋ as the letters `d`/`c`: run `tools/spec/brackets.py` before `defs.py`, or Draft and Obsolete tags are misread; pass `coverage.py --release <R>` so the ledger names the right release; and give the KB paramdef a `release` field that the engine plug-in text reads, instead of a hard-coded one. In the migration note, map every old ID to its successor in the target release.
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
| A1-api-reference.md | Generated from the parsed chapter 8: one block per API with every field, the general DET checks that apply to its signature, and the function-specific requirements (hand-checked) |
| A2-type-reference.md | Generated: every type with literals, values and fields |
| A3-configuration-reference.md | Generated from the parsed chapter 10: container tree, then one row per parameter (full ECUC ID, type, multiplicity, range/literals/target, default, config class, status) and its description and dependency |
| coverage.md | The coverage ledger: every ID and item → note/section → status |
| README.md | Reading-order table (Step, File, Goal, Time), a slides link, a coverage.md link with the counts, and sources and coverage |

Rules:

- Every normative statement cites its ID (`[SWS_<Mod>_xxxxx]`, shortened to `[0xxxx]` inside tables). Anything from practice rather than the spec is labelled **Practice note**.
- Prefer tables, ASCII flows and decision tables to prose. Keep one idea per section.
- Cross-link sibling packages with relative paths (for example `../<sibling>/01-….md`).
- Add the new topic to the top-level README's module table and layout tree.

## Step 2b: add the beginner layer

- Put the plain-words boxes and the note-00 track table in `tools/spec/levels.json` and apply them with `tools/spec/levels.py analysis tools/spec/levels.json` (idempotent; boxes sit above the track table).
- Write the primer once per stack before the first pack and link it from every note 00 and README.

## Step 3a: build the configuration knowledge base (when the spec has a configuration chapter)

The notes explain *why*; the knowledge base says *what is allowed* in a form a tool or agent can use.

- `kb/<topic>/<topic>-paramdef-<release>.json`: every chapter 10 definition (ID, kind, parent, multiplicity, range, literals, default, regex, reference target, config classes, description, dependency), generated, never typed.
- `kb/<topic>/<topic>_rules.py`: one check function per SWS constraint (`…_CONSTR_…`) and per ECUC dependency text, each tagged with its ID. Rules that need hardware or another module's configuration report INFO unless the fact is supplied (`"hw": {…}`). A reference whose destination lives in another module (an `EcucUriReferenceDef`, e.g. LdCom's `LdComUserModuleCnfRef` to the user's `LdComUserModuleCnf`) is checked against facts the user supplies in `hw` and reports INFO without them; the engine's BSWMD builder must write it as `ECUC-URI-REFERENCE-DEF` with `DESTINATION-URI-REFS`, or recipes that set it fail. Number the rules as in the configuration note and keep a catalogue `kb/<topic>/<topic>-constraints.md` (rule → source → automated? → function).
- Reuse the module-agnostic engine `tools/ecuc/ecuc_kb.py` (`explain`, `validate` JSON or ECUC ARXML, `generate` ARXML, `skeleton`); do not fork it per module.
- `kb/<topic>/examples/`: the configuration note's worked example as compact JSON (must validate with 0 errors) plus a deliberately broken copy that makes every rule family fire; generate the ARXML and validate it again (round trip).
- `kb/<topic>/selftest.py`: asserts the above; add the module to `kb/README.md`.
- A name can be a parameter under one container and a container under another (Firewall: `FirewallSomeipMajorVersion`). The engine must decide parameter vs. container per parent (`is_container(name, parent)`), in `from_json`, the generic checks, `skeleton` and the ARXML writer; after any engine change, run every module's KB self-test, not only the new one.
- The engine resolves module-internal references by short name, so short names must be unique within a configuration (prefix the second interface's or channel's elements in the broken example, e.g. `Int_…`).
- **No configuration chapter of its own.** Some modules are configured through another module's EcuC plus the System Template (SomeIpXf: the TransformerGeneral `Xfrm` EcuC with `SOMEIPTransformationDescription`, `…ISignalProps` and `…Props`). Generate the paramdef from the shared definition, write rules over both (System Template facts in `hw`), and limit System Template rules to the elements the module's own mappings reference; otherwise every unrelated signal raises a finding, and an engine that compares findings with the base configuration treats them as already present and stops blocking.
- A reference to an element outside the module (a System Template element) is written to ARXML with its destination meta-class (`DEST="I-SIGNAL"`). After any change to the ARXML writer, regenerate every committed example ARXML and run every module's self-test.
- When the target repository has its own configuration engine (profiles, recipes, plugins), port the KB into that format (module description, paramdefs, a plugin `check()` per rule set, recipes, self-test) instead of shipping a second engine. Recipes need real cases from the module (a general set-up and one per main use), each run end to end in the engine's self-test; a value built from other fields (`Map_${comName}`) belongs in the recipe's derive step, in dependency order, not in a field's default. Write as many recipes as the module has real use cases, cross-module ones included, in the same delivery as the pack (EthTrcv and EthSwt shipped without theirs and needed a second round). Each recipe gets accepted and rejected self-test cases, and one batch case runs several recipes on one project: that is what exposes missing prerequisites and shared limits. Rules compare references by full path, never by short name alone. A cross-module recipe is tested in one project with the real example of each neighbour, not with stubs: stubs hide wrong paths, clashing names and the neighbour's own rules. The rules read what they need from the project (`project_facts.py`: who refers to this event, is this block saved, does a callout restart this cycle) and ask through `hw` only for the rest; a module that merely listens, like the FiM to Dem events, must not count as a reporter. An optional reference is an input without automatic choice, because an automatic choice turns "none" into a question. After writing, run `tools/recipes/gaps.py <module>`: it lists the definitions that no recipe sets; close each one or give the reason. The recipe factory and a complete example are in `tools/recipes/`.

## Step 3: build the slides

- **One source, three outputs.** Write each deck once, as a native Slides project made by a deck module in Python on the repository's slide kit (`tools/slides/native/kit.py`: `Deck(title, foot, sections)`, `d.add(id, eyebrow, title, body, key, talk, demo)`, and builders for cards, step rows, tables, layer stacks, stats, code, SVG sequence ladders, bit-field diagrams, state charts and flows). `d.write(out)` writes `project/deck.json`, `project/deck.css` and one `project/slides/<id>.html` per slide, with the speaker notes in its `<aside>`. Publish that project as the Slides artifact, build the repository's `analysis/<topic>/slides/index.html` from the same project (`tools/slides/native/to_repo.py <out> <index.html> "<title>"`), and build the PowerPoint from that page. Never keep the artifact, the repo deck and the PPTX as separate sources: they drift. **Never type a diagram as text.** A tree, a chain of boxes, a call sequence or a byte layout drawn with characters in `code()` (├ └ → ─►) is not a visual: use `kit.tree` (container trees with notes), `kit.graph` (boxes and arrows, fan-in/out, references), `kit.ladder` (call sequences), `kit.bytebar` (byte layouts), `kit.fields` (bit headers), `kit.formula` (formulas on a light card) or a table for condition → result rules. `code()` is only for real code, commands and raw dumps. `tools/slides/native/check_drawings.py <project>` fails a deck that breaks this; run it in the gate. A clean overflow check does not catch it: the blocks fit perfectly. The map slide uses `kit.map2(rows)`: two tables side by side, one part per row; a 4-column table that pairs two parts in one row reads as one section per row. Without a Slides artifact type, write the project anyway and build the page and the PPTX from it.
- Deck outline: a cover, a map or agenda, two start-here slides, foundations (part 0) where there is a `00a`, one section per note (02–05, plus any 08+ notes), troubleshooting (triage and a symptom → cause → fix table), practice (labs) and the vendor review checklist, takeaways, and an appendix of spec oddities and ID tables. **The deck teaches the module, nothing else.** Follow the user's reference deck (the COM training deck ends on a configuration walkthrough, a delivery checklist, pitfalls, the errors to check and what to take away): no study-plan or hours slide, no recipes or engine slide, no sources/coverage or "what this deck is built on" slide, and no pack figures (rule, self-test or recipe counts, coverage.md) on the map, the start-here slides, the takeaways or in the talk tracks. Hours belong in note 00 §5 and the README, coverage in `coverage.md`, recipes in the engine's module notes. Knowledge-base rules may appear where they teach configuration (the rules slides, the break-and-fix lab). Every feature in the coverage ledger gets a slide or a row on a slide. There is no upper slide limit: split dense topics rather than drop details. Put requirement IDs on the slides; put the full detail tables (every API, error and parameter) in appendix slides if they don't fit in the main flow.
- **A deck that teaches, not a wall of tables.** Follow the user's reference deck (here the COM training deck): one idea per slide, the layout chosen for the idea (step rows for a procedure, a sequence ladder for a message exchange, a bit-field diagram for a header, a state chart for a state machine, cards for alternatives, a dark or accent statement slide to open a part), text at 24–32 px, titles on one line where possible. Draw flows and formats as SVG, never as ASCII art in a code block. A deck of tables and bullets is not acceptable even when every fact in it is right.
- **House style**: every deck uses one style, taken from the user's own deck: its palette, its fonts (one for text and headings, a monospace one for eyebrows, code and IDs), a top band on every slide and one card style, kept in the kit's CSS. If the repository has no reference deck or template, ask for one; never invent a palette.
- **Cover**: title and lead on the left; on the right the whole stack drawn **bottom to top** (drivers at the bottom, applications at the top), with **this module highlighted**; footer `Based on <spec>, release <R> · [Presenter name] · [Date]`. Draw the stack of the release the pack is built on: leave out modules that do not exist in it (R25-11 has no LdCom), and give a pack built on an older release that release's stack.
- **Speaker notes** in the training format above go into `add()` as `key`, `talk` and `demo`; the kit writes `NEXT:`. Its `check()` refuses a font below 24 px, a talk track under three sentences (it splits on ". ", so end no sentence with "?"), notes over 4000 characters and duplicate ids. Notes never say "on the left/right" (layouts change): grep for it.
- **Slide HTML pitfalls**: a table builder that does not escape needs `&lt;transformerId&gt;`, because a raw `<…>` in a cell breaks the slide in the Slides editor ("This slide can't be edited") and vanishes in the page; put a real space between adjacent inline spans (two ID spans render as `0041600309` otherwise); code in a two-column split wraps after about 45 characters, so give code the full width (about 100 characters) with the cards in two columns below, or shorten it; a sequence ladder inside a split needs a width that fits its column (about 980 px). A name in a flex row (the `kit.layers` stack, any name + description row) must never break inside a word. The Slides viewer does not use the deck's class rules as written: it rebuilds every block as its own box with inline styles, `min-width:0` and `overflow-wrap:break-word`, keeping only some properties (grow, shrink). So a name that may shrink is squeezed below its word width and "PduR" breaks into "Pdu / R", even though a local browser render looks right. Fix that works in the viewer: the name never shrinks (`flex:0 0 auto`), and a long list of names gets explicit `<br>` line breaks at spaces (`kit._name_lines`, about 24 characters a line) so it cannot push the description out; the description keeps `flex:1 1 auto` and may break long identifiers.
- **Look at every slide before publishing**, in the real viewer (the artifact-emulator skill; `tools/slides/native/look.py <project> <first> <last>` clicks through the thumbnails ten at a time and writes 2×3 contact sheets): text past the footer, cut-off cards, wrapped code, overlapping diagram labels, titles on two lines. Fix, then look again at the slides you changed. Ladder notes go on the middle lane (on the first lane they are clipped at the left edge); in a split layout keep flows at w≈980 with short labels. The emulator's settings expire after about a day: when it refuses a stale viewer, run its set-up step again. `probe_deck.py` uses the old template's footer line, so a flag at ≈940–1010 px on a native deck is only a lead: look at a screenshot of every flagged slide. A block that reaches the footer text (the DoIP map's third row of cards did) is a real defect; fix it with a better layout (a map as `kit.map2` rows, shorter cells, a split into two slides), never by setting text below 24 px. A measuring probe that reports no overflow is not enough; the user judges the deck by looking at it. A local Chrome render of the repo page is not the viewer either: check layout fixes (wrapping, flex rows, fitting) in the real viewer with the artifact-emulator skill before saying they are fixed.
- Kit details: `hl=` is 0-based for tables and steps; the height of a `graph` must exceed the lowest box by about 12 px, or its bottom edge is cut; three cards beside a drawing need one or two text lines each; an identifier of more than about 27 characters goes into the card's text, not its heading. A long identifier in a step, a card or a takeaway gets a zero-width space (U+200B) at a `_` or a camelCase boundary, or the viewer tears it at any letter; a call gets a space before its bracket. `gap()` collapses to nothing on a well-filled slide: use `gap(n, True)` when there is room, else a `tight=True` table or shorter text. Labels: keep a ladder message shorter than the space between its lanes, insert a `gap` row after a wide self box, give `states` a `bw` wider than its longest name, and make the bits of a `fields` row add up to `bits`.
- **Lint until it is clean**: `lint_deck.py` reports BREAK (a word torn apart or wider than its cell), TEXT and BOX (labels on each other or hidden by a box), CUT, FOOT, GAP (a squeezed spacer) and LOW. Every finding except LOW is a defect: fix it in the native source before the deck is published, never leave it for a later round. A clean report still needs the look. Leave a `gap(16)` between a drawing and the cards below it. Text cut at the same height on several contact sheets is an artefact of the screenshot: render one of these slides from the repository deck before you change anything.
- **Cite check**: every `[xxxxx]` and `CONSTR_xxxxx` on a slide must be in `coverage.md` (match the module name case-insensitively: `SomeIpXf` / `SOMEIPXF`).
- **Repo page**: `to_repo.py` wraps the native slides in the viewer (1920×1080 stage scaled to the window, arrows or click, F full screen, N notes) and adds a reset at zero specificity, `:where(#stage>section) :where(p,h1,h2,h3,h4,ul,ol,table,figure){margin:0}`, `box-sizing:border-box` and `.code{white-space:pre-wrap}`, so the page lays out like the Slides viewer. Without it, browser default margins shift every block and code loses its spaces in the PPTX; a reset with normal specificity overrides the deck's own title margins. It also renders `<x-connector>` elements as SVG arrows (elbow H/V/H at mid x); without that, flow arrows vanish from the repo page and the PPTX. It gives every drawing its own marker ids: all slides share one page, and an arrow head whose id first appears on a hidden slide is not drawn. When a pack moves to native decks, rebuild its repo `index.html` and PPTX from the native project in the same change: an earlier retrofit replaced the artifacts but left 17 old-template repo decks behind.
- **Fonts for measuring**: the fit check is only valid with the real fonts. If Google Fonts is blocked, `npm pack` the fonts from `@fontsource`, convert the latin 400/600 woff2 files to TTF with fontTools (it needs `brotli`), rename each family to the name the deck uses (name IDs 1, 2, 4, 6, 16, 17; `usWeightClass`), copy them to `~/.local/share/fonts` and run `fc-cache`.
- **PowerPoint**: `tools/slides/extract_layout.py index.html layout.json` (measures every text block, table and box in Chrome, and renders each SVG diagram to `svg-<id>-<n>.png` beside the layout) then `PPTX_SKILL_DIR=<pptx skill> node tools/slides/build_pptx.js layout.json slides/<topic>-<release>.pptx --title …` (native editable text, tables and shapes, the diagrams as pictures, sections from the eyebrows, one title placeholder per layout, notes from the asides, theme applied). Then `validate.py`, `slide_text.py` (every slide has notes), render to images (`soffice.py` → `pdftoppm`) and check every slide in contact sheets against the viewer; long titles are shrunk to one line, two-line titles keep their measured box. Load the pptx skill before building.
- **Slides artifact**: create it from the Slides type (`create_from_type`), then publish the project's files under `project/` (`publish_files`, mode patch; one `<section>` per slide file, no font below 24 px, no script). Republish an existing deck with its slug and the live version as base. To change existing decks, build the old and the new project, run `tools/slides/native/artifact_patch.py diff`, read each artifact's `deck.json` and changed slides (`read_file` with `paths`), and run `artifact_patch.py check`: it replaces only slides whose artifact copy still equals the last build, keeps the artifact's own index (drops removed ids, places added ones) and lists any slide someone edited in the viewer for a manual decision. `artifact_slugs.json` beside it lists the decks' slugs.
- If the user also wants the notes as a Claude doc: convert the Markdown to `.docx` with pandoc and **import** it (never retype); remove backticks inside table rows first (code spans in table cells are dropped on import), turn relative links into their text and drop HTML comments. Put the primer first. One tab for the notes, one for A1–A3.
- Pandoc drops one-line `<details>` blocks: `notes_to_docx.py` turns them into a bold question and an "Answer:" line. After an import, check that the self-test section holds its questions. Switch pandoc's dollar maths off (`-f gfm-tex_math_dollars`), or two OBD services such as `$01` and `$0A` in one paragraph become a formula.
- Republishing: before overwriting a Slides artifact or a doc tab, check it is still at the version your last publish created (list_artifacts `version`/`updated_at`); if someone edited it, keep their edits. A doc tab is refreshed by importing the new `.docx` as a new node and pointing the tab at it. Docs mechanics that work: upload both `.docx` files as assets of the doc, create each blob with its own `create` call (blobs cannot be created inside a batch), then **one docx import per batch** (create the prose node under the tab's file id, then update that file's content to the new node); read the doc first to get the tab file ids, and keep the existing tab names on a refresh. A new tab is created with `payload: {"value": {"birthName": …}}` and placed with a project patch (`[{"op":"set","path":["tabs",<id>],"value":{"name":…,"order":"a1"}}]`).
- Older packs whose decks were built with `extras.json` and `augment_deck.py` are rebuilt as native decks when they are next touched (Step 5, retrofit).

## Step 3b: run the completeness gate before you deliver

- Every ledger item is covered or has a reason.
- Every API, error code and ECUC parameter appears in a table.
- Every sequence diagram is walked through.
- The README states the coverage counts and lists anything unverified.
- The knowledge-base self-test passes and the worked example validates with 0 errors.
- Every slide was looked at in the viewer after its last change (no overflow, no wrapped code, no overlapping labels), and every requirement ID on the slides is in the ledger.
- The cover stack matches the release the pack is built on.
- No ledger item is covered only by A1–A3.
- `check_drawings.py` reports no text drawings in the deck, and `lint_deck.py` reports nothing but LOW.
- The cover, map, start-here and takeaway slides carry no pack counts (rules, checks, recipes, coverage).
- Every name borrowed from another module was found in that module's own SWS.
- The self-test answers are present in the generated `.docx` and in the Claude doc after the import.
- The recipes for all real use cases are in the engine, and the whole engine self-test passes.
- Every slide has KEY MESSAGE / TALK TRACK / NEXT notes (DEMO IN TOOL where something can be shown); the PPTX validates and its renders were checked.
- The foundations note (where needed) and the labs note exist and are linked from the README, the track table and the hour table in note 00.
- Every note has its *In plain words* box and note 00 has the track table.
- If any check fails, keep working. Don't deliver.

## Step 4: estimate the hours

Per note, using the prior knowledge that was given:

- Orientation: about 1.5–2 h
- Each core mechanism note: about 2–4 h
- Control and configuration: about 2–3 h each
- Spec sequence diagrams: about 1.5–2 h
- Playbook and self-test: about 2 h
- Foundations note (only when the theory is new to the reader): about 3–4 h
- Labs: about 8–12 h hands-on

These are starting points: a long or dense module gets more hours, and every extra note (08+) gets its own row. Never shrink an estimate to look tidy.

Give a total for solid understanding, plus separate hands-on hours for configuring the module confidently, plus a spaced-review plan (day 1, 3, 7, 30). Put the table in note 00 §5 and the README, not in the deck.

## Step 5: deliver

- Work on a branch, commit, and open a PR if one was asked for. In the PR body, say which chapters came from which release. Open the PR with the REST API (`gh api repos/<owner>/<repo>/pulls -f title=… -f head=… -f base=<the repo's default branch, read with gh api> -F body=@file`); GraphQL `gh pr` commands may be unavailable.
- For a stack of modules: keep `analysis/<stack>-PROGRESS.md` (module, pages, IDs, status, how to resume), push WIP commits after each milestone (ledger, notes, KB, slides), use one branch and PR per module, and, if the user asks for resumption after interruptions, schedule a resume check that reads the progress file. When a resume fires, follow the progress file, not the wording of the scheduled prompt (it may name a module already done); keep the next resume scheduled before ending a turn with work left. While earlier PRs are unmerged, stack each module's branch and PR on the previous module's branch (PR base = that branch) and say so in the PR body; a fix to an earlier module's files made on a later branch is listed in that PR too. A PR merged into a stacked branch is not in the default branch: before reporting a module as delivered, check that its branch reached the default branch (and the engine port the engine branch), e.g. `git rev-list --left-right --count origin/<default>...origin/<branch>` after fetching both refs explicitly (a narrow refspec leaves remote-tracking refs stale). When the user asks for the work on its intended branches, open PRs from the newest stacked branch to the default branch and from the newest engine-port branch to the engine branch, check `git merge-tree` for conflicts, and merge; later modules then branch from those branches again.
- Write commit messages and PR bodies to a file and use `git commit -F <file>` / `-F body=@<file>`: messages that contain `|`, quotes or backticks break an inline `-m`.
- Commit the generator scripts with the outputs, and check that re-running them reproduces the committed A1–A3 and paramdef byte for byte.
- When the standard for packs changes (theme, notes format, foundations, labs), retrofit every earlier pack on a branch of its own stacked on the latest module branch, republish each Slides artifact with its existing slug (`to_slides_artifact.py` writes the house faces and stylesheet) and refresh each doc tab by importing the new `.docx`.
- In the reply, give the result first, then the hour breakdown, then any coverage gap in one short paragraph.