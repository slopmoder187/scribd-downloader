# scribd-downloader

Fork of https://github.com/themrsami/scribd-downloader used here to export Scribd documents
without an account. The Chrome extension (manifest v3) and the Python CLI share the same
embed-page printer (`/embeds/<id>/content`).

Run the CLI with `nix run . -- https://www.scribd.com/document/123/Title --format pdf`
(package `scribd-downloader`; Python 3, Selenium, Chromium and chromedriver are supplied by the
flake). `python -m pytest -q` covers the script; the Chrome extension tests run with
`node --test extension/tests/*.test.mjs`.

CI runs on https://hydra.kyouma.net (jobset `scribd-downloader/main` on the `origin`
`https://woof.rip/slopwife/scribd-downloader.git`). Publishes: `origin` (woof.rip, main repo), `upstream`
(`themrsami/scribd-downloader`), GitHub fork `slopmoder187/scribd-downloader` (remote `github`).
