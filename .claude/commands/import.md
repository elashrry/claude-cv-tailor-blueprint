Populate source files and the base template from an existing CV.

The CV content is provided as input: $ARGUMENTS

## What this does

Parses an existing CV and writes the four `source/` files and `template/base-cv.yaml`. Run this once when setting up — it converts your existing CV into the structured content library that `/tailor` draws from.

This command only writes content files — it does not touch the environment or render anything.

---

## Step 1: Accept the CV

The CV may have been provided in one of three ways — check in this order:

1. **File attached to the conversation** — if the user attached a file (PDF, Word doc, plain text), its content is visible in the conversation context. Use that.
2. **File path in `$ARGUMENTS`** — if `$ARGUMENTS` looks like a file path (e.g. `/path/to/my-cv.pdf`), read the file.
3. **Pasted text in `$ARGUMENTS`** — if `$ARGUMENTS` contains the CV text directly, use it as-is.

If none of the above apply — `$ARGUMENTS` is empty and no file is attached — ask the user:
```
/import [paste your CV here, provide a file path, or attach the file to the conversation]
```
Then stop and wait.

---

## Step 2: Extract information

Parse the CV carefully. Extract:

**Personal details:**
- Full name
- Professional headline / current title
- Location (city, country)
- Email
- Phone (if present)
- Website (if present)
- LinkedIn username (if present — extract just the handle, not the full URL)
- GitHub username (if present)

**Experience** — for each role:
- Company name and job title
- Location
- Start and end dates (or "present")
- All responsibilities and achievements listed
- Technologies/tools mentioned in or alongside the role

**Education** — for each entry:
- Institution, degree type, field of study, location
- Start and end year
- Highlights (scholarships, awards, thesis topic)

**Skills:** Every tool, language, framework, platform, method, and human language mentioned. Group by category.

**Projects:** Personal or open-source work mentioned.

**Certifications:** Any certifications or courses listed.

---

## Step 3: Write source files

Write only what was found in the CV. Do not invent or add anything.

### `source/experience.md`

```markdown
## [Job Title] — [Company Name]
**[Start Month Year] – [End Month Year or Present]**
Location: [City, Country]

### Responsibilities and achievements
- [bullet]

### Technologies used
[comma-separated list]

---
```

### `source/skills.md`

```markdown
# Skills

## [Category]
[skill 1], [skill 2], [skill 3]
```

Group logically: Programming Languages, Frameworks & Libraries, Cloud & Infrastructure, Databases, Methods, BI & Visualization, Human Languages, etc.

### `source/education.md`

```markdown
## [Degree] in [Field] — [Institution]
**[Start Year] – [End Year]**
Location: [City, Country]

- [highlight if any]

---
```

### `source/projects.md`

```markdown
## [Project Name](link if available)
**[Year]**

[One sentence description]

- [contribution or outcome]

---
```

If no projects were found, write the file with a comment explaining the format and noting it was empty.

---

## Step 4: Write the base template

Write `template/base-cv.yaml` with personal details and all extracted content, using the correct RenderCV schema.

Keep the schema comment at the top:
```yaml
# yaml-language-server: $schema=https://raw.githubusercontent.com/rendercv/rendercv/refs/tags/v2.7/schema.json
```

Key schema rules:
- Dates must be quoted strings: `"2023-04"`
- Each section must contain only one entry type
- Skills use `label` + `details` (OneLineEntry)
- Certifications use `bullet` (BulletEntry)
- Leave the `summary` section as a placeholder — it is generated per role by `/tailor`:
  ```yaml
  summary:
    - "[Tailored 2–3 sentence summary — generated per role by /tailor]"
  ```

---

## Step 5: Report

### What was written
Summarise what's in each file (e.g. "3 roles, 2 education entries, 8 skill categories, 0 projects").

### What's missing or unclear
List anything that couldn't be extracted or looks thin. For example:
- "No GitHub or LinkedIn found — add them to `template/base-cv.yaml` if you want them."
- "No projects found — consider adding personal or open-source work to `source/projects.md`."
- "Technologies not listed for [role] — add them to `source/experience.md` so `/tailor` can match them against job description requirements."

### Next step

> Review the files above — especially the skills list and technologies per role, as these directly affect how well `/tailor` matches job descriptions.
>
> When you're satisfied, run `/validate` to confirm the base template renders correctly.
