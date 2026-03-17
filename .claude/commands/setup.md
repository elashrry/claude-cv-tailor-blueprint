Check and install the prerequisites for this project.

## What this does

Verifies that `uv` is available and installs the Python dependencies (RenderCV). Run this once when setting up the project on a new machine.

This command only touches the environment — it does not read or write any CV content.

---

## Step 1: Check for uv

```bash
which uv
```

If `uv` is not found, tell the user to install it and stop:

> `uv` is not installed. Install it with:
> ```bash
> curl -LsSf https://astral.sh/uv/install.sh | sh
> ```
> Or on macOS: `brew install uv`
>
> Then re-run `/setup`.

---

## Step 2: Install dependencies

```bash
uv sync
```

---

## Step 3: Verify RenderCV

```bash
uv run rendercv --version
```

Report the installed version. If this fails, report the error and stop.

---

## Step 4: Report and next step

If everything succeeded:

> Setup complete. RenderCV [version] is ready.
>
> Next: run `/import [paste your CV here]` to populate your source files from your existing CV.
