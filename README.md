# file-safe

file-safe is a file integrity monitor (FIM) for Windows. It records a fingerprint (SHA-256 hash) of every file in the folders you choose, then tells you when any of those files are added, removed or changed. It's a command-line tool written in Go, aimed at people who want to know when something on their own machine has been altered without their knowledge.

> **Status:** early development. Nothing below works yet; this README describes what v1 will do.

## How it works

1. **Baseline.** `filesafe init` walks the folders you pick and saves each file's path, size, modified time and SHA-256 hash.
2. **Scan.** `filesafe scan` hashes the folders again and compares them with the baseline. Any file that was added, removed or changed is reported.
3. **Review.** If a change was expected (you installed an update, say), `filesafe accept` updates the baseline so it stops being reported.

A hash changes if even one byte of a file changes, so any edit to a file's contents is detected, however small. Changing only a file's modified time is not reported.

## Threat model

### What file-safe catches
- Files added, removed or modified in monitored folders **after the baseline was taken**, by malware, another user or a program behaving badly.
- Changes in places attackers commonly use to keep access to a machine or redirect traffic, such as the Startup folders, scheduled tasks and the `hosts` file (used for DNS hijacking).
- Edits to the baseline file itself, once tamper protection is added (it's planned, not built).

### What file-safe does not catch
- **Anything already present when the baseline was taken.** A baseline records the current state as "known good". If the machine was already compromised, the compromise is recorded as normal. For the strongest guarantee, take the baseline on a freshly installed system.
- **An attacker with administrator rights.** Someone with admin access can modify or replace file-safe itself, its baseline and its signing key. file-safe raises the bar but cannot defend against this. Keeping an offline copy of the baseline (e.g., on a USB drive) helps you detect it afterwards.
- **Malware that never touches the disk.** Code that runs only in memory, or that hides in the registry, does not change any monitored file.
- **Whether a change is malicious.** file-safe reports *that* a file changed, not *why*. Deciding whether a change is legitimate is up to you.
- **Changes between scans, when real-time watching isn't running.** Until then, a file changed and changed back between two scans goes unnoticed.

## Planned commands

```text
filesafe init [folder...]     Create a baseline of the given folders (or those in the config)
filesafe init --system        Create a baseline of Windows locations attackers commonly target
filesafe scan                 Compare the folders with the baseline and report changes
filesafe accept [path]        Accept reviewed changes into the baseline (all, or one file)
filesafe watch                Watch the folders and report changes as they happen
filesafe export <dest>        Copy the baseline and its signature elsewhere (e.g., a USB drive)
filesafe help                 Show help
```

Exit codes for `scan`: `0` no changes, `1` changes found, `2` error, `3` baseline failed verification.

Example of planned output:

```text
> filesafe scan
ADDED      C:\Users\me\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup\evil.bat   HIGH
MODIFIED   C:\Windows\System32\drivers\etc\hosts                                               HIGH
REMOVED    C:\Users\me\Documents\notes.txt

3 changes (2 high). Run "filesafe accept" after reviewing.
```

## Features

### MVP (v0.1)
- [ ] `init`: baseline a folder with SHA-256 hashes
- [ ] `scan`: report added, removed and modified files
- [ ] Baseline saved as JSON

### Planned for v1.0
- [ ] Config file and regex ignore list (for noisy files such as `.log`)
- [ ] Faster rescans that skip unchanged files
- [ ] `accept` to approve reviewed changes
- [ ] JSON output for scripts and logs
- [ ] `--system` preset: `hosts`, Startup folders, scheduled tasks
- [ ] Severity levels (HIGH for system locations)
- [ ] Real-time watching with `watch`, backed by periodic full scans
- [ ] Tamper protection: the baseline is signed with a key derived from your password
- [ ] Release builds for Windows (amd64 and arm64)

### Later (after v1.0)
- Monitoring the `Run` / `RunOnce` registry keys
- Checking executables for weak file permissions and unquoted service paths
- Checking Authenticode signatures on executables
- Running as a Windows service
- A web dashboard

## Development

file-safe is written in Go and developed on WSL, then cross-compiled for Windows:

```bash
go build ./...                                                     # build
go test ./...                                                      # run tests
GOOS=windows GOARCH=amd64 go build -o filesafe.exe ./cmd/filesafe  # Windows .exe
./samples.sh                                                       # create testdata/sample to test on
```

Project layout:

```text
cmd/filesafe/       command-line entry point
internal/baseline/  hashing and baseline storage
internal/scan/      walking folders and comparing with the baseline
internal/config/    config file and ignore list
samples.sh          builds testdata/sample, with a mode that makes known changes
```
