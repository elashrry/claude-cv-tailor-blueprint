Tailor my CV for a job application.

The job description is provided as input: $ARGUMENTS

## Pipeline

### 1. Parse the job description
From the job description, extract:
- **Company name** — used for folder naming
- **Role title** — used for folder naming
- Normalise both: lowercase, hyphens, no spaces, no punctuation
- Folder name format: `company-role-title` (e.g. `stripe-senior-backend-engineer`)

### 2. Create the application folder
```
applications/[company-role]/
```
If it already exists, continue — do not overwrite existing files.

### 3. Save the job description
Write the raw job description to `applications/[company-role]/jd.md`.

### 4. Read source material
Read all of the following:
- `source/experience.md`
- `source/skills.md`
- `source/education.md`
- `source/projects.md`
- `template/base-cv.yaml` (for structure reference)

### 5. Analyse — before writing anything
- Identify required skills, tools, seniority level, and keywords from the job description
- Match each requirement against the source files
- **Flag explicitly** anything in the job description not present in source files:
  > "Terraform required — you have Pulumi. Flagging."
  > "5+ years ML experience required — your source shows 3 years. Flagging."
- List all flags before generating the CV

### 6. Generate the tailored CV
Write `applications/[company-role]/cv.yaml` with:
- A tailored `headline` matching the role's framing
- A tailored `summary` section (2–3 sentences) written for this specific role
- Experience bullets rewritten and reordered to emphasise what this role values
- Only skills from `source/skills.md` that are relevant to this role
- Projects included only if they add signal for this role
- Valid RenderCV YAML (schema: `cv`, `design`, `locale`, `settings`)
- In the `settings.render_command` block, set:
  ```yaml
  settings:
    render_command:
      dont_generate_markdown: true
      dont_generate_html: true
      dont_generate_typst: true
      dont_generate_png: true
  ```

**Hard rules — never break:**
1. Only use information present in the source files. Do not invent, infer, or extrapolate.
2. Do not add tools or skills not in `source/skills.md`.
3. Every bullet must be something that can be defended in a technical interview.
4. Never silently substitute — if the job description requires Terraform and you have Pulumi, flag it, do not swap.

### 7. Render
Run:
```bash
uv run rendercv render applications/[company-role]/cv.yaml
```

RenderCV writes output relative to the input YAML's directory, so the PDF will be at:
`applications/[company-role]/rendercv_output/[FirstName]_[LastName]_CV.pdf`

### 8. Report
After rendering, output:
- Render status (success / errors)
- Path to the PDF
- List of all flags raised in step 5
- Any bullet points that deserve a second look before submitting
