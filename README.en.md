# Lanta-skill

[ภาษาไทย](README.md)

![LANTA supercomputer at ThaiSC / NSTDA](assets/lanta-supercomputer.jpg)

A skill for AI coding agents (Claude Code, Codex and similar) that lets a researcher drive their work on **LANTA**, the
ThaiSC / NSTDA supercomputer, without having to know Linux, ssh or Slurm well. The agent types the commands and explains
them; you decide what to run and type only what must be yours: your password (into a file on your own computer) and the
6-digit Authenticator code (LANTA uses Google Authenticator, or any TOTP app; ssh asks for it as the "Verification
code").

> **Unofficial.** This is not made or endorsed by ThaiSC. The official user guide is at
> <http://thaisc.io/en/docs>. The machine and the user guide are by ThaiSC / NSTDA.

## What it adds to the official guide

The facts in this skill are not only a summary of ThaiSC's guide: every statement that could be checked was checked on the live
system on 2026-12-15, and **22 were found outdated**, for example:

- Slurm is **25.05.4** (the guide says 24.05).
- The GPU driver is **580.65.06 / CUDA 13.0**, with `cuda/13.0` the default module (the guide says 565.57.01, CUDA up to 12.7).
- A **free `gpu-limited` partition** exists (billing weight 0: A100s, up to 4 nodes, 1 day per job); the guide lists only two GPU partitions.
- `compute-devel` has 5 nodes and no node cap per job (the guide says 2).
- `sbalance` has a new column order, and `sbill -S/-E` mean something other than the guide says.

It also holds what the guide does not say: how SHr is computed (read from `sbalance`'s source, with worked examples), measured
queue waits, and the login problems met from Windows with their fixes. The full list is in
[`skills/lanta/reference-official-guide.md`](skills/lanta/reference-official-guide.md) ("Live check summary").

## Who it is for

Researchers in Thailand (and anyone else with a LANTA account) who use an AI coding agent and know little Linux: you have
a LANTA account and a project, and you want to run your code on the A100 nodes without learning every command first.

## What the agent will do for you

- Set up your computer step by step (ssh config, a password file you fill yourself, a small helper for one login per session).
- Run the commands on LANTA and tell you, in plain words (in Thai by default; in your language if you write another one), what each one does.
- Check your balance (SHr) and the queue with real commands, never estimates.
- Upload your data and models, build your code, submit jobs to the **free** partitions, watch them, fetch the results.
- Translate errors into what went wrong and what to do next.
- Keep a short log of your jobs and the SHr they spent (`lanta-log.md` in your project).

## What it will never do

- **Spend SHr without your OK.** Jobs on free partitions go through a guard that re-checks, live, that the partition is
  still free before every submit; a paid job waits for a yes from you (or your project's approver) for that job, with
  the expected SHr.
- **Ask for your password in the chat**, or read your password file. You type the password into the file yourself.
- **Get around the Authenticator code.** No passwordless keys, no stored codes. You type each code. The secret key and
  QR from ThaiSC's email never go to anyone or into a chat: whoever has them can make codes forever.
- Delete or overwrite your files, cancel a running job or send data elsewhere without asking.

## LANTA's rules the agent keeps

Every usage rule is written out in `SKILL.md` ("LANTA's usage rules"), each tagged with its source: `(guide)` for ThaiSC's
policy, `(ours)` for what this skill adds for safety. The agent keeps all of them. The ones met most:

- **No heavy work on a login node** (`lanta.nstda.or.th` or the transfer node, shared by everyone): all computation goes
  through Slurm (`sbatch`); never `bash job.sh`, never ssh into a compute node to run something.
- **The frontend is only for preparing work:** scripts, editing, git, light compiling, installing packages, small file
  moves, submitting jobs.
- **Any upload or download that takes over 5 minutes is forbidden on the frontend:** use `transfer.lanta.nstda.or.th`.
  No Git LFS. The tested route is: download on your own computer, then `scp` to the transfer node; downloading on the
  transfer node itself is documented by ThaiSC but not yet tried by this skill.
- **No cron jobs on a login node** (ThaiSC policy), and **no long-running processes left there** (this skill's own rule).
- **`/scratch` deletes files not accessed for 30 days:** keep results under `/project/...`.
- **No unlicensed software;** conda channels `conda-forge` and `bioconda` only (others charge a fee).

ThaiSC may terminate a command or job that breaks its policy.

## Install

On Windows, install [Git for Windows](https://git-scm.com/download/win) before anything else (the default options): it brings
`git`, Git Bash and `ssh`, which the steps below and the agent all need.

The skill is the folder [`skills/lanta`](skills/lanta). Get this repository (`git clone https://github.com/xenodeve/Lanta-skill`, or Download ZIP from the green **Code** button),
then:

**Claude Code** — copy or link the folder to `~/.claude/skills/lanta`.

- macOS / Linux:
  ```sh
  mkdir -p ~/.claude/skills
  ln -s "$PWD/skills/lanta" ~/.claude/skills/lanta      # or: cp -r skills/lanta ~/.claude/skills/
  ```
- Windows (PowerShell; a junction, because `ln -s` in Git Bash makes a copy, not a link):
  ```powershell
  New-Item -ItemType Directory -Force "$HOME\.claude\skills" | Out-Null
  New-Item -ItemType Junction -Path "$HOME\.claude\skills\lanta" -Target "$PWD\skills\lanta"
  ```

**Codex and other agents that read `~/.agents/skills`** — the same, with `~/.agents/skills/lanta` as the target.

**Any other agent** — paste the content of [`skills/lanta/SKILL.md`](skills/lanta/SKILL.md) into the agent's instructions
(and keep the whole `skills/lanta` folder, `guide/` and `templates/` included, somewhere the agent can read).

In Git Bash `~` is your Windows
profile folder (`C:\Users\<name>`), so `~/.claude/skills/lanta` is `%USERPROFILE%\.claude\skills\lanta`.

## First use

Before the agent can help, do the very first LANTA login yourself once (LANTA makes you change your password on it):
open a terminal (Windows: Git Bash; macOS: Terminal) and type `ssh <your-username>@lanta.nstda.or.th`. Then start your agent and type:

> set me up to use LANTA

(or in Thai: "ช่วยตั้งค่าให้ใช้ LANTA ได้หน่อย"). The agent walks you through the setup, one step at a time. After that, each
session starts with "connect to LANTA", and the only thing you type is the Authenticator code, with the one command the agent shows you
(in Claude Code: `! echo <6 digits> > ~/.lanta/otp`; in PowerShell:
`Set-Content -NoNewline -Encoding ascii -Path $HOME\.lanta\otp -Value <6 digits>`). Type the code showing in the app
right then: it changes every 30 seconds, so a code left in the chat is already spent.

## What is in the repository

| Path | What it is |
|---|---|
| `skills/lanta/SKILL.md` | The skill (in English, as it is written for the agent): rules, setup, common tasks, machine facts, billing, the mistakes already met |
| `skills/lanta/guide/` | The official guide chapter by chapter (Thai first): every page with its source, date read, a tag saying whether it was read live, and `verify:` lines to re-check it |
| `skills/lanta/coverage.md` | Every official page (139) with where the skill covers it, its status and a re-check command |
| `skills/lanta/reference-official-guide.md` | The official user guide, condensed, with a live check of each statement |
| `skills/lanta/templates/` | `lanta.sh` and `askpass.sh` (one login per session), `ssh_config.example`, `LOCAL.md.example`, `free-sbatch` (submit only to a free partition), `job-gpu-limited.sbatch`, `job-unpack.sbatch` (unpack an upload sent in parts, on a free partition), `ledger.tsv.example`, `lanta-facts-check.sh` (read-only: prints live versions and limits beside the recorded ones, no SHr) |
| `skills/lanta/linux-cheatsheet.th.md` | A short Thai cheat sheet of the commands the agent uses |

## Facts change

The machine facts (partitions, billing weights, drivers, prices, queue times) were checked on the live system on
**2026-12-15** and can change at any time. The skill makes the agent re-check billing before every submit and tells it to
prefer what the live system says over what the files say. If you find something outdated, please open an issue.

## License and credits

MIT, see [LICENSE](LICENSE). LANTA and its user guide are by ThaiSC / NSTDA (Thailand); this project only describes how to
use them from an AI agent.
