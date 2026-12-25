# SKILLS

Reusable AI-agent skills, kept in one place and installable into the major AI coding tools.

Each skill lives in `skills/<name>/SKILL.md`, in the open **Agent Skills** format (YAML frontmatter with
`name` and `description`, then Markdown instructions). That one file is the source of truth. The
`adapters/` folder holds generated copies for tools that use their own rule format.

## Skills

| Skill | What it does |
|---|---|
| [spec-study-pack](skills/spec-study-pack/SKILL.md) | Turns a technical specification (AUTOSAR SWS or any standard/spec PDF), or a whole stack of them, into per-module study packs: numbered notes (00–07 and more as needed), a coverage ledger of every requirement, a slide deck covering every feature (HTML and editable PowerPoint, presenter notes on every slide), generated reference tables for every API, type and configuration parameter, a configuration knowledge base, foundations and hands-on labs, and a study-hours estimate. Each pack takes a newcomer from theory through the spec and practice to expert level. Completeness and correctness come first; the outline is a floor, not a ceiling. |

## Tested with, and what each skill needs

| Skill | Tested with | Needs |
|---|---|---|
| spec-study-pack | Claude Opus in Claude Code and claude.ai | A shell with `pdftotext` (Poppler: `apt install poppler-utils`, `brew install poppler`, or `conda install -c conda-forge poppler` on Windows), Python 3 and git |

The other tools can load the skills but have not been tested with them. The skills work from text extracted from the PDF, not from a model's own PDF reading, so a model without PDF support works too once `pdftotext` is installed; without a shell, convert the PDF yourself and attach the text (each skill's Step 0 says how). One route needs only Word and pandoc: save the PDF as `.docx` in Word, then `pandoc spec.docx -t gfm -o spec.md`; check its tables and requirement IDs against the PDF.

## Install

**Claude Code**, as a plugin (one step, Claude Code 2.1.275 or later; updates come with `/plugin update`):

```text
/plugin install bitpayanam-skills --marketplace bitpayanam/skills
```

The skills then run as `/bitpayanam-skills:<name>`.

**Every tool**, from a clone:

```bash
git clone https://github.com/bitpayanam/SKILLS.git && cd SKILLS
./scripts/install.sh user                      # for all your projects
./scripts/install.sh project /path/to/repo     # for one repository
TOOLS="claude copilot" ./scripts/install.sh user   # only some tools
```

Windows: `.\scripts\install.ps1 -Scope user` or `.\scripts\install.ps1 -Scope project -Target C:\src\repo`.

Restart the IDE (or start a new chat) afterwards.

## Where each tool looks

| Tool | Project scope | User scope | Format used |
|---|---|---|---|
| Claude Code (CLI, VS Code, JetBrains) | `.claude/skills/<name>/SKILL.md` | `~/.claude/skills/<name>/SKILL.md` | SKILL.md |
| claude.ai / Claude desktop | – | Settings → Skills (upload the skill folder as a zip) | SKILL.md |
| GitHub Copilot (VS Code agent mode, Copilot CLI) | `.github/skills/<name>/SKILL.md` | `~/.copilot/skills/<name>/SKILL.md` | SKILL.md |
| GitHub Copilot prompt file (run as `/spec-study-pack` in chat) | `.github/prompts/<name>.prompt.md` | – | `adapters/copilot-prompts/` |
| OpenAI Codex | `.agents/skills/<name>/SKILL.md` | `~/.agents/skills/<name>/SKILL.md` | SKILL.md |
| Gemini CLI | `.gemini/skills/<name>/SKILL.md` | `gemini skills install <path>` | SKILL.md |
| Cursor | `.cursor/rules/<name>.mdc` | Settings → Rules (paste) | `adapters/cursor/` |
| Windsurf | `.windsurf/rules/<name>.md` | Global rules (paste) | `adapters/windsurf/` |

Folder names follow each tool's documentation as of December 2026 (for example the
[VS Code Agent Skills reference](https://code.visualstudio.com/docs/agents/reference/agent-skills-reference)).
Tools move fast: if a tool doesn't pick a skill up, check its current docs for the skills folder.

## Using a skill

* **Slash command:** `/spec-study-pack <your request>` in Claude Code, Copilot chat (skill or prompt file) and
  other tools that list skills as commands.
* **Plain request:** tools that support Agent Skills pick the skill from its `description`, e.g.
  "Make a study pack (notes, slides, study hours) for the R25-11 CanIf SWS".
* **Rule-based tools (Cursor, Windsurf):** the rule is applied when the request matches its description;
  you can also mention it by name (`@spec-study-pack` in Cursor).

## Adding or changing a skill

1. Create or edit `skills/<name>/SKILL.md`. `name` must be lowercase letters, digits and hyphens, at most
   64 characters and equal to the folder name. `description` (at most 1024 characters) says what the skill
   does and when to use it.
2. Run `python3 scripts/build-adapters.py` to regenerate `adapters/` (it also validates the frontmatter).
3. Optional, for the skill's page on https://bitpayanam.github.io/skills/: add `metadata` to the frontmatter
   (all values are strings; lists are separated by `;`):

   ```yaml
   metadata:
     version: "1"
     status: "new"          # new, stable, experimental or retired
     stage: "Learn"         # Learn, Build, Check or Share
     area: "Automotive; Learning"
     input: "What you give it; another input"
     output: "What you get; another output"
     example: "/name A first request to try"
     notice: "Optional: trademarks, terms of use"
   ```

4. Commit both. The site picks the change up on its next build.

## Names and terms of use

AUTOSAR is a registered trademark of its owner; other names belong to theirs. They are used here only to say which documents a skill can read. This is an independent project, not affiliated with or endorsed by any of them, and it contains no specification text.

A pack built from a specification repeats part of that document. Read the document's own terms before you share a pack: AUTOSAR's allow unmodified copies for information only, and ask for written permission for other uses.

## Licence

[MIT](LICENSE): use, change and share the skills, keeping the copyright notice. The licence covers this repository only, not the specifications a skill reads or what you build from them; those keep their own terms.
