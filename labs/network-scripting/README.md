# network-scripting

Practice writing Python network scripts against servers running on the VM: four raw TCP services on ports 2000 to 2003 and a small website on port 80. One Python file, `netlabs.py`, runs all of them as a systemd service.

Run it with `scripts/make-seed.sh network-scripting` from the repo root. General VM setup is in the [top-level README](../../README.md).

## What it sets up

- User `labuser` (example password in the top-level README: change it before running).
- Packages: `python3-requests`, `python3-bs4`, `python3-scapy`, `tcpdump`. The file runs `package_update: true`, so it needs internet at first boot.
- `/opt/netlabs/netlabs.py` (mode 0700, root) and `netlabs.service`, enabled and started at boot.
- A login banner that prints `Created by fawaz-komo`.

There are **no task files** in this lab. The instructions a learner sees are not in the YAML. [CONFIRM how the tasks are delivered, or add a `~/labs/` folder like the other labs]

## What each service does (read from `netlabs.py`)

| Port | Behavior |
|---|---|
| 2000 | Sends a random token. The client must send it back exactly. Ten correct echoes within 15 seconds returns the access phrase. A wrong echo resets the count. |
| 2001 | Fails about 40% of the time (closes empty, or resets the connection). Ten successes within 15 seconds returns the phrase, so the client needs retries. |
| 2002 | Sends a response of unknown length (3 to 12 KB) in chunks, then closes. The phrase is at the end. |
| 2003 | A five-question quiz (three socket questions, two arithmetic). All correct returns the phrase. |
| 80 | A small site with nine pages, a link to a hidden archive page, and a login form with a CSRF token and session cookie. The dashboard after login shows a phrase. |

Counts are tracked per client IP address.

## Changing ports and the web login

`netlabs.py` reads these environment variables. The service file doesn't set them, so the defaults below apply unless you add them:

| Variable | Default |
|---|---|
| `LAB_PORT_BASE` | `2000` |
| `LAB_WEB_PORT` | `80` |
| `LAB_WEB_USER` | `webuser` (example) |
| `LAB_WEB_PASS` | `ExamplePass-1` (example: change it) |

To set them: `sudo systemctl edit netlabs`, add

```ini
[Service]
Environment=LAB_WEB_USER=yourname
Environment=LAB_WEB_PASS=something-else
```

then `sudo systemctl restart netlabs`. Never reuse the example password anywhere else.

## Notes

- The service binds to all interfaces and runs as root. Keep the VM on NAT or host-only networking.
- The script is readable by anyone with sudo, which includes the student. If you use this as an assessment, learners can read the answers there.
- I ran all four socket services and the web login in a test environment with the default credentials and each returned its phrase. I did not test it as a systemd service on a VM.

## Troubleshooting

- `Connection refused` on 2000 to 2003 or 80: `systemctl status netlabs` and `journalctl -u netlabs`.
- Port 80 in use: another web server is installed. Stop it, or set `LAB_WEB_PORT`.
- Scripts can't import `requests` or `bs4`: the package install failed at first boot.
