# Prompt 01: Repo structure and instruction files

Paste this into Claude Code (plan mode first), run from the repo root.

```
Read CLAUDE.md, README.md and MULTIPLATFORM_PLAN.md (move it to docs/ if it is still in the repo root) and docs/START_HERE.md fully before changing anything.

Context: this repo holds a working Mac tool (Python package pendant/) that syncs a Pendant over BLE. We are turning it into a multi-platform product called Rememo AI: cloud server, web app, Mac uploader, Flutter mobile app (iOS and Android). The client approved this scope. The Hard Safety Rules in CLAUDE.md Section 4 still apply to everything.

Do this on branch rememo-multiplatform (create it if missing). Do NOT modify or move pendant/, proto/, tests/ or the .command launchers.

1. Create folders server/, web/, mobile/ with a short README.md each (what lives here, how to run, "not built yet" for now). Keep docs/ for plans and docs/wireframes/ for images.

2. Update the root CLAUDE.md:
   - Keep every existing section. In Section 3, add a line under the heading: "These non-goals describe the original Mac tool. They are superseded for Rememo AI by Section 12."
   - Add "## 12. Rememo AI multi-platform scope" containing: product name, one-paragraph goal, the architecture (Pendant to Mac/iOS/Android uploader to cloud API to storage and transcription to web app), the stack decisions (FastAPI, PostgreSQL, Redis and RQ, S3 compatible storage, faster-whisper, Next.js, Flutter), the repo layout, a statement that Section 4 safety rules apply to all platforms, the rule "never send any Pendant command outside the allowlist in pendant/protocol.py", and the rule "no Limitless branding".
   - Add a short "Phase status" list for steps 1 to 6 from docs/START_HERE.md, all unchecked except step 1.

3. Create server/CLAUDE.md, web/CLAUDE.md and mobile/CLAUDE.md. Each: stack, folder conventions, how to run and test (commands), code style, what never to do (secrets in code, public buckets, new Pendant commands), and a pointer to the root CLAUDE.md. server: Python 3.12, FastAPI, SQLAlchemy 2, Alembic, pytest, ruff. web: Next.js App Router, TypeScript strict, Tailwind, TanStack Query, design tokens from docs/START_HERE.md Section 5. mobile: Flutter, flutter_blue_plus, a PendantTransport abstraction for all BLE, drift for the local queue, flutter analyze must be clean.

4. Extend .gitignore: .env, .env.*, !.env.example, data/, .venv/, __pycache__/, node_modules/, .next/, build/, .dart_tool/, ios/Pods/, android/.gradle/, *.keystore, *.jks, minio-data/, pgdata/.

5. Create docs/DESIGN_TOKENS.md from START_HERE Section 5.

6. Make small, separate commits with clear messages. Do not push. When done, show me git log --oneline and the new tree (depth 2).
```
