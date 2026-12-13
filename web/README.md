# web/

Rememo AI web app: sign in, browse days, read transcripts, play audio,
export a date range, manage API keys. Browsers cannot talk Bluetooth to the
Pendant, so syncing stays in the Mac app; this site shows what was uploaded.

## Run with Docker (easiest)

From `server/`: `docker compose up --build`, then open http://localhost:3000.

## Run for development

```bash
cp .env.example .env.local   # REMEMO_SERVER_URL=http://localhost:8000
npm install
npm run dev
npm test && npm run lint && npm run typecheck
```

The browser only ever talks to this app; it forwards `/api/v1/*` to the
server with the login token kept in httpOnly cookies. Set
`COOKIE_SECURE=true` when served over https.

Design tokens: `docs/DESIGN_TOKENS.md`. See `web/CLAUDE.md` for conventions.

