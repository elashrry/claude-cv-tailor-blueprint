# Claude CV Tailor

Tailored, rendered CVs in minutes using Claude Code + RenderCV.

Paste a job description. Get a PDF. No manual formatting. No invented experience.

---

## How it works

You maintain a `source/` directory — your full career history, skills, education, and projects written in plain Markdown. When you run `/tailor` inside Claude Code and paste a job description, Claude:

1. Reads your source files
2. Analyses the job description against what you actually have — flags gaps before generating anything
4. Writes a tailored `cv.yaml` — reordered, reworded, scoped to the role
5. Renders a PDF via RenderCV

Every bullet in the output is something you can defend in an interview. Nothing is invented.

---

## Quick start

The only prerequisite you need to install manually is [Claude Code](https://docs.anthropic.com/en/docs/claude-code). Everything else — Python, uv, RenderCV — Claude handles for you.

```bash
git clone <this-repo> claude-cv-tailor
cd claude-cv-tailor
claude
```

Then inside Claude Code, run three setup commands once:

```
/setup
```
Installs `uv` and `rendercv`. Tells you if anything is missing.

```
/import [paste your full CV here, or provide a file path]
```
Parses your CV and writes all source files and the base template. Review what it produced — especially the skills list and technologies per role, as these drive how well `/tailor` matches JDs.

```
/validate
```
Renders the base template to confirm the YAML is valid. Fixes any issues it finds.

Then for each application:

```
/tailor [paste a job description here]
```

---

## Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed and authenticated

Everything else (`uv`, Python 3.12+, RenderCV) is handled by `/setup`.

---

## Commands

### `/setup`

Checks for `uv` and installs dependencies. Run once on a new machine.

### `/import [CV text or file path]`

Parses your existing CV and writes all four `source/` files and `template/base-cv.yaml`. Accepts pasted text or a file path (PDF or plain text).

After running, review what was produced — especially:
- Technologies listed per role (these drive how well `/tailor` matches JDs)
- The skills list (Claude will never add skills not in this file)

### `/validate`

Renders `template/base-cv.yaml` and confirms it produces a clean PDF. Run after `/import` and any time you manually edit source files.

### `/analyse [job description]`

Screens a role for fit — matched skills, hard gaps, near-misses, seniority assessment — without creating any files. Use this when evaluating whether a role is worth applying to.

### `/tailor [job description]`

Run for each application. Paste the full job description as the argument.

Claude will:
- Extract company and role, create `applications/[company-role]/`
- Flag any gaps between the job description and your source files
- Write a tailored `applications/[company-role]/cv.yaml`
- Render the PDF to `applications/[company-role]/rendercv_output/`
- Report render status, PDF path, and all flags

### Optional: clipboard shortcut (macOS)

`tailor-from-clipboard.sh` opens a Terminal window and fires `/tailor` with your clipboard contents. Assign it to a hotkey via macOS Shortcuts.app for one-keystroke triggering.

---

## Source files

These four files are your content library. Claude will only ever draw from these — nothing gets invented.

| File | What goes in it |
|------|-----------------|
| `source/experience.md` | Every role: company, title, dates, location, responsibilities, technologies |
| `source/skills.md` | Every tool, language, framework, method you can genuinely claim |
| `source/education.md` | Degrees, institutions, dates, any notable highlights |
| `source/projects.md` | Personal or open-source projects worth including on a CV |

Write these once (via `/setup`). Keep them updated as your career evolves.

---

## Project structure

```
claude-cv-tailor/
├── CLAUDE.md                    ← Rules and context for Claude
├── README.md
├── pyproject.toml               ← Python dependencies (rendercv[full])
├── .python-version              ← Pins Python 3.12
├── source/                      ← Your content library — populated by /setup
│   ├── experience.md
│   ├── skills.md
│   ├── education.md
│   └── projects.md
├── template/
│   └── base-cv.yaml             ← Structural reference + your personal details
├── applications/                ← One subfolder per application, auto-created
│   └── [company-role]/
│       ├── jd.md
│       ├── cv.yaml
│       └── rendercv_output/
├── .claude/
│   ├── settings.json            ← Permissions for Claude Code
│   └── commands/
│       ├── setup.md             ← /setup slash command
│       └── tailor.md            ← /tailor slash command
└── tailor-from-clipboard.sh     ← macOS hotkey helper (optional)
```

---

## Rules enforced by /tailor

- Only information from `source/` goes into a CV — nothing invented or inferred
- Near-misses are flagged, never silently swapped (role requires Terraform, you have Pulumi → flagged)
- Every bullet must be something you can defend in a technical interview
- YAML is validated by actually rendering it — no broken output

---

## Personalising CLAUDE.md

`CLAUDE.md` is what Claude reads at the start of every session. After setup, open it and add any project-specific rules — for example:
- Projects that should never appear (below your seniority level, irrelevant to the roles you're targeting)
- Title variations for different role types
- Anything you want flagged rather than silently handled

---

## Commit strategy

```bash
git commit -m "source: update [skill/experience]"  # when updating source files
git commit -m "apply: [company] [role]"             # after each application
```

Keep `applications/` in git — it's a useful record of what you sent to whom.
