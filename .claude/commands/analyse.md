Analyse fit between a job description and your source files.

The job description is provided as input: $ARGUMENTS

## What this does

Reads the job description and your source files and produces a fit report — required skills matched, gaps flagged, seniority assessed. No files are created or modified.

Use this to quickly screen a role before deciding whether to run `/tailor`.

---

## Step 1: Read source files

Read:
- `source/experience.md`
- `source/skills.md`
- `source/education.md`
- `source/projects.md`

---

## Step 2: Parse the job description

Extract from `$ARGUMENTS`:
- Company name and role title
- Required skills, tools, and technologies (hard requirements)
- Preferred/nice-to-have skills (soft requirements)
- Years of experience expected
- Seniority level signals (IC vs lead, scope of ownership, etc.)
- Domain or industry signals (e.g. fintech, ML infra, growth)
- Keywords that should appear in the CV

---

## Step 3: Match against source

For each requirement in the job description, check whether it's covered in the source files. Produce three lists:

**Matched** — requirement present in source, with context:
> Python (expert) - confirmed in skills.md and used across all roles

**Gaps — hard** — requirement not present in source at all:
> Terraform - not in skills.md or any role. Flag before applying.

**Gaps — soft / near-miss** — present but not identical:
> Kubernetes - not listed, but Docker and CI/CD are. Partial match.
> 5+ years ML experience - source shows ~3 years. Seniority gap.

---

## Step 4: Fit summary

Produce a plain-language summary:

- Overall fit: strong / moderate / weak — and why
- The 2-3 strongest signals from your background for this role
- The 2-3 biggest gaps or risks
- A recommendation: worth tailoring / borderline / likely not a match

---

## Step 5: Prompt

> To generate a tailored CV for this role, run:
> ```
> /tailor [paste the same job description]
> ```
