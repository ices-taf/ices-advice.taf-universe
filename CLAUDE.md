# ices-advice.taf-universe

Publishes TAF assessment code from private repos in `ices-taf` to `ices-advice`.

- `repos.json` lists the stocks. A push that changes it runs `publish-advice.yml`
  (reusable `ices-tools-prod/workflows/publish-advice-code.yml@v1`), which cleans each
  source repo (no git history, no data unless `safe`) and force pushes it to
  `ices-advice/{repo_name}`.
- `publish-after-date.yml` runs daily at 10:00 UTC (and on push) and makes a target repo
  public once its `publish_after_utc` has passed.
- `published_commits.json` is the manifest the workflow commits after publishing. Never
  edit it by hand.
- `head_repos.json` / `publish-head.yml` is a separate path that copies HEAD as-is (no
  cleaning) to a public repo straight away. It is for special requests, not normal stocks.

## repos.json entries

```json
{
  "repo_name": "2026_whg.27.6a",
  "publish_after_utc": "2026-10-30 08:00",
  "repos": [
    { "name": "2026_whg.27.6a_assessment" }
  ]
}
```

- `repo_name`: `{year}_{stock}`, the name of the repo in `ices-advice`
- `publish_after_utc`: `"YYYY-MM-DD HH:MM"` in UTC, after which the repo becomes public.
  Use 08:00 on the release day: the daily run at 10:00 UTC then makes it public.
  Publishing a little early is not a problem.
- `repos[]`: source repos in `ices-taf`, usually `{year}_{stock}_assessment`, with optional
  - `subdir`: folder holding the TAF analysis, if not the repo root
  - `safe`: `true` if `boot/initial/data` can be published
  - `run`: currently forced to `false`

## Adding stocks

**Every repo must pass the code check before it goes in `repos.json`.** Assessors often
create the repo from a template long before they push their code, and a skeleton must
not be published.

1. Edit the settings at the top of `release_stocks.R`: `year`, `release_date` and
   `stocks` (stock codes, `*` is a wildcard, e.g. `nep.fu.*`).
2. Run the report (needs `gh auth status` with read access to `ices-taf`):

   ```sh
   Rscript release_stocks.R
   ```

3. Check the report. `status` comes from counting functional lines (not blank, comments,
   `library()`, `taf.boot()`, `mkdir()` etc.) in the scripts the workflow keeps:
   - `publish`: has real code, at least `min_code_lines` (20). Only these may be added.
   - `template`, `no code`, `empty`: a skeleton. Do not add it; tell the user which
     stocks are missing code so the assessor can push it.
   - `scripts_not_published > 0`: there is code the workflow would drop (outside the
     root, `boot/` or `bootstrap/`). It may need a `subdir`; look at the repo.
   - `in_repos_json` / `in_target_org`: already listed or already published.
   - "no {year} repo found for: ...": a requested stock has no repo in `ices-taf`.
4. Add the passing stocks. This appends them to the end of `repos.json` and leaves the
   existing entries as they are:

   ```sh
   Rscript release_stocks.R --apply
   git diff repos.json
   ```

5. Adding an entry by hand (a single stock, a second source repo in a set, a `safe` or
   `subdir` setting) is fine, but run the report with `stocks` narrowed to that stock
   first and confirm it is `publish`.
6. Commit `repos.json` and the `release_stocks.R` settings, e.g.
   "Add 15 stocks for the 2026-10-30 advice release". Push to `main` only when the user
   asks: the push starts publishing.
7. The workflow then commits "Update published commit manifest" and posts to Teams, so
   `git pull` before any further change.

## Conventions

- Commit messages and pull requests are succinct. A commit message is a single subject
  line: no description body and no Co-Authored-By trailer.
- `keepalive.yml` is run by hand from the monthly Teams reminder
  (`keepalive-reminder.yml`). Never automate the empty commit.
- `.gitattributes` normalises line endings to LF, as the checkout on WSL writes CRLF.
- `repos.R` was a one-off backfill of 2024/2025 stocks; use `release_stocks.R`.
