# Scripts

A personal collection of small Bash scripts for everyday developer work: jumping
into remote dev environments, opening internal tools in the browser, looking up
region and account details, and a few desktop conveniences.

## Layout

| Folder | What's in it |
|---|---|
| `bashrc/` | Day-to-day helpers, usually wired up as shell aliases (remote desktops and devspaces, browser shortcuts, region and account lookups, notes). |
| `nodonuts/` | Locks and suspends the laptop when you step away, and takes a webcam snapshot first. |
| `kiro/` | One-off setup fixes for local tooling. |

Each script starts with a short comment that explains its usage.

## Setup

Private values (hostnames, account IDs, local paths) are kept out of the repo. They
live in a `.env` file at the repo root, which `env.sh` loads.

```bash
cp .env.example .env   # then fill in the values
chmod 600 .env
```

`.env` is git-ignored. Never commit it.

## Usage

Run the scripts directly, or alias them from your shell config:

```bash
BASHRC_SCRIPTS="$HOME/Dev/scripts/bashrc"
alias isen='$BASHRC_SCRIPTS/isen.sh'
```
