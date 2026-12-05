# cloud-init-cybersecurity-labs

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04-E95420.svg)](https://ubuntu.com/)
![Cloud-init](https://img.shields.io/badge/cloud--init-labs-blue)

Six hands-on security labs, each written as a single cloud-init (`#cloud-config`) file for Ubuntu 24.04. Boot a fresh VM with one of the files as its user-data and it builds the lab: a student account, the packages and services the lab needs, and a `~/labs/` folder with the tasks.

Created by Komolafe Fawaz Ayobami ([fawaz-komo](https://github.com/fawaz-komo)).

These are training environments. Several run deliberately weak services and every one gives the student account passwordless `sudo`. Run them only in a throwaway VM on NAT or host-only networking. See [Security notes](#security-notes).

## The labs

| Lab | What the learner works on | Internet needed at first boot | Suggested VM size* |
|---|---|---|---|
| [troubleshooting](labs/troubleshooting/) | Five Linux fixes: port conflict, Python bug, file recovery, a shell script, a wrong install guide | Yes (apt) | 1 vCPU, 1 GB |
| [cryptography](labs/cryptography/) | Shift cipher, encoding, hash cracking, XOR, toy RSA, hidden data in images | No for setup; lab 6 needs a stego tool | 1 vCPU, 1 GB |
| [googledorking](labs/googledorking/) | Search operators against an offline fake search index (`gdork`) | No | 1 vCPU, 1 GB |
| [javascript-deob](labs/javascript-deob/) | Seven obfuscated scripts served by nginx | Yes (apt) | 1 vCPU, 1 GB |
| [network-scripting](labs/network-scripting/) | Python socket and HTTP scripting against local servers | Yes (apt) | 1 vCPU, 1 GB |
| [web-proxies](labs/web-proxies/) | Burp Suite against a local Flask app, on a desktop VM | Yes (apt, then Burp download) | 2 vCPU, 4 GB, graphical console |

*My estimates, not measured. Adjust to your hardware.

## What you need

- A hypervisor. VirtualBox is the tested workflow, but VMware or another Type 2 hypervisor should also work.
- An Ubuntu 24.04 x86_64 Server ISO or cloud image.
- One of `cloud-localds` (package `cloud-image-utils`), `genisoimage`, or `xorriso` to build the seed ISO. `scripts/make-seed.sh` uses whichever it finds.
- `python3` and `openssl` on the machine where you run the script (only needed if you set your own password).

Versions are not pinned. The files install whatever Ubuntu 24.04's repositories offer on the day you boot them.

## Run a lab

1. Build the seed. From the repo root:

   ```bash
   scripts/make-seed.sh troubleshooting --set-password
   ```

   This copies `labs/troubleshooting/troubleshooting.yaml` to `build/troubleshooting/user-data`, writes a `meta-data` file, and builds `build/troubleshooting/seed.iso` with the volume label `cidata`. Replace `troubleshooting` with any lab folder name. Without `--set-password` the example password below is used.

2. Create a fresh Ubuntu 24.04 VM. Use NAT or host-only networking.

3. Attach `seed.iso` as a CD/DVD drive **before the first boot that should run the lab**.

4. Boot. Cloud-init applies the file on first boot only. Wait for it to finish before logging in:

   ```bash
   cloud-init status --wait
   ```

   If the VM already booted once without the seed (for example, right after installing from the ISO), attach the seed, then run `sudo cloud-init clean --logs` and reboot so cloud-init treats it as a first boot.

5. Log in as `labuser` on the VM console. Task files are in `~/labs/`.

To run the file without the script: copy it to a file named exactly `user-data` (the first line must stay `#cloud-config`), create a `meta-data` file containing `instance-id: lab-001` and `local-hostname: lab`, and build an ISO labeled `cidata` from the two. On Multipass: `multipass launch 24.04 --cloud-init labs/<lab>/<lab>.yaml`.

To rerun a lab, start from a fresh VM. Cloud-init will not reapply user-data to a VM it has already configured.

## Example credentials

**These are examples. Change them before you run a lab, and never reuse them anywhere else.**

| Where | Username | Example password |
|---|---|---|
| VM login, all six labs | `labuser` | `ChangeMe-Lab1!` |
| `network-scripting`, web login on port 80 | `webuser` | `ExamplePass-1` |
| `web-proxies`, Flask target app login | `admin` | `welcome1` |

The VM login password is stored in each YAML as a SHA-512 hash, not in plain text. The other two are plain text inside the lab's own script because they are the lab's targets.

- **VM login:** `scripts/make-seed.sh <lab> --set-password` asks for a new password and swaps in a fresh hash. You can set `LAB_PASSWORD` instead of being prompted. To do it by hand, run `openssl passwd -6`, then replace the value on the `password:` line under `chpasswd:` in the YAML.
- **`network-scripting` web login:** the script reads `LAB_WEB_USER` and `LAB_WEB_PASS` from the environment. The service file does not set them, so add them with `sudo systemctl edit netlabs` (an `[Service]` section with `Environment=` lines), then `sudo systemctl restart netlabs`.
- **`web-proxies` app password:** it is part of the exercise. The Intruder lab depends on it being in the 15-word list in `~/labs/05-intruder/wordlist.txt`. If you change it, change it in `/opt/portal/app.py` and in that wordlist, or the lab stops working.

## Security notes

- The student account has `NOPASSWD:ALL` sudo. Anyone who can log in has root.
- Several labs serve intentionally weak apps (`network-scripting` and `web-proxies` bind to all interfaces and run as root). Keep the VM on NAT or host-only networking, not bridged to a network you share.
- **The answers are in the YAML files.** If you give a learner access to this repo, they can read them. The VM also keeps a copy of the user-data under `/var/lib/cloud/`, readable with sudo. For real assessments, move answers out of the lab files before using it.
- Everything here is fictional: organizations, `.local` domains, accounts, and tokens. Nothing is meant to resemble a real site, and the `.local` addresses do not resolve on the public internet.

## Troubleshooting

- **`~/labs` is empty or services are missing:** cloud-init may still be running. Check `cloud-init status --long` and `/var/log/cloud-init-output.log`.
- **Nothing was applied:** the seed was not found on first boot. The ISO needs the volume label `cidata` and must be attached before that boot.
- **YAML rejected:** check with `cloud-init schema --config-file user-data`. The files in this repo validate against cloud-init's published schema.
- **Package install failed:** the VM had no internet at first boot. Fix the network, then start from a fresh VM.
- **Password SSH refused:** none of the files set `ssh_pwauth`. Ubuntu cloud images normally refuse password logins over SSH, so use the VM console or add an SSH key under the user in the YAML.

Each lab folder has its own README with lab-specific notes.

## What has been checked

- All six files parse and validate against cloud-init's JSON schema (no errors).
- Every embedded script compiles.
- Run outside a VM: the `gdork` queries, the four socket servers and the web login in `netlabs.py`, the Flask target app, the JavaScript labs, crypto labs 1, 2, 3, 4, 5 and 7, the `lab_verify` pass/fail states for `pyerror`, `recovery` and `sysinfo`, and the seed script's password swap.
- **Not yet verified on a full VM boot** of these exact files: everything that needs real services or tools, including the nginx and lighttpd checks, the file-recovery lab, `steghide` in crypto lab 6, and Burp with Firefox.

## License and attribution

Released under the MIT License. See [LICENSE](LICENSE).

Created by Komolafe Fawaz Ayobami ([fawaz-komo](https://github.com/fawaz-komo)). If you reuse or adapt these labs, keep the copyright notice in LICENSE.
