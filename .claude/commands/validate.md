Validate that the base CV template renders correctly, then let the user pick a theme.

## What this does

Renders `template/base-cv.yaml` across all 5 available themes and confirms it produces a clean PDF. Run this after `/import`, and any time you manually edit source files or the base template.

---

## Step 1: Render the base template

```bash
uv run rendercv render template/base-cv.yaml
```

---

## Step 2: Handle errors

If the render fails, read the error output carefully and fix `template/base-cv.yaml`. Common issues:

| Problem | Fix |
|---------|-----|
| Date not a string | Wrap in quotes: `"2023-04"` |
| Mixed entry types in a section | Each section must use one entry type only |
| Missing required field | Add the field or remove the entry |
| Invalid field name | Check against the RenderCV v2.7 schema |

Fix and re-run until the render succeeds.

---

## Step 3: Render all 5 themes

Once the initial render succeeds, render the template once for each available theme by temporarily patching the `theme` field in `template/base-cv.yaml`. For each theme, run:

```bash
uv run rendercv render template/base-cv.yaml
```

Do this sequentially for all 5 themes. Move or rename each output folder so the PDFs are not overwritten — use `template/rendercv_output_[theme]/` as the destination for each run. If a theme render fails, note it and continue with the rest.

The 5 themes to render:
- `classic`
- `moderncv`
- `sb2nov`
- `engineeringresumes`
- `engineeringclassic`

After all renders, restore `template/base-cv.yaml` to its original theme (or the first theme that succeeded, if it had none set).

---

## Step 4: Present the theme options

Output the following, replacing `[status]` with `rendered` or `failed`:

```
Theme previews ready. Open the PDFs and pick the one you want:

1. classic              — template/rendercv_output_classic/
2. moderncv             — template/rendercv_output_moderncv/
3. sb2nov               — template/rendercv_output_sb2nov/
4. engineeringresumes   — template/rendercv_output_engineeringresumes/
5. engineeringclassic   — template/rendercv_output_engineeringclassic/

Reply with the number or name of the theme you want to use.
```

For any theme that failed to render, mark it as `(failed — not available)` and omit the path.

---

## Step 5: Apply the chosen theme

When the user replies with a number or theme name, update `template/base-cv.yaml` so the `design.theme` field is set to the chosen theme. Confirm:

> Theme set to `[theme]` in `template/base-cv.yaml`. This will be used as the default for all future `/tailor` runs.

On failure, report what was broken and what was fixed. If issues couldn't be resolved automatically, list what the user needs to fix manually.
