# KCScores

Phone-first golf team scoring PWA (formerly "Fourball", which survives in file names).
Static site with no build step. Data is live in Supabase. See README.md for features and setup.

## Workflow
- This repo is the source of truth. The Claude design artifact is for mockups only; don't copy files from it over the repo.
- Work on a branch and open a PR. Never push to `main`: Cloudflare Workers Builds deploys it to players' phones.
- Keep diffs small and don't reformat unrelated code.

## Layout
- `Fourball.dc.html`: the whole app. The markup template is inside `<x-dc>`; the logic is `class Component extends DCLogic` in the `data-dc-script` block, with `SB_URL` and `SB_KEY` above it.
- `support.js`: generated runtime. Do not edit.
- `_ds/`: design-system styles. Use its CSS variables rather than hard-coded values.
- `sw.js`: service worker, network-first for the app's own files.
- `supabase/*.sql`: run by hand in the Supabase SQL Editor. Nothing applies them on deploy.

## Rules
- Line endings are mixed: `Fourball.dc.html`, `README.md` and `supabase/setup.sql` use CRLF. Preserve each file's endings, or the diff touches every line.
- Bump `VERSION` in `sw.js` only when adding or renaming files in its `FILES` list. "Update ready" detects a changed page by itself.
- Never make the app reload on its own; someone may be mid-hole.
- For a schema change, update `setup.sql` and add a separate re-runnable migration file. Say in the PR what to run and whether it must run before the merge.
- Local copies and previews use the live Supabase database. Don't create, edit or delete events, players or scores while testing without asking.
- Add files that shouldn't be served publicly to `.assetsignore`.

## Checks
There is no test suite. Check the app script's syntax with:

    sed -n '/data-dc-script/,/<\/script>/p' Fourball.dc.html | sed '1d;$d' > /tmp/app.js && node --check /tmp/app.js

To run it: `npx serve .`, then open `/Fourball.dc.html` at phone width.
