# googledorking

Practice with search operators (`site:`, `intitle:`, `filetype:` and so on) without touching the real internet. A small Python tool, `gdork`, searches a fake index of ten invented pages.

Run it with `scripts/make-seed.sh googledorking` from the repo root. General VM setup is in the [top-level README](../../README.md).

## What it sets up

- User `labuser` (example password in the top-level README: change it before running).
- `/usr/local/bin/gdork`, a standalone Python 3 script. No packages needed, and no internet.
- `/opt/dork/index.json`: ten fake pages across three invented organizations on `.local` domains.
- `/opt/dork/cached.json`: one fake cached page.
- Eight task folders under `~/labs/`, plus a student `README.txt`.
- A login banner that prints `Created by fawaz-komo`.

## Using gdork

```bash
gdork 'site:example.local login'
gdork 'intitle:"index of" filetype:sql'
gdork 'cache:example.local/config'
```

Supported: `site:`, `intitle:`, `inurl:`, `filetype:`, `intext:`, `cache:`, quoted phrases, free words. The tool prints title, URL, type and a snippet for each hit.

## The labs

| Folder | Operator practised |
|---|---|
| `01-site-operator` | `site:` |
| `02-filetype-operator` | `filetype:` |
| `03-intitle-operator` | `intitle:` |
| `04-combined-gov-pdf` | `site:` + `filetype:` + keyword |
| `05-sql-dump-directory` | `intitle:` + `filetype:` |
| `06-cache-operator` | `cache:` |
| `07-wildcard-operator` | `intitle:` with `*`, `site:`, keyword |
| `08-four-operators` | four operators at once |

## Things to know

- **It is a mock, not Google.** `OR` and `*` are accepted in a query but have no effect on which pages match. `site:` is a substring match on the domain. `cache:` only knows the single entry in `cached.json`.
- **A VM login password was added.** The original file locked the account and relied on the platform for access. For a standalone VM that means nobody can log in at the console, so this file now sets the same example password as the other labs. Change it before running.
- I ran each lab's natural query. Labs 1, 2, 4, 5, 7 and 8 each return exactly one page, and lab 6's `cache:` query returns the cached page. Lab 3 is the exception: `intitle:"index of" intitle:admin` returns two pages (`Index of /admin` and `Index of /reports/admin`, the latter being lab 8's target), while the exact phrase `intitle:"index of /admin"` returns one. [CONFIRM that's intended]
- The organizations are invented. [CONFIRM none matches a real organization]

## Troubleshooting

- `gdork: command not found`: first boot hasn't finished (`cloud-init status --wait`).
- `FileNotFoundError` on `/opt/dork/index.json`: cloud-init didn't write the data files; check `/var/log/cloud-init-output.log`.
