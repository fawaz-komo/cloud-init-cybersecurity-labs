# cryptography

Seven small cryptography exercises. Everything is static files under `~/labs/`; no services run and the YAML installs no packages.

Run it with `scripts/make-seed.sh cryptography` from the repo root. General VM setup is in the [top-level README](../../README.md).

## What it sets up

- User `labuser` (example password in the top-level README: change it before running).
- Seven folders, each with a `TASK.txt` and the lab's input files. Four of the files are JPEG images, stored base64-encoded in the YAML and decoded by cloud-init when it writes them.
- A login banner that prints `Created by fawaz-komo`.

## The labs

| Folder | Task |
|---|---|
| `01-alice` | Decrypt a message with a shift cipher. The shift is given in the task. |
| `02-encoded` | A message that is encoded, not encrypted. Reverse it. |
| `03-digest` | Crack an unsalted hash and a salted hash using the supplied wordlist. |
| `04-xor` | Decrypt a hex-encoded XOR message. The key is in `keynote.txt`. |
| `05-rsa` | Decrypt a message encrypted one character at a time with a very small RSA key. |
| `06-image` | An image hides a file. Find the passphrase, extract it. |
| `07-anomaly` | Three photos look the same. One carries extra data. |

## What learners need

The labs run on a stock Ubuntu Server for most of it: `python3`, `base64`, `xxd`, `md5sum`, and `openssl`.

- **Lab 6 needs a steganography tool.** The task wording ("extract the hidden file", "passphrase") and the memo point to `steghide`. The YAML doesn't install it, so learners need `sudo apt install steghide` with internet, or you add it to the file's `packages:` list. [CONFIRM the tool you built the image with]
- **Lab 7** can be solved with `strings`, `tail`, `xxd`, or `binwalk`. `strings` comes from `binutils`, which a minimal Ubuntu Server may not include. [CONFIRM which tool you expect and whether it is present on your base image]

## Instructor notes (spoilers: how each lab is built, no answers)

- Lab 1: a plain lowercase shift cipher.
- Lab 2: the message is wrapped in more than one encoding layer.
- Lab 3: the unsalted file is a plain MD5. The salted file is `user:salt$digest` where the digest is `md5(salt + password)`. Both passwords are in the supplied wordlist. The usernames in the files (`staff-admin`, `staff-ops`) do not affect the digest.
- Lab 4: repeating-key XOR with a short printable key.
- Lab 5: the textbook toy key (`n = 3233`, `e = 17`, `d = 2753`). Each ciphertext number decrypts to one character.
- Lab 6: the passphrase is hinted by `memo.txt` and by the shift used in lab 1.
- Lab 7: photos 1 and 3 are byte-identical. Photo 2 has plain text appended after the JPEG end marker.

## Verified

I solved labs 1, 2, 3, 4, 5 and 7 from the extracted files without hints. I did not test lab 6: `steghide` wasn't available where I tested. [CONFIRM by extracting the file yourself]

## Troubleshooting

- A lab folder is missing images: the image files are written after the user exists, so wait for `cloud-init status --wait`.
- `steghide: command not found`: see above.
