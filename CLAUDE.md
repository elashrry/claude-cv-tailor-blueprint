# Claude CV Tailor

## What this project is
A system for tailoring my CV to specific job applications.

- **Source of truth**: all experience, skills, education, and projects live in `/source/`
- **Formatting**: handled entirely by RenderCV — never edit formatting manually
- **Output**: each application lives in `applications/[company-role]/rendercv_output/`
- **Render tool**: `uv run rendercv render <file>` (always use `uv run`, not bare `rendercv`)

## Project structure
```
claude-cv-tailor/
├── source/           ← My content library (only I edit these)
│   ├── experience.md
│   ├── skills.md
│   ├── education.md
│   └── projects.md
├── template/
│   └── base-cv.yaml  ← Structural reference (only I update this)
├── applications/
│   └── [company-role]/
│       ├── jd.md     ← Raw job description (input)
│       ├── cv.yaml   ← Tailored CV (generated)
│       └── rendercv_output/[Name]_CV.pdf
└── .claude/commands/
    └── tailor.md     ← /tailor slash command
```

## Hard rules for tailoring

1. **Only use information in `/source/`**. Do not invent, infer, or extrapolate experience I don't have.
2. **Do not add tools, technologies, or skills not listed in `source/skills.md`**.
3. **Flag near-misses explicitly** - do not silently substitute.
   > "Job description requires Terraform, you have Pulumi - flagging this."
4. **Every bullet must be interview-defensible**.
5. **Prioritise and reorder** content to match the role - don't copy the template verbatim.
6. **Validate the YAML** - run `uv run rendercv render` and confirm it succeeds.
7. **Never use em-dashes (`—`)**. Use a regular dash (`-`), a colon, or restructure the sentence. No exceptions.

## Personal rules
<!-- Add any role-specific or context-specific rules here. Examples:
- Projects that should never appear on your CV (below seniority level, irrelevant, etc.)
- Title variations for different role types
- Anything Claude should flag rather than silently handle
-->

## RenderCV schema reference

Top-level keys: `cv`, `design`, `locale`, `settings`

Under `cv`:
- Personal: `name`, `headline`, `location`, `email`, `phone`, `website`, `social_networks`
- `sections`: dict — each key is a section title, value is a list of entries

Entry types:
- Experience: `company`, `position`, `location`, `start_date`, `end_date`, `summary`, `highlights`
- Education: `institution`, `area`, `degree`, `location`, `start_date`, `end_date`, `summary`, `highlights`
- Skills: `label`, `details` (OneLineEntry)
- Projects/NormalEntry: `name`, `date` or `start_date`/`end_date`, `location`, `summary`, `highlights`
- BulletEntry: `bullet` (for lists of single items)
- Each section must contain only one entry type.

Output control (`settings.render_command`):
- `output_folder` defaults to `rendercv_output/` **relative to the input YAML's directory** (not CWD)
- So `uv run rendercv render applications/role/cv.yaml` → output in `applications/role/rendercv_output/`
- `dont_generate_markdown`, `dont_generate_html`, `dont_generate_png`: set true to suppress unwanted outputs
- **Do NOT set `dont_generate_typst: true`** — Typst is the intermediate format; disabling it also disables PDF generation

Available themes: `classic`, `moderncv`, `sb2nov`, `engineeringresumes`, `engineeringclassic`

## What not to touch
- `/source/` files — only the user edits these
- `template/base-cv.yaml` — only updated when the user's career evolves
- `applications/` folders — never delete previous applications
