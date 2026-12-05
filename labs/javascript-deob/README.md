# javascript-deob

Seven JavaScript deobfuscation exercises. nginx serves one small page per lab; each page loads a script hidden in a different way.

Run it with `scripts/make-seed.sh javascript-deob` from the repo root. General VM setup is in the [top-level README](../../README.md).

## What it sets up

- User `labuser` (example password in the top-level README: change it before running).
- Packages: `nginx`, `nodejs`, `curl`. Needs internet at first boot.
- Pages in `/var/www/html/lab1/` to `/var/www/html/lab7/`, plus an index page.
- A student `README.txt` in `~/labs/`.
- A login banner that prints `Created by fawaz-komo`.

## Using it

On the VM:

```bash
curl http://localhost/lab1/                       # the page
curl -O http://localhost/lab1/assets/secret.js    # the script to work on
node file.js                                      # run a script
```

To use a browser on your host, forward a host port to the VM's port 80 (VirtualBox: Settings, Network, Port Forwarding). Replace `lab1` with 1 to 7.

## The labs

| Lab | Page | What the script uses |
|---|---|---|
| 1 | `lab1/` | A value left in a readable script |
| 2 | `lab2/` | A minified script that builds a value from an array |
| 3 | `lab3/` | A packer-style `eval` |
| 4 | `lab4/` | `eval(atob(...))` embedded in the page |
| 5 | `lab5/` | String-array obfuscation |
| 6 | `lab6/` | Symbol-only JavaScript (about 15 KB) |
| 7 | `lab7/` | A fake checkout page with an obfuscated script (see below) |

All answers are plain recovered strings.

## Lab 7

The page is a demo checkout (name, card number, expiry, CVV) and its form does nothing on submit. The script is base64 and decodes to code that reads those fields and sends them with `navigator.sendBeacon` to a URL on a `.local` host. A `.local` name doesn't resolve on the public internet, so nothing leaves the VM. Use fake card numbers anyway. [CONFIRM what you want the learner to show for this lab]

## Notes

- Ubuntu's `nodejs` package does not include `npm`, and no beautifier is installed. Learners get `node`, `curl`, and a browser if you forward the port. [CONFIRM which tools the module expects]
- I ran every script with Node and each one decodes to a plain string. Lab 6 prints its string to the console when run.
- The pages mention an "Academy Portal" and a `.local` update host; both are fictional.

## Troubleshooting

- `curl: (7) Failed to connect`: nginx isn't up yet. `systemctl status nginx` and `cloud-init status --wait`.
- `node: command not found`: the package install failed at first boot (no internet).
