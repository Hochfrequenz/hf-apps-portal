# hf-apps-portal

The landing page at **https://hochfrequenz.app**: one static page that links the HF-Apps
(AHB-Tabellen, Entscheidungsbaumdiagramme, Fristenkalender, MaKo-Prozesse, Bedingungsbaum), each
in its own colour.

It is also the **Auth0 Tenant Login URI** of `auth.hochfrequenz.de`
(`https://hochfrequenz.app/login`; every path serves the page). When a user reopens a stale
Universal Login URL (`/u/login?state=…` from a bookmark, a restored tab or the back button), the
login transaction behind it is gone and Auth0 cannot tell which app it belongs to. Without a
tenant login URI it shows its generic *"Oops!, something went wrong"* page; with it, the user
lands here and starts a fresh login from the app of their choice.

## Layout

| Path | What |
| --- | --- |
| [`site/`](site/) | The page: `index.html` (HTML + inline CSS, no JavaScript) and the logo |
| [`docker/nginx.conf`](docker/nginx.conf) | Routes, `/healthz`, security headers |
| [`Dockerfile`](Dockerfile) | `nginx-unprivileged` plus the files above; no build step |

## Run locally

```bash
docker build -t hf-apps-portal .
docker run --rm -p 8080:8080 hf-apps-portal
```

Then open http://localhost:8080. Without Docker, `python3 -m http.server -d site 8080` shows the
page too (without the nginx routes and headers).

## Release and deploy

1. Merge to `main`. CI builds the image and smoke-tests it read-only, as the platform runs it.
2. Publish a GitHub release (`vX.Y.Z`). `publish-image.yml` pushes
   `ghcr.io/hochfrequenz/hf-apps-portal:vX.Y.Z` and prints the tag-and-digest line in the run
   summary.
3. Pin that line in
   [`hf-apps-collection/stacks/portal/compose.yaml`](https://github.com/Hochfrequenz/hf-apps-collection/tree/main/stacks/portal).
   Dockhand deploys it within a few minutes.

## Adding an app

One more `<li>` in `site/index.html`, plus a colour class next to the others in its `<style>`
block (`--c` the app's colour, `--d` a darker tone of it for the arrow).
