# Prompt 05: Web app MVP

Needs the server running locally and screenshots in docs/wireframes/.

```
Read CLAUDE.md (Section 12), web/CLAUDE.md, docs/DESIGN_TOKENS.md and look at docs/wireframes/w1-day.png and w2-export.png. The server's OpenAPI is at http://localhost:8000/openapi.json.

Build the web app in web/ with Next.js (App Router), TypeScript strict, Tailwind, TanStack Query. Product name: Rememo AI. Use the design tokens, Inter font, and the layouts from the wireframes. Wireframes are mid fidelity: keep the structure, polish the details. Responsive: sidebar collapses on narrow screens, works at phone width.

Types and API: generate TypeScript types from the server OpenAPI with openapi-typescript, wrap calls in one small typed client. Auth: login and register pages, tokens in httpOnly cookies via Next route handlers (never localStorage), automatic refresh, redirect to login when unauthenticated.

Pages:
- /login, /register
- / (Day view): date navigation (previous, next, date picker), search box, list of conversations for the day (time range, duration, title, transcript preview, upload and processing status), selected conversation detail with audio player (wavesurfer.js), clickable transcript lines that seek the audio, current line highlighted, buttons Download audio and Download transcript (.md).
- /export: from and to dates, format (md, txt, json, combined wav), Create export, recent exports with status and Download.
- /devices: each device, last seen, last sync, battery and storage when known.
- /api-keys: list, create (show key once with copy button), revoke, plus a curl example.
- /settings: transcription language, keep-audio retention, delete cloud data (with confirmation).

Quality: real buttons and labels, visible focus states, 4.5:1 text contrast, loading and empty and error states for every list, no layout shift when audio loads. Audio and downloads go only through the server's signed URLs.

Tests: Vitest for the API client and date helpers, Playwright smoke test for login, day view and export against the local server. Run lint, typecheck and tests and report. Add web/README.md. Commit in small steps; do not push.
```
