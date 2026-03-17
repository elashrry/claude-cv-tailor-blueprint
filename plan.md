# Claude CV Tailor — Design

## Problem

Tailoring a CV for each application is slow and error-prone when done manually:
- Copy-pasting from a master document means drift between versions
- Formatting is wasted effort that doesn't compound
- It's easy to over-claim, forget to mention something relevant, or include things that don't fit the role
- Without a structured process, quality degrades under time pressure

The goal: paste a job description, get a correctly formatted, honestly tailored PDF. The whole thing should take minutes, not an hour.

---

## Design decisions

### 1. Source of truth is plain Markdown, not YAML

Experience, skills, education, and projects live in `source/*.md` — free-form Markdown, not structured data.

Why: YAML is fragile to edit and hard to maintain as a human-readable record of your career. Markdown is easy to write, easy to diff, and easy for Claude to read and reason over. The structure only gets introduced at the point of generating a specific CV.

### 2. RenderCV handles all formatting

No manual LaTeX, no Word templates, no CSS. RenderCV takes a YAML file and produces a professionally formatted PDF.

The schema is stable (pinned to v2.7) and the CLI is simple:
```bash
uv run rendercv render path/to/cv.yaml
```

Output goes to a `rendercv_output/` subfolder relative to the input YAML — so each application folder is self-contained.

### 3. One application, one folder

Every application lives in `applications/[company-role]/`:
```
applications/stripe-senior-backend-engineer/
├── jd.md          ← raw job description (what we were given)
├── cv.yaml        ← tailored CV (what we sent)
└── rendercv_output/
    └── Name_CV.pdf
```

This makes it easy to look back at what was sent to whom, reproduce a previous PDF, or diff two applications.

### 4. Claude does the tailoring, not a script

A deterministic script can't read a job description and decide which experience bullets are most relevant, rewrite them for a different framing, or judge which projects add signal. Claude can.

The `/tailor` slash command is the interface. It reads the source files, reads the job description, thinks about the fit, raises flags, and writes a tailored YAML — then runs the render.

### 5. Honesty is a hard constraint, not a soft preference

The system is built around one rule: only use what's in `source/`. No inference, no extrapolation, no silent substitution.

This is enforced by CLAUDE.md (which Claude Code always reads) and repeated in the `/tailor` command itself. When there's a gap between the job description and the source, Claude flags it explicitly rather than filling it silently.

Motivation: every bullet on the CV should be something you can defend in a technical interview. A CV that overpromises is worse than a shorter, honest one.

### 6. uv manages the Python environment

RenderCV is a Python tool. `uv` gives a fast, reproducible environment with a single `uv sync`. The `.python-version` file pins Python 3.12 (required by RenderCV). No manual virtualenv setup.

---

## Key tradeoffs

**Not using a database or structured career data format.** This keeps the source files easy to maintain and diff. The downside is that Claude has to parse prose, but this is well within its capabilities and the flexibility is worth it.

**Output folder is relative to the input YAML, not CWD.** RenderCV v2.7 behaviour: `output_folder` in `settings.render_command` is resolved relative to the input YAML's directory. So `uv run rendercv render applications/foo/cv.yaml` with `output_folder: rendercv_output` puts output in `applications/foo/rendercv_output/`. This is correct — each application is self-contained.

**YAML is generated, not templated.** There's no Jinja template or string substitution — Claude writes the YAML from scratch for each role. This is more flexible (sections can be reordered, added, or dropped) and more likely to be correct for a given role, but means Claude needs to have the schema in context. The schema reference lives in CLAUDE.md.

---

## Onboarding flow

The manual setup path (fill in source files, write base-cv.yaml from scratch) has a high friction cost — most people have an existing CV but it's a PDF or Word doc, not structured data.

The `/setup` command solves this. Given a CV (pasted text or file path), Claude:
1. Checks and installs prerequisites (uv, RenderCV)
2. Parses the CV and populates all source files
3. Fills in `template/base-cv.yaml`
4. Runs a test render to validate
5. Reports what's missing or unclear

This reduces "clone to first PDF" from an hour of manual work to a single command. The user still needs to review what was extracted — especially the skills list and technologies per role, which directly affect `/tailor`'s matching quality — but the structural work is done.

The `/setup` command is designed to be idempotent-friendly: it won't overwrite existing files without being explicit about it. Re-running it is safe.

---

## What's not in scope

- Cover letter generation (separate concern)
- Application tracking (ATS, deadlines, status) — use a spreadsheet or Notion
- Multi-language CVs (localisation not handled)
- Automated submission — the workflow ends at PDF

---

## File reference

| File | Purpose |
|------|---------|
| `CLAUDE.md` | Rules and schema reference for Claude — read on every session |
| `template/base-cv.yaml` | Structural reference; also validates that your data renders correctly |
| `source/*.md` | Career content library — the only source of truth |
| `.claude/commands/tailor.md` | The `/tailor` command — the end-to-end pipeline definition |
| `.claude/settings.json` | Permissions: which Bash commands Claude can run without asking |
| `pyproject.toml` | Python dependencies — just `rendercv[full]` |
