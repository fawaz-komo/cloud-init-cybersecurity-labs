# web-proxies

Burp Suite practice against a local Flask app. This is a **desktop VM** (XFCE with autologin) because Burp is a GUI tool.

Run it with `scripts/make-seed.sh web-proxies` from the repo root. General VM setup is in the [top-level README](../../README.md).

## What it sets up

- User `labuser`, logged in automatically to an XFCE desktop (example password in the top-level README: change it before running).
- Packages: `xfce4`, `xfce4-terminal`, `lightdm`, `firefox`, `openjdk-17-jre-headless`, `python3-flask`, `curl`. Needs internet at first boot, and the install is large.
- A Flask app in `/opt/portal/app.py` on port 8000, run as root by `portal.service`.
- Seven task folders under `~/labs/` (lab 0 to lab 6).
- **Burp Suite is not installed.** Lab 0 has the learner download Community Edition themselves, which also keeps Burp out of this repo.

## VM settings

- 2 vCPU and 4 GB RAM or more (my estimate; the desktop plus Burp is heavy).
- A graphical console. The VM boots to the desktop, so the learner needs the VM window or a remote desktop.
- Internet for first boot and for the Burp download.

Task text is meant to be read from a terminal, and labs from lab 0 onward need the desktop. Learners reading `TASK.txt` over SSH still have to switch to the VM console for the browser steps.

## The labs

| Folder | Task |
|---|---|
| `00-install-burp` | Install and launch Burp, confirm its listener on `127.0.0.1:8080`, point the browser at it |
| `01-first-intercept` | Intercept a request and read a custom response header |
| `02-tamper-request` | Change a query parameter in the request |
| `03-hidden-field` | Find a hidden field in a login form |
| `04-site-map` | Find an endpoint that no page links to |
| `05-intruder` | Brute-force the login with the supplied 15-word list |
| `06-decoder` | Decode a cookie value |

The target app is at `http://localhost:8000/`.

## Things to check

- **Firefox may bypass Burp for `localhost`.** The labs use `http://localhost:8000`. Firefox's manual proxy setting normally has `localhost` and `127.0.0.1` in its "No proxy for" box, which sends those requests around Burp. I have not tested this. If Burp shows nothing, clear that box or use Burp's built-in browser. [CONFIRM whether you hit this and how you handled it]
- On Ubuntu 24.04 the `firefox` package is a snap wrapper, so installing it needs snap and network access.
- The Flask app listens on all interfaces and runs as root. Keep the VM off shared networks.
- The app's login password is deliberately weak and sits in the 15-word list in `~/labs/05-intruder/wordlist.txt`. The example is in the top-level README. If you change it in `/opt/portal/app.py`, change the wordlist too, with exactly one match.

## Checked

I ran the Flask app on its own and confirmed each endpoint the labs need: the custom response header, the cookie, the admin-mode preview, the hidden form field, the unlinked `/internal/reports` page, and that exactly one word in the list logs in. I did not run the desktop, Firefox, or Burp. [CONFIRM on a VM]

## Troubleshooting

- Boots to a text login: `lightdm` didn't install. Check `/var/log/cloud-init-output.log`.
- `localhost:8000` refused: `systemctl status portal` and `journalctl -u portal`.
- Burp won't start: confirm Java with `java -version`; the JRE is headless, so use the JAR or Burp's own installer.
