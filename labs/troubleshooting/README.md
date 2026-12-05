# troubleshooting

Five Linux troubleshooting tasks on one Ubuntu 24.04 VM. A helper, `lab_verify`, checks each fix.

Run it with `scripts/make-seed.sh troubleshooting` from the repo root. General VM setup is in the [top-level README](../../README.md).

## What it sets up

- User `labuser` (example password in the top-level README: change it before running).
- Packages: `nginx`, `python3`, `lsof`, `curl`. Needs internet at first boot.
- Task files under `~/labs/`, one folder per task.
- `/usr/local/bin/lab_verify`, the checker.
- A login banner that prints `Created by fawaz-komo`, and an emptied MOTD.

## The tasks

| Folder | Task | What was set up |
|---|---|---|
| `01-webserver` | The company site is down. Restore it. | `dev-test-server.service` runs a Python `http.server` on port 80 and is ordered before nginx, so nginx cannot bind. |
| `02-python-error` | `greet.py` won't run. Fix it. | The script concatenates a string and an integer. It is also written without the execute bit. |
| `03-recovery` | Recover a deleted report. | At first boot the PDFs `PenTestReport.pdf`, `Scope.pdf` and `Notes.pdf` are generated in `~/Documents/Penetration_Test`, deleted with `rm -rf`, and the generator script is removed. |
| `04-sysinfo` | Write `sysinfo.sh`. | Nothing pre-built. The task sets the output format. |
| `05-lighttpd` | Get lighttpd serving a page from a guide that doesn't fit this system. | `GUIDE.txt` assumes an interface named `enp0s3` and tells the reader to `kill -9` a PID. The learner installs lighttpd, so this task needs internet. |

## Checking a fix

```bash
lab_verify webserver     # nginx running, holds port 80, serves the company page
lab_verify pyerror       # greet.py executable, runs, prints the name and age
lab_verify recovery      # report exists, is a PDF, and is the original
lab_verify sysinfo       # sysinfo.sh present, executable, correct first line, runs both ways
lab_verify lighttpd      # lighttpd running, listening on a port, returns HTTP 200
```

Each prints `VERIFY:<NAME>-PASSED` or `VERIFY:FAILED - <reason>`. The script calls `sudo ss`, so it works for `labuser` because of the passwordless sudo.

## Notes from reading the files

- `dev-test-server.service` is **enabled**, so after a reboot the rogue server starts again and takes port 80. A learner who only kills the process will see the problem return. Say in your own instructions whether that is intended. [CONFIRM]
- `lighttpd` defaults to port 80. If nginx holds port 80 when the learner starts lab 5, lighttpd will clash. The verifier accepts lighttpd on any port, so either fixing lab 1 first or moving lighttpd works.
- Lab 3 deletes the files from the live filesystem right after writing them. The file doesn't install a recovery tool or say which one to use. A carving tool such as `foremost` is the usual choice, but whether recovery works depends on the VM's filesystem and disk layout. [CONFIRM which tool you intended and that it recovers the file on your VM]
- Lab 4's required first line is `LAB SYSTEM INFO v1`.
- The verifier's checks are exact. For `sysinfo` it looks for the hostname, the output of `uname -r`, the text `ubuntu` or `linux`, and the current year.

## Troubleshooting

- `lab_verify: command not found`: first boot hasn't finished. Run `cloud-init status --wait`.
- `~/labs` missing a folder: the task files are written after the user is created. If a folder is absent, check `/var/log/cloud-init-output.log`.
- Lab 1 shows nginx failed to start at boot: that's the setup, not a fault.
