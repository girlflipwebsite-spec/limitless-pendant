# web/ instructions

Read the root `CLAUDE.md` first (Section 4 safety rules and Section 12 Rememo AI scope apply here).

## Stack

Next.js (App Router), TypeScript (strict), Tailwind CSS, TanStack Query. Font Inter.

## Folder conventions

- `src/app/`: routes (App Router). `src/components/`: reusable UI. `src/lib/`: API client, helpers. `src/hooks/`: TanStack Query hooks.
- All server data goes through one typed API client in `src/lib/`. No `fetch` scattered in components.
- Design tokens (colors, radius, touch targets) come from `docs/DESIGN_TOKENS.md`. Define them once as Tailwind theme values, never hard-code hex values in components.
- Wireframes are in `docs/wireframes/` (`w1-day.png`, `w2-export.png`).

## How to run and test

```bash
npm install
npm run dev          # local dev server
npm run lint
npm run typecheck    # tsc --noEmit
npm test
npm run build
```

(Commands become real as the app is built; keep this list accurate.)

## Code style

- `strict` TypeScript, no `any`, no unchecked non-null assertions.
- Server components by default, client components only when needed.
- Touch targets at least 44px. Accessible labels on every control.
- Auth tokens are never stored in `localStorage`; use httpOnly cookies.

## Never do

- Put secrets in code or commit `.env` files (only `.env.example`).
- Expose API keys or signed URLs in logs or error messages.
- Add any Pendant, BLE or device-control code. The web app only talks to the cloud API.
- Use Limitless name, logo or copied assets.
