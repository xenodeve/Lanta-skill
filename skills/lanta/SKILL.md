---
name: lanta
description: Use before ANY work on the LANTA supercomputer (ThaiSC / NSTDA, Thailand) — logging in, running commands, copying files, building, submitting or cancelling Slurm jobs, or planning SHr spending. Written for researchers who are not Linux users, most of them Thai (answer in Thai unless they write in another language): the agent runs and explains the commands and leads the setup; the human types only the password (into a local file) and the OTP. Holds what was read on the live system: a login method for Windows / Git Bash and macOS / Linux, the mistakes already met, hardware, partitions with limits and billing, how SHr is computed with worked examples, the price in baht, the free partitions and a guard that re-checks them before every submit, queue waits, storage, modules, an A100 (sm_80) build recipe, job and ledger templates, approval rules, open unknowns. Machine-specific details are read from ~/.lanta/LOCAL.md, never from this file. Triggers: "LANTA", "ThaiSC", "NSTDA supercomputer", "sbatch", "SHr/SU", "run on the A100 nodes", "supercomputer".
---

# Using LANTA (ThaiSC / NSTDA)

**Language.** LANTA serves researchers in Thailand, so the person you work with is most likely Thai. Answer in Thai
(plain everyday Thai) unless they write to you in another language; then answer in theirs. This file stays in English
because it is written for you, the agent.

A stand-alone skill for any project or researcher with a LANTA account. Read all of it before the first LANTA command of a
session. It holds machine facts and generic defaults; it holds nothing about one person or one machine. It is not an
official ThaiSC document. Working templates are in [`templates/`](templates/) next to this file.

**Placeholders used throughout:** `<user>` = your LANTA username; `<project>` = your Slurm account (e.g. `lt200199`,
`pc7xxxxx`); `<project-dir>` = your project directory name (`<project>-<shortname>`, as `myquota` shows it); `<repo>` = the
sub-folder of one code repository inside a shared project directory.

**Sources.** **(read)** = read on LANTA on 2026-12-15 (login node and first jobs; read-only commands and free jobs only).
**(secondary)** = from a web source or relayed, not read on the machine. **(unknown)** = not measured; say so, never guess.
The condensed official guide, with a live check of each statement: [`reference-official-guide.md`](reference-official-guide.md).
Where the guide and the live system disagree, the live system wins, and this file already carries the correction.

**This file is guidance, not fixed truth — check versions and limits before relying on them.** Every version, module
name, driver, limit, partition, billing weight, price and queue figure here was read on one date (2026-12-15). LANTA is
updated (Slurm, drivers, CUDA, modules, partitions, free periods), and this file may not have been updated since. So:

- Before a step depends on such a fact, re-read it on the live system with a read-only command (e.g. `sinfo --version`,
  `module avail <name>`, `module -t spider <name>`, `scontrol show partition <p>`, `nvidia-smi` inside a job, `sbalance`,
  `squeue`). Do not quote a number from this file to the researcher as current without that check.
- Where the live system differs, follow the live system, tell the researcher in one line what changed, and adapt the
  commands (a newer module version, a renamed partition, a changed limit). The recipes here show the way; their exact
  versions are examples, not requirements.
- If you can, record what changed so the next agent gains: a dated line in `~/.lanta/LOCAL.md` ("seen 2027-01-10: Slurm
  25.11, cuda/13.1 default"), and, if the researcher agrees, a pull request or issue on the Lanta-skill repository
  updating the fact and its date. Never put personal details (username, project id, paths) in such a report.
- Two things stay rules whatever changes: never get around the OTP, and never spend SHr without the approver's OK (the
  free-partition check before every submit exists exactly because billing can change).

## LANTA's usage rules (ThaiSC policy) — follow every one

These are ThaiSC's own rules (guide: "LANTA Frontend Usage Policy" v1.0.1, 29 Mar 2024, the permitted-programs page, the
software guideline, the file-transfer and storage pages; full quotes in [`reference-official-guide.md`](reference-official-guide.md)
sections 1, 1.5, 7, 8, 10). Unlike the version numbers above they are not guidance: break one and ThaiSC "reserves the right to
terminate" the command, the transfer or the application. Policy can change too: after a long break read `cat /etc/motd` and
the guide's policy page, and follow the newer text. Tell the researcher before an action this list forbids is even proposed.

**Where things run**
1. **Login nodes (frontend `lanta.nstda.or.th` and the transfer node) are shared by every LANTA user. No heavy task on
   either.** "All computationally intensive tasks MUST submit to SLURM." No inference engine, model run, training, test
   suite, benchmark, simulation or data processing on a login node, however short it looks.
2. **The frontend is for these only:** preparing and submitting Slurm jobs; editing files (vim, nano); git; compiling
   (keep it light: `make -j8` at most, EasyBuild `--parallel=N` with N < 8 — "the default 128 would put a burden on the
   frontend node, prompting admins to kill your process"; a big build goes as a `compute-limited` job); building and
   downloading packages (pip, EasyBuild, mamba) and Apptainer images; small transfers (scp, rsync, sftp) under 5 minutes;
   managing files (cp, mv, ...); pre/post-processing only with programs on the permitted list (Nextflow as orchestrator
   only, ASE `ase gui` only, Jmol; NCBI `prefetch` only on the transfer node). **Any other program is forbidden there.**
3. **Always `sbatch <script>`, never `bash <script>` or `./<script>`** (those run it on the login node). Inside a job use
   `srun` (not `mpirun`/`mpiexec`/`aprun`).
4. **Never run anything on a compute node outside a job** ("Directly running job to computing unit(s) is NOT allowed"):
   no `ssh` into a node to start work; use `sbatch`, or `sinteract`/`salloc` for an interactive job (which bills like any job).
5. **No cron jobs on the frontend**, not even of permitted commands. A watcher that polls the queue runs on the
   researcher's own computer, through the open session, never as a cron or a background loop on LANTA.
6. **No long-running process left on a login node** (no `nohup` server, no notebook, no heavy editor server). A VS Code
   remote server is not on the permitted list; prefer editing through the agent's session or vim/nano.

**Moving data**
7. **A transfer or download that takes more than 5 minutes is forbidden on the frontend.** Use the transfer node
   `transfer.lanta.nstda.or.th` (high-speed internet; its own login and OTP; no `sbill`/`sinteract` there). Estimate first:
   size ÷ measured speed (scp to the transfer node measured ~13 MB/s from one home connection, so ~4 GB is already over 5
   minutes); if in doubt, use the transfer node.
8. **No Git LFS** for large files (forbidden). Large weights and datasets go by scp/rsync to the transfer node, or are
   downloaded on the transfer node.
9. **Large conda/mamba environments and container pulls: prepare them on the transfer node** (the guide's advice).
10. **Compute nodes have no internet.** Everything a job needs (weights, data, wheels, images) is staged before `sbatch`.

**Storage**
11. **`/scratch` is purged** of files not accessed for 30 days: results go under `/project/<project-dir>/`.
12. **Files in the project dir must carry the project's group**, or they count against your 100 GB `$HOME` quota
    (`chgrp -R <group>` / `chmod g+s` on directories; copy with `rsync -rvz`, not `-a`).

**Software and accounts**
13. **No unlicensed software** ("Unauthorized software installations are strictly prohibited"); licensed pre-installed
    software needs permission, requested by the PI through ThaiSC support.
14. **conda channels: `conda-forge` and `bioconda` only** — "default and anaconda channels have a service fee"; remove
    `defaults` from `~/.condarc` and from environment files.
15. **Use the project's account (`-A <project>`) for its own work only, and stay within what the project's PI approves.**
    The researcher agreed to ThaiSC's usage policy and agreements when joining the project; the account and its login are
    theirs alone (the agent never shares the password or an OTP, and never stores them in a repository).
16. **Something not on these lists that seems fine for the frontend?** Ask ThaiSC first (`thaisc-support@nstda.or.th`), do
    not try it.

**Agent rules that follow from these** (this skill's own): check that a command is allowed on a login node before running
it there; run anything else as a job; every job with `-t` set; never leave a long command in the foreground of the one
persistent shell (submit it, or start a permitted long transfer on the transfer node and poll); cancel (`scancel`) the
moment a job's question is answered.

## Local setup on this machine

Before connecting, read `~/.lanta/LOCAL.md` (on Windows `%USERPROFILE%\.lanta\LOCAL.md`) if it exists. It holds what is
specific to this machine and person: the LANTA username, the ssh config entry, where the password file is, the names and
commands of the local helper scripts (connect / run / status / close, the askpass script, upload scripts), the project's
paths on LANTA. **Never copy its contents into a repository, an issue, a commit or a log**; refer to it by name. If it does
not exist, run "First-time setup (agent-led)" below with the researcher, which ends by writing `LOCAL.md`.

## Working with a researcher who is not a Linux user

Most LANTA users are researchers in their own field, not Linux administrators. You run the commands; they decide. So:

- **Speak their language.** Thai by default (see "Language" at the top), or the language they write in (plain everyday
  Thai; keep commands, paths and Slurm words in English). Plain words, short sentences. A technical word gets a few words of explanation the first time
  (e.g. "partition = กลุ่มเครื่องในคิว", "SHr = หน่วยเงินที่ใช้จ่ายค่าเครื่อง").
- **Read-only checks: run them freely** (`hostname`, `ls`, `cat` of their own result files, `sbalance`, `squeue`, `sacct`,
  `sinfo`, `scontrol show`, `module avail`, `myquota`, `sbatch --test-only`). No need to ask.
- **Before each command that changes anything, say in one line what it does and why** ("I will create the folder
  `runs/` in your project, for the job's log files."). Then run it.
- **Ask first, and wait for a yes, before anything that:** spends SHr (a paid partition: say the expected SHr and baht);
  deletes or overwrites files (on LANTA or on their computer); sends data off the machine (to another server, a website,
  a person); cancels a running job (except a free job whose billing check fails: cancel it at once, then tell them).
- **Passwords and OTPs never go through the chat.** Never ask the researcher to paste a password or an OTP into the
  conversation, and never read the password file. The OTP goes only through one command they type themselves:
  - in Claude Code: `! echo <OTP> > ~/.lanta/otp` (the `!` runs it in the session's shell; the code still appears in the
    transcript, but it is short-lived and used once);
  - in another agent, tell them the exact command for their own terminal: Git Bash, macOS or Linux
    `echo 123456 > ~/.lanta/otp` (with their 6 digits); Windows PowerShell
    `Set-Content -NoNewline -Encoding ascii -Path $HOME\.lanta\otp -Value 123456`.
  The password goes only into the password file, typed by them in their own editor (First-time setup, step 4).
- **Translate every error.** Never paste a raw error alone. Say what went wrong in plain words, what it means for them, and
  what you will do next (or what they need to decide). E.g. `QOSGrpBillingMinutes` → "the job asks for more SHr than the
  project has left; I will shorten its time limit."
- **After every job, report in plain words:** what ran, on which partition, how long it took, the SHr it spent (0 on a free
  partition, checked with `sbalance`), and where the results are (path on LANTA and, if copied back, on their computer).
- **Offer to explain.** Any command may be explained on request; point to `linux-cheatsheet.th.md` (next to this file, installed with the
  skill) if they want to learn the basics.
- **Keep a log for them**: `lanta-log.md` in their project folder (ask once where), one line per job:
  `| date | job id | partition | what it was for | time | SHr | result / where |`, plus a line for each SHr approval they gave.
  It is theirs to read; it holds no password, OTP or username.
- **Their rules win.** If the researcher's project has an `AGENTS.md` / `CLAUDE.md` / instructions with a "LANTA" section
  (an approver, a budget split, their own cycle), follow it where it differs from the defaults here. The two hard rules
  (section 0) always hold.

## First-time setup (agent-led)

Do these in order with the researcher, saying what each step is for. Never overwrite an existing file: check first
(`[ -e <file> ]`), and if it exists, read it (except the password file) and keep it. The templates are in this skill's
`templates/` folder (`<skill>` below = the folder this SKILL.md is in, e.g. `~/.claude/skills/lanta`).

**0. Before anything (the researcher does these, not you):**
- They have a LANTA account (an email from ThaiSC; a portal account on thaisc.io is not enough, reference section 9.1)
  and Google Authenticator set up from ThaiSC's QR code.
- **The very first login must be by hand**, because LANTA forces a password change on it, which no script can answer.
  Tell them to open a terminal (Windows: "Git Bash"; macOS: "Terminal") and type `ssh <user>@lanta.nstda.or.th`, then the
  password, the 6-digit code, and the new password twice (reference section 1.3). Ask them whether this is done.

**1. Check the tools** (read-only): `ssh -V`, `bash --version`. On Windows the agent's shell must be Git Bash (comes with
"Git for Windows"); if missing, ask them to install it from git-scm.com. On Windows, also note: Git Bash has no `rsync`
(use `scp`).

**2. The local folder and helpers:**
```
mkdir -p ~/.lanta && chmod 700 ~/.lanta
[ -e ~/.lanta/lanta.sh ]   || cp <skill>/templates/lanta.sh   ~/.lanta/
[ -e ~/.lanta/askpass.sh ] || cp <skill>/templates/askpass.sh ~/.lanta/
chmod +x ~/.lanta/lanta.sh ~/.lanta/askpass.sh
```

**3. The ssh config.** Ask for their LANTA username (not a secret). If `grep -q '^Host lanta' ~/.ssh/config` finds nothing,
append the two blocks of `templates/ssh_config.example` with `<user>` replaced (`mkdir -p ~/.ssh` first). Windows / Git
Bash: no ControlMaster lines. macOS / Linux: see step 6b.

**4. The password file (Windows route, and macOS/Linux if they choose `lanta.sh`).** Create it only if it does not exist,
with a placeholder, readable only by them:
```
[ -e ~/.lanta.env ] || { printf "LANTA_PASS='PUT_PASSWORD_HERE'\n" > ~/.lanta.env; chmod 600 ~/.lanta.env; }
```
Then tell them: "Open this file in your own editor (Windows: `notepad %USERPROFILE%\.lanta.env`; macOS:
`open -e ~/.lanta.env`), replace `PUT_PASSWORD_HERE` with your LANTA password, keep the quotes, save. If your password
contains a `'`, write it as `'\''`." Then check it was filled **without reading it**:
`grep -c PUT_PASSWORD_HERE ~/.lanta.env` → `0` means filled. You never open, print, copy or upload this file, and you do
not read it later either. (It lives outside every repository; never `git add` it.)

**5. LOCAL.md.** `[ -e ~/.lanta/LOCAL.md ] || cp <skill>/templates/LOCAL.md.example ~/.lanta/LOCAL.md`, then fill in what is
known (username, OS, connection method); the project id and folder come in step 7.

**6a. First connect, Windows (Git Bash) — the persistent shell** (section 1):
- `~/.lanta/lanta.sh connect`, then tell them: "Open Google Authenticator and, within 3 minutes, type
  `! echo <the 6 digits> > ~/.lanta/otp`" (or the command for their terminal, above).
- `~/.lanta/lanta.sh run 'hostname' 30` must print a login node name (e.g. `x3002c0s9b0n0`). If not: read
  `~/.lanta/out.log` and `~/.lanta/prompts.log` (they hold prompts and ssh messages, never the password), translate the
  problem (wrong password → they fix the file; OTP too late → connect again), `~/.lanta/lanta.sh close`, retry.
- From now on every LANTA command is `~/.lanta/lanta.sh run '<commands>' [timeout]`.

**6b. First connect, macOS / Linux — ControlMaster.** ssh's ControlMaster works here (it fails only with Git Bash's OpenSSH
on Windows), and it is simpler: **no password file at all.** *(Not yet tested on LANTA as of 2026-12-15; the Windows route
is the tested one. If it fails, use 6a's `lanta.sh`, which also runs on macOS and Linux.)*
- Uncomment the `ControlMaster auto` / `ControlPath` / `ControlPersist` lines of the ssh config (both blocks) and run
  `mkdir -p ~/.ssh/cm && chmod 700 ~/.ssh/cm`.
- Tell them to type, **in their own terminal**: `ssh -fN lanta` (password, then the 6-digit code). It opens one
  background login that later commands reuse for `ControlPersist` (4 h), with no new OTP.
- Check: `ssh -O check lanta` → "Master running". Then every command is `ssh lanta '<commands>'`; close with
  `ssh -O exit lanta`. Each `ssh lanta '...'` starts a new shell on LANTA: `cd` and `module load` in every command.

**7. Read the account** (read-only): `sbalance` (the first column is the project id, `-A`), `myquota` (the
`/project/<project-dir>` line), `squeue -u $USER` (`myqueue` exists only in a login shell; use `squeue -u $USER` in
everything you run). Put the project id and folder into `LOCAL.md`. Ask who approves SHr spending (by default the
person who owns the allocation, the PI) and record it.

**8. Set up the project folder on LANTA** (say what you create; ask before touching anything that is already there):
- their own sub-folder: `mkdir -p /project/<project-dir>/<my-folder>/runs`;
- the guard: `mkdir -p /project/<project-dir>/bin`; if `/project/<project-dir>/bin/free-sbatch` does not exist, copy `templates/free-sbatch` there (small file:
  send it as base64 through `run`: locally `base64 -w0 <skill>/templates/free-sbatch; echo`, then on LANTA
  `echo '<base64>' | base64 -d > /project/<project-dir>/bin/free-sbatch; chmod +x ...`; on macOS/Linux `scp` works);
  test that it refuses a paid partition: a script with `#SBATCH -p gpu` must give exit code 4 (it stops before `sbatch`);
- the ledger: `/project/<project-dir>/ledger.tsv`, created by the guard on the first submit (or copy the header line of
  `templates/ledger.tsv.example`). If the folder is shared, the ledger may already exist: read it, never replace it.

**9. Their local log**: create `lanta-log.md` in their project folder with the header of the table above.

**10. Tell them what is ready**, in their language: how to start a session (the one sentence they type to you), that
the OTP is the only thing they type each session, and what costs SHr.

## Where LANTA sits in the work

LANTA queues, so it is **never the fast loop**. Development, smoke runs, pilots and anything run, read and changed within hours
belong on a local machine (or a cloud GPU with no queue). A piece of work goes to LANTA once it is stable: benchmarks, full-suite
runs, confirmation rounds, anything that needs an A100. Free partitions first (section 3), paid SHr for final results. Before a
LANTA result is compared with a result from another machine, check the environment: the same build's greedy tokens on the
A100 against the other machine's, on the same prompts; not identical = another environment, reported apart, never pooled.
Your project's `AGENTS.md` (section "LANTA") may define its own cycle and gates; follow it.

## 0. Rules

**Hard rules, for every user and every project (no project rule overrides them):**

1. **Never open, print, copy, send or commit the password file.** Only the askpass script reads it (section 1). Check that it
   was filled without reading the value (e.g. `grep -c PUT_PASSWORD_HERE <file>` → 0). Nothing from it ever goes to LANTA,
   to a log, or to another service.
2. **Never get around the OTP.** No passwordless key, no agent-forwarding trick, no stored or computed OTP, no automation of
   the authenticator. The OTP is always typed by the human who owns the account. (A permission classifier blocked a
   passwordless key on 2026-12-15 as undermining oversight; do not retry it in another form.)

**Default rules (your project's `AGENTS.md`, section "LANTA", may set its own approver and rules; follow it where it does):**

3. **Free partitions need no approval; SHr needs the approver's OK for each job.** A job on a free partition (`gpu-limited`,
   `compute-limited`, `memory-limited`: billing weights 0 on 2026-12-15) may be submitted without waiting, **but only through
   a guard that re-checks the billing weights live before every submit** (they can change; section 3, "The free-sbatch
   guard"), never a bare `sbatch`. A job on `gpu`, `gpu-devel`, `compute`, `compute-devel`, `memory` or the `-long`
   partitions costs SHr and needs the project's approver (by default the person who owns the allocation) to say yes for that
   job, with the expected SHr. Read-only commands (`sinfo`, `squeue`, `sbalance`, `sacct`, `scontrol show`, `module avail`,
   `ls`, `sbatch --test-only`) need nothing.
   **The billing check on a free job:** a pending job shows no `billing` (only `ReqTRES`); the moment it starts,
   `scontrol show job <id> | grep -o 'billing=[0-9]*'` on `AllocTRES` must show `billing=0` (or no billing term), otherwise
   `scancel` at once; after it ends, `sbalance` unchanged confirms 0. (`sbill -j <id>` reports resources granted — core-,
   card-, RAM-hours — not SHr; read it for the record.)
4. **Every job writes one ledger line** (section 7) when it is submitted (the guard writes it for a free job; for a paid
   job write it yourself right after `sbatch`) and completes it after, with the SHr read from
   `sacct`/`sbalance`. A job left running, or an idle `salloc`/`sinteract`, is the worst waste: always set `-t`, `scancel`
   the moment the question is answered.
5. **Secrets of the local machine stay local.** API keys, tokens and `.env` files are never copied to LANTA; anything that
   needs them (e.g. an LLM-judge scorer) runs locally on results copied back. The nodes have no internet anyway.
6. **In a shared project directory, each repo writes only under its own sub-folder** (plus any shared `models/` and the
   ledger) and never deletes another repo's or member's files.

## 1. Logging in (works from Windows / Git Bash; also fine on Linux and macOS)

LANTA asks for the password, then a 6-digit "Verification code" from Google Authenticator, on every new ssh/scp/sftp login,
including the transfer node. The method below keeps **one** login open for a whole session, so the human types one OTP.

**What to set up (under `~/.lanta/`, outside any repository; record the actual names in `~/.lanta/LOCAL.md`):**

- `~/.ssh/config`:
  ```
  Host lanta lanta.nstda.or.th
      HostName lanta.nstda.or.th
      User <user>
      ServerAliveInterval 60
  ```
  List both names: a `Host lanta` block does not apply when the full name is typed. **On Windows / Git Bash: no
  ControlMaster lines** (see mistakes). On macOS / Linux ControlMaster is the simpler route (First-time setup, 6b).
  Template with the transfer node too: [`templates/ssh_config.example`](templates/ssh_config.example).
- **A password file** outside every repository (e.g. one line `LANTA_PASS='...'`), filled by the account owner, readable only
  by them. Hard rule 1 applies.
- **An `SSH_ASKPASS` script** (set `SSH_ASKPASS=<script>` and `SSH_ASKPASS_REQUIRE=force`; no `DISPLAY` needed with `force`;
  ssh options `-T -o BatchMode=no -o PreferredAuthentications=keyboard-interactive,password`). Logic:
  - prompt contains `otp`, `code`, `token`, `verification` or `2fa` (case-insensitive) → wait up to 180 s for a file
    `~/.lanta/otp`, print its content, delete it;
  - prompt contains `pass` → source the password file and print the password;
  - any other prompt → append the prompt text (never an answer) to `~/.lanta/prompts.log` and print an empty line.
  Template: [`templates/askpass.sh`](templates/askpass.sh) (password file `~/.lanta.env` by default).
- **A helper script with four commands** (as used and working on 2026-12-15; template
  [`templates/lanta.sh`](templates/lanta.sh)):
  - `connect`: delete any stale `~/.lanta/otp`; start, **in the background**, one persistent remote shell:
    `ssh -T ... lanta 'bash -s' < <(tail -f cmds) > out.log 2>&1` (after emptying `cmds` and `out.log`), with the askpass
    variables set, then append `LANTA_SSH_EXITED rc=$?` to `out.log` when ssh ends; write its pid file. Then the human writes the OTP into `~/.lanta/otp` within 3 minutes (in Claude Code: `! echo <OTP> > ~/.lanta/otp`).
  - `run '<commands>' [timeout_s]`: append the commands plus an end marker that prints the exit code
    (`echo LANTA_END_<ns> rc=$?` on its own line) to `~/.lanta/cmds`, then poll once a second until `out.log` holds that
    marker (or `LANTA_SSH_EXITED`), print `out.log` from the line count taken before the append, and exit 1 if the marker
    never came within the timeout. Shell state (cwd, loaded modules, env) persists between runs; still start each run
    with the `cd` and modules it needs.
  - `status`: `connected` / `not connected` from the pid file (a connection opened by hand has no pid file: try
    `run 'hostname' 15` too). The template prints these, like all its messages, in Thai with the English words in parentheses.
  - `close`: end the remote shell and the tail at the end of a session.
- After `connect`, confirm with `run 'hostname' 20`. A command that runs past the timeout keeps the one shell busy for every
  later run: **never run long work in the foreground** (use `sbatch`, or `nohup ... &` for a download, then poll).

**Mistakes already met (do not repeat):**
- **ControlMaster/ControlPersist does not work with Git Bash's OpenSSH (10.3) on Windows / MSYS**: the master starts, but every
  session request fails with `mux_client_request_session: read from master failed: Connection reset by peer` (no descriptor
  passing). Do not set it up; the one persistent `bash -s` shell replaces it.
- **`base64 -w0 <file>` needs `; echo` after it** (`base64 -w0 <file>; echo`): `-w0` prints no trailing newline, so the
  helper's end-marker line is glued to the data's last line (seen 2026-12-15).
- **`module load` inside a pipe runs in a subshell and has no effect** (`module load X | tail` loads nothing for the next
  line): load modules on their own line.
- **`gcc-native-mixed/<v>` cannot be loaded after `module purge`** (job 6808018 failed on it): use `gcc-native/<v>`.
- An example OTP (`123456`) was once written to the OTP file before ssh had started; a stale OTP file then answers the next
  login with a wrong code. Delete a stale `~/.lanta/otp` before `connect` (the helper should).
- On Windows, `ln -s` from Git Bash makes a copy, not a link; to link a skill folder use a junction made from PowerShell
  (`New-Item -ItemType Junction`).

**Moving files**
- `scp`/`rsync` over ssh is a new login (a new OTP). Small sources: `git clone` on the frontend (under 5 minutes). A source not
  on a public host: a `git bundle` on top of the upstream commit (`git fetch --depth 1 origin <sha>` on the frontend took
  10 s), sent through `run` as base64 (no new OTP). Small results back the same way (`cat`, `base64 -w0 ...; echo`).
- **Model weights and anything over 5 minutes: through the transfer node `transfer.lanta.nstda.or.th`** (frontend policy,
  section 6b). It is another login with its own OTP (same askpass method); its host keys equal `lanta.nstda.or.th`'s. One scp
  of a 3.5 GB GGUF ran at ~13 MB/s **(read)**. Large results back: one `rsync -rvz` (never `-a`), one OTP.
- The login nodes met: `x3002c0s9b0n0` (`login02`); there are several behind `lanta.nstda.or.th`. Clock UTC+7.

## 2. The machine

| What | Value |
|---|---|
| System | HPE Cray EX235n, AMD EPYC 7713 64C 2 GHz, NVIDIA A100 40GB, Slingshot-11; Rmax 8.15 PFlop/s, Rpeak 13.77 **(secondary: TOP500)**; 704 A100 **(secondary: NSTDA)** = 176 GPU nodes x 4, which matches `sinfo` (174 `gpu` + 2 `gpu-devel`) **(read)** |
| OS | SLES 15-SP7, kernel 6.4.0 **(read)** |
| GPU node | 4x A100, 64 CPUs, 514,400 MB RAM, `TmpDisk=0` (no node-local disk in Slurm: data comes from Lustre), no node features **(read)** |
| A100 | **NVIDIA A100-SXM4-40GB, 40,960 MiB, driver 580.65.06, CUDA 13.0** (`nvidia-smi` in job 6807771 on x1001c2s4b0n0, 2026-12-15) **(read)**. `nvidia-smi` lists all 4 cards of the node even when the job holds 1: use the card Slurm gives (`CUDA_VISIBLE_DEVICES`), never pick one by index |
| Compute node | 128 CPUs, 256,000 MB RAM, no GPU **(read)** |
| Memory node | 128 CPUs, 4,114,500 MB RAM **(read)** |
| `/dev/shm` | GPU node: **252 GB** tmpfs (job 6807771) **(read)**; login node 126 GB. A RAM copy of a model there is possible (counts against the job's memory) |
| Storage speed | Lustre `/project`, one stream, direct I/O 1 GiB: write 373 MB/s, read 731 MB/s (job 6807771) **(read)** |
| Internet on a GPU node | **none** (`curl` rc 7 in job 6807771) **(read)** |
| Node-local temp | `TmpDisk=0` in Slurm; `module load use-local-tmp/1.0` (inside a job only) sets `TMPDIR=/nvme_mount/tmp/$USER/$JOBID` on NVMe-over-TCP storage, falling back to `/tmp/...`; experimental, deleted at job end **(read: module file)**; **787 GB** (`/dev/nvme0n1` on `/nvme_mount`, job 6807771) **(read)**; speed **(unknown)** |
| Lustre | `/lustrefs`, 12 PB, 29 % used **(read)** |
| GPU driver / CUDA | 580.65.06 (CUDA 13.0) on the GPU node **(read)**; `cuda-compat/13.3` → CUDA 13.3; toolkits up to 13.0 |

### Partitions (read 2026-12-15)

| Partition | Nodes | Max time | Billing weights | Notes |
|---|---|---|---|---|
| `gpu` | 174 | 5 days | CPU 6, GPU 96, mem 0.75/GB | the paid GPU partition |
| `gpu-limited` | 143 (g-032…174) | 1 day | **CPU 0, GPU 0 (free)**; job 6807771 (1 A100, 13 s): `sbill` <0.01, `sbalance` unchanged before and after; it started ~1 min after submit (backfill) although `--test-only` had estimated ~2.5 h | max 4 nodes per job; `QoS=N/A` (no 5-job cap; that `limitedqueue` cap is on `compute-limited`/`memory-limited` only); the motd said free "until 2025-10-25", still free on 2026-12-15; not in the official guide |
| `gpu-devel` | 2 (g-175, 176) | 2 hours | same as `gpu` (paid) | small, often the longest wait |
| `compute` | 155 | 5 days | CPU 1 | 1 SHr per compute node-hour; the default partition |
| `compute-limited` | 155 | 1 day | **CPU 0 (free)** | 5 concurrent jobs per account (QoS `limitedqueue`) |
| `compute-devel` | 5 (c-156…160) | 2 hours | CPU 1 | MaxNodes unlimited (the guide's "2 nodes" is outdated) |
| `compute-long` | 2 | 10 days | CPU 1 | QoS `longqueue`: 1 node per job, 1 job per account |
| `memory` / `-limited` / `-long` | 10 / 2 / 2 | 5 d / 2 d / 10 d | CPU 4, mem 0.128/GB; `-limited` **CPU 0, mem 0 (free)** | |

**Slurm 25.05.4** (the guide says 24.05: outdated). **Default time when `-t` is missing: 6 h** (30 min on `-devel`, 5 d on
`-long`) — so always pass `-t`. `DefMemPerCPU`: 7600 MB `gpu`, 1900 MB `compute`, 32000 MB `memory` (so `-c 16` on gpu gives
121.6 GB). Per-account limits: 5120 CPUs, 160 GPUs, 256 jobs. Backfill scheduler with multifactor priority (weights:
Partition 1,000,000, Age 100,000, FairShare 100,000, QOS 50,000, JobSize 10,000). Node-level maintenance reservations appear
often (4 between 2026-12-15 and 12-29): `scontrol show reservation`. `PriorityFlags=MAX_TRES`,
`AccountingStorageEnforce=associations,limits,safe` **(read)**.

## 3. Budget, billing and price

**Your allocation:** `sbalance` shows it (Allocation, Used, Remaining in SHr). The project QoS (named like the account) holds
it as `GrpTRESMins billing = <SHr> x 7680`, usually `NoDecay` (it does not refill). Example: a 108-SHr POC project showed
`GrpTRESMins billing=829440` (= 108 x 7680). One allocation may be shared by several repos or members: read the ledger.

**How an SHr is counted (read from `/usr/local/lib/python3.12/site-packages/sbalance/slurm.py`):**
- a job's billing-minutes = `AllocTRES billing` x elapsed minutes; SHr = billing-minutes / **7680** (`SERVICE_HOUR_FACTOR`;
  7680 = 128 cores x 60 min, one compute node-hour);
- with `MAX_TRES`, a job's `billing` is the **largest** of its weighted TRES, not their sum: on `gpu`/`gpu-devel`,
  billing = max(CPUs x 6, GPUs x 96, memory GB x 0.75). A full GPU node bills 384 (= 4 x 96 = 64 x 6).
- `sbalance --estimate gpu` (or `-g`) converts the balance at 3 SHr per GPU node-hour: 108 SHr = 36.00 GPU node-hours **(read)**.

**Worked examples (gpu / gpu-devel):**

| Job | billing | SHr per hour |
|---|---|---|
| 1 A100, `-c 16`, default memory (121.6 GB) | max(96, 96, 91.2) = 96 | **0.75** |
| 1 A100, `-c 17` | 102 (CPU sets it) | 0.80 |
| 1 A100, `-c 64` | 384 | 3.00 (a whole node's price) |
| 2 A100, `-c 32` | 192 | 1.50 |
| 4 A100 (full node) | 384 | **3.00** |
| 1 A100 for 10 minutes | 96 | 0.125 SHr in all |
| anything on `gpu-limited` | 0 | **0** |

So **1 SHr = 1.33 A100-hours on `gpu`**; e.g. 108 SHr = 144 A100-hours = 36 GPU node-hours. Rule: per GPU ask at most 16
CPUs and 128 GB, or CPU or memory sets the bill. Slurm reserves the SHr of the **whole request** (`-t` x billing) at submit: a
request bigger than the balance sits in `QOSGrpBillingMinutes` forever, so ask for what is needed.

**The free-sbatch guard (recreate it under your own project dir, e.g. `/project/<project-dir>/bin/free-sbatch`).** The billing
weights of the free partitions can change without notice, so every free submit goes through a small script, never a bare
`sbatch`. A working script with this logic: [`templates/free-sbatch`](templates/free-sbatch) (usage
`LANTA_LEDGER=/project/<project-dir>/ledger.tsv free-sbatch <who> '<purpose>' <job-script>`; it was re-written for this
skill and tested against stand-in Slurm commands, not yet on LANTA itself: test it there, e.g. it must refuse `gpu` with
exit code 4, before relying on it). Its logic:
1. Arguments: `<repo-or-member> '<purpose>' <job-script>`.
2. Find the partition (e.g. from the script's `#SBATCH -p` / `--partition` line; check how a working guard does it); refuse if
   it cannot be determined.
3. `scontrol show partition <p> -o`, extract `TRESBillingWeights=...`; **refuse (non-zero exit) unless the field exists and
   every weight in it is 0** (`CPU=0.0,GRES/gpu=0.0`, ...). Missing field, a parse failure or any non-zero weight = refuse.
4. Record the SHr balance before (`sbalance` line for the account).
5. `sbatch <job-script>`, capture the job id; refuse to write anything if sbatch failed.
   Submit with `sbatch -p <the partition it checked>`, so an `SBATCH_PARTITION` variable cannot send the job elsewhere.
6. Append the ledger line (section 7): date, job id, who, partition, GPUs, time limit, purpose, approval
   `free: weights 0 checked <time>`, est. SHr 0, balance before, actual SHr (empty), state `submitted`.
7. Print the job id and remind: check `billing=0` once it starts (rule 3), complete the ledger line after it ends.
(A guard like this, tested 2026-12-15, refused `gpu` with rc 4; the free `compute-limited` build jobs from 6808018 on went through it.)

**Official rate table (ThaiSC, `https://thaisc.io/th/pricing` and `/en/pricing`, read 2026-12-15; the table is the image
`https://tscapi.nstda.or.th/uploads/New_LANTA_PRICING_EN_dc255c5ec9.webp`, read by eye):** SHr per use — compute node 1 per
node-hour, memory node 4 per node-hour, GPU node 3 per node-hour, **GPU card 0.75 per card-hour**. These agree exactly with
the billing computed from `sbalance`'s source above (two independent sources).

**Price (official page):** government / education in Thailand **15 THB per SHr**; companies registered in Thailand 45 THB per
SHr; international corporations are a category on the page's calculator with **no rate shown** (a figure of "70 THB" seen
elsewhere is not on the page: unconfirmed). Page examples: compute node-hour 1 SHr x 15 = 15 THB; GPU node-hour 3 SHr x 15 =
45 THB. So 1 A100-hour = 0.75 x 15 = 11.25 THB at the academic rate, and 108 SHr ≈ 1,620 THB. "Minimum budget per project:
5,000 baht" (≈ 333 SHr ≈ 444 A100-hours); "The project has a validity period of 1 Year from the day the Account is received"
(paid projects; POC projects carry their own dates). Included: Project Home 5 TB, User Home 100 GB. The page says nothing of
free partitions (that they are free is read from Slurm, section 2). Older source with the same academic row: the ThaiSC 2025
PDF `https://tscapi.nstda.or.th/uploads/EN_LANTA_HPC_28_2_68_251e8f66ad.pdf`.

**What it means for plans:** count A100-hours as SHr / 0.75, not SHr. A whole-suite plan of ~2,400 A100-hours (≈ 1,800 SHr ≈
27,000 THB) is ~17x a 108-SHr POC allocation: such a plan needs the free `gpu-limited`, a purchase, or a smaller plan.

### Queue waits (read 2026-12-15 ~13:00, `sbatch --test-only`, which submits nothing)

| Partition | Load | Estimated start of a 1-GPU 10-min job |
|---|---|---|
| `gpu` | 21 pending | ~1.5 h |
| `gpu-limited` | 515 pending, 168 running, oldest pending 11 days (reason Priority) | ~2 h estimated; a real 1-GPU 13-s job started in ~1 min by backfill |
| `gpu-devel` | 82 jobs | ~3.5 h |

Short `-t` helps backfill. Re-check before planning: `squeue -p <part> -h -t PD | wc -l` and
`sbatch --test-only -A <project> -p <part> --gpus=1 -c 16 -t 10 --wrap=true` (prints "to start at", creates no job; confirm
with `squeue -u $USER`).

## 4. Storage (read)

| Path | Quota | Use |
|---|---|---|
| `/home/<user>` | 100 GB, 600 k inodes | dotfiles, small scripts only |
| `/project/<project-dir>` | 5 TB, 50 M inodes by default (shared by every member of the project) | sources, builds, models, run records, envs |
| `/scratch/<project-dir>` | Lustre flash pool (963 TB, shared by all users; guide: 900 TB) **(read)**; per-project quota **(unknown)**; purged 30 days after last access (guide) | temporary, large, re-creatable |

`myquota` shows usage. Project and scratch dirs are group `<project>` with SetGID; a file with the wrong group is charged to
your home quota (`chgrp -R <project>`, `chmod g+s`; copy with `rsync -rvz`, never `-a`). Check the quota before a large
download (a 4-bit 27B GGUF is ~15 GB; bf16 checkpoints of large models are 50-600 GB).

**Layout, an example** (a shared project used by two repos):
```
/project/<project-dir>/
  ledger.tsv        # every job of every repo (section 7)
  bin/free-sbatch   # the only way to submit to a free partition (section 3)
  models/           # shared weights, one copy for all, <org>__<name>/
  <repo-a>/{src,build,runs,env}/
  <repo-b>/{src,build,runs,env}/
/scratch/<project-dir>/{<repo-a>,<repo-b>}/
```

## 5. Software (read)

- System: gcc 7.5 (too old for e.g. llama.cpp), Python 3.6.15, git 2.51. Do not build with them.
- **Always name the module version**: defaults move (`cuda` defaults to 13.0, `cray-python` to 3.12.12, EasyBuild to 5.2.0;
  the login default set is CPE 26.03: cce 21.0.0, cray-mpich 9.1.0, PrgEnv-cray 8.7.0). `Miniforge3/25.3.0-3` provides shared
  envs `pytorch-2.8.0` and `tensorflow-2.20.0` (conda-forge only, mamba 2.1.1); the `Miniconda` module is gone; **no `uv`**
  on the system (the guide's uv pages need a user install). EasyBuild 4.7.0, 4.9.4, 5.2.0.
- Modules: `gcc-native/13.2`; `gcc-native-mixed/12.3`, `13.2`, `14`, `14.2`; `gcc-mixed/11.2.0`, `12.2.0`;
  `cuda/10.2, 11.0, 11.7, 11.8, 12.0, 12.6, 12.9, 13.0`; `cuda-compat/13.0, 13.3`; `cpe-cuda/22.12, 23.03, 23.09`;
  `PrgEnv-nvhpc/8.3.3, 8.4.0`; `CrayNVHPC/23.03`; `CMake/3.22.1, 3.26.4, 3.31.8`; `cray-python/3.9.13.1, 3.10.10, 3.11.7,
  3.12.12`; `Mamba/23.11.0-0`; `Apptainer/1.1.6`; `nccl/2.18.1-1+cuda11.0`; `aws-ofi-nccl/1.6.0+cuda11.7, +cuda12.6`.
- Python environments: `module load Mamba/23.11.0-0` (or `Miniforge3/25.3.0-3`), environments under
  `/project/<project-dir>/<repo>/env/` (not home: 100 GB and inode limits); channels `conda-forge`/`bioconda` only
  (`defaults`/`anaconda` cause the `[Errno 101] Network is unreachable` failure and need a paid licence).
- Network (official guide, LANTA overview page): **compute, GPU and memory nodes have NO internet access** — every model,
  dataset, wheel and container is fetched before `sbatch`. The frontend `lanta.nstda.or.th` has limited-speed internet and
  **a download or transfer over 5 minutes is forbidden there**; large downloads (model weights) go through the transfer node
  `transfer.lanta.nstda.or.th` (high-speed internet; `sbill`/`sinteract` not available there; its login needs its own OTP).
  The frontend reached huggingface.co and github.com on 2026-12-15 **(read)**.
- **CUDA (read 2026-12-15):** the GPU node runs driver **580.65.06** = native CUDA **13.0** (`nvidia-smi` in job 6807771;
  the frontend's image packages agree). `cuda-compat/13.0` carries libcuda 580.95.05 and `cuda-compat/13.3` carries libcuda
  **610.43.02**: with it, programs built for CUDA up to **13.3** run on the A100 (forward compatibility, datacenter GPUs).
  Toolkits (`nvcc`) installed: 10.2, 11.0, 11.7, 11.8, 12.0, 12.6, 12.9, **13.0** (HPC SDK 22.7 … 25.9); `cuda/12.6` gives
  nvcc 12.6.77. The official guide's "565.57.01, CUDA up to 12.7 (June 2025)" is outdated.

## 6. Build and job template

Build on the login node only if short and light (`-j8` at most); otherwise as a CPU job on the free `compute-limited`
(through the guard). The A100 is `sm_80`:
```
module purge
module load gcc-native/13.2     # NOT gcc-native-mixed: after a purge it cannot load (job 6808018 failed on it)
module load cuda/13.0           # newest nvcc on LANTA; cuda/12.6 also works (driver 580 = CUDA 13.0)
module load CMake/3.31.8
export CC=gcc CXX=g++ CUDAHOSTCXX=g++
cmake -B build-sm80 -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=80 -DGGML_NATIVE=OFF -DLLAMA_CURL=OFF -DCMAKE_BUILD_TYPE=Release
cmake --build build-sm80 --target llama-server -j 64
```
(Each `module load` on its own line: a load inside a pipe has no effect.) Measured: a llama.cpp fork built this way with
`cuda/12.6` and `-DGGML_NATIVE=OFF` as a free `compute-limited` job, 64 CPUs, in **2 min 16 s** (job 6808053, 0 SHr). A
rebuild with `cuda/13.0` and `GGML_NATIVE` on (job 6808282, to match one project's local build flags) was submitted the same
day and COMPLETED in 2 min 26 s (0 SHr). Keep `GGML_NATIVE=OFF` unless the build runs on a node with the GPU nodes' CPU (EPYC
7713), never with native on from a login node whose CPU you have not checked. An sm_80 build is another environment than a build
for another card: name the machine on every number (e.g. `<weights> · <engine> · LANTA A100`) and never pool it with results
from elsewhere.

Job template (smallest first: 1 GPU, minutes; a commented copy is
[`templates/job-gpu-limited.sbatch`](templates/job-gpu-limited.sbatch)):
```
#!/bin/bash
#SBATCH -A <project>
#SBATCH -p gpu-limited    # free, 1 day max (submit via the guard); or gpu (paid, 5 d), gpu-devel (paid, 2 h)
#SBATCH -N 1
#SBATCH --gpus=1
#SBATCH -c 16             # <= 16 per GPU, or CPU sets the bill on paid partitions
#SBATCH -t 00:10:00       # always
#SBATCH -J <repo>-<short-name>
#SBATCH -o /project/<project-dir>/<repo>/runs/%x-%j.out
module purge
module load gcc-native/13.2
module load cuda/13.0
nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv
# servers bind 127.0.0.1 only
```
After the job: `sacct -j <id> -X -o JobID,Partition,Elapsed,AllocTRES%60,State` and `sbalance`; complete the ledger line.
The first job of a new project should be this template alone (a few minutes): it reads the A100, the driver, and what one job
really costs.

## 6b. How to use LANTA, step by step

Full official guide, condensed with commands and source URLs: [`reference-official-guide.md`](reference-official-guide.md);
every checkable statement was checked on the live system on 2026-12-15 (`> Live check` lines; 22 found OUTDATED — the live
value wins, and this SKILL.md already carries the corrections). Read it for anything not below. The order of a piece of work:

1. **Check the login works:** `run 'hostname' 15` with your helper; if not connected, `connect` (section 1).
2. **Read the state:** `sbalance` (balance; `-g` GPU estimate), the ledger, `myquota`, `squeue -u $USER`. LANTA tools: `sbill`
   (`sbill -j <jobid>`, `sbill -S <start> -E <end> -A <project>`), `sinteract` (`-A <project>` skips the account menu),
   `sbalance`, `myquota` (frontend only). `myqueue` is only a login-shell alias for `squeue -u $USER` (absent in a non-login
   `bash -s` shell). `sbill -S <t>` = jobs that END after t, `-E <t>` = jobs that START before t (the guide words it
   differently); see `sbill --help`.
3. **Prepare on the frontend only what its policy permits** (guide, "LANTA Frontend Usage Policy"): job scripts, editors, `git`,
   compiling, `pip`/`mamba`/EasyBuild installs (EasyBuild `--parallel` < 8, the default 128 gets killed), `apptainer pull/build`,
   small `scp`/`rsync`/`sftp`, `cp`/`mv`, listed pre/post-processing. **Forbidden:** any other program (no inference engine, no
   model run, no test suite, no benchmark), cron jobs, a transfer or download over 5 minutes (use the transfer node), Git LFS
   for large files. ThaiSC may kill commands that break it.
4. **Fetch everything the job needs before it runs** (no internet on nodes): sources by `git clone` into
   `/project/<project-dir>/<repo>/src/`, weights to `/project/<project-dir>/models/` through the transfer node, Python envs
   (`module load Mamba/23.11.0-0`, `conda create -p /project/<project-dir>/<repo>/env/<name>`, conda-forge/bioconda only; or
   `uv` / `cray-python` venvs per the guide).
5. **Build** (section 6).
6. **Report and get the OK where one is needed** (rule 3), with partition, GPUs, CPUs, `-t`, expected SHr.
7. **Submit and write the ledger line** (free partition: the guard writes it; paid: `sbatch` after the OK, then write it yourself). Never `bash job.sh`: that
   runs on the frontend. GPU options as the guide writes them:
   `-p gpu -N 1 --gpus-per-node=<n> --ntasks-per-node=<n> -c 16 -t <hh:mm:ss> -A <project> -J <name>`. Use `srun` inside the
   job for multi-task launches (never `mpirun`/`mpiexec`). Interactive work (approved like any job on a paid partition):
   `sinteract -A <project> -p gpu -G 1 -c 16 -t 01:00:00` (default 1 core on `compute-devel` for 30 min; with `-p gpu` and
   no `-t`, 6 h).
8. **Watch:** `squeue -u $USER` / `squeue -j <id>`, `scontrol show job <id>`, the `-o` log file. Pending reasons:
   `Priority`/`Resources` = wait; `QOSGrpBillingMinutes` = not enough SHr for the whole request; `ReqNodeNotAvail, Reserved
   for maintenance` = the time limit crosses a maintenance window: `scancel` and resubmit with a shorter `-t`.
9. **Stop as soon as the question is answered:** `scancel <id>`.
10. **Close out:** `sbill -j <id>` (or `sacct -j <id> -X -o JobID,Elapsed,AllocTRES%60,State`), `sbalance`, complete the
    ledger line, copy the records back (small: `run 'cat ...'`; large: one `rsync -rvz` — never `rsync -a`, it keeps the
    wrong group and charges the wrong quota; fix with `chgrp -R <project>` and `chmod g+s`), record the job in your repo.
11. **Scratch** `/scratch/...` is purged 30 days after last access (guide): nothing there that cannot be re-made.

## 6c. Common tasks

`R '<commands>'` below means "run on LANTA" with the method set up in First-time setup: Windows
`~/.lanta/lanta.sh run '<commands>' [timeout]`; macOS / Linux with ControlMaster `ssh lanta '<commands>'`. Start every
`R` that needs them with its own `cd` and `module load` lines. `<P>` = `/project/<project-dir>`, `<F>` = the researcher's
sub-folder in it. Read-only tasks need no OK; the others follow "Working with a researcher who is not a Linux user".

**Check the balance** (read-only). `R 'sbalance; sbalance -g'`. Say: "The project has <Remaining> SHr left of
<Allocation> (≈ <Remaining / 0.75> A100-hours on the paid `gpu` partition, ≈ <x 15> baht at the academic rate). Free
partitions do not use it." Add what the ledger shows each member used, if it is shared.

**Check the queue and past jobs** (read-only; real numbers only, never an estimate from memory).
- Their jobs now: `R 'squeue -u $USER -o "%.10i %.14P %.24j %.2t %.10M %.10l %R"'` (`ST`: `R` running, `PD` waiting;
  the last column is why it waits, section 6b step 8).
- Their jobs of the last days: `R 'sacct -u $USER -S now-3days -X -o JobID,JobName%24,Partition,State,Elapsed,AllocTRES%50'`.
- How busy a partition is: `R 'squeue -p gpu-limited -h -t PD | wc -l; squeue -p gpu-limited -h -t R | wc -l'`;
  a start estimate without submitting: `R 'sbatch --test-only -A <project> -p gpu-limited --gpus=1 -c 16 -t 10 --wrap=true'`
  (section 3, "Queue waits": the estimate can be far off; say so).

**Upload data or a model.**
- Small (well under 5 minutes, a few MB): through the open session as base64 (no new OTP): locally
  `base64 -w0 <file>; echo`, then `R 'echo <base64> | base64 -d > <F>/<file>'`; or, for code, `R 'cd <F> && git clone <url>'`.
- Large (a model, a dataset, anything over 5 minutes): **through the transfer node** (section 1, "Moving files"). It is a new
  login with its own OTP. Tell the researcher it will ask for one, then, in the background:
  Windows: `SSH_ASKPASS=~/.lanta/askpass.sh SSH_ASKPASS_REQUIRE=force scp -o BatchMode=no -o PreferredAuthentications=keyboard-interactive,password -r <local> lanta-transfer:<P>/<dest>`
  and ask them to write the OTP into `~/.lanta/otp`; macOS / Linux: `scp -r <local> lanta-transfer:<P>/<dest>` (or
  `rsync -rvz`, **never** `rsync -a`), which they may need to run in their own terminal to type the password and code.
  Check the quota first (`R 'myquota'`). Afterwards `R 'ls -l <P>/<dest>'`: the group must be the project id
  (otherwise `chgrp -R <project> <dest>`, section 4). Weights shared by the project go under `<P>/models/`.
- From the internet: the nodes have none (section 5). Small downloads on the frontend (under 5 minutes); large ones on the
  transfer node or via the researcher's computer and `scp` (an interactive login on the transfer node is not tried yet).

**Build code.** Short and light (`-j8` at most) on the login node; anything bigger as a CPU job on the free `compute-limited`
partition through the guard. Write a job script with `#SBATCH -p compute-limited`, `-N 1`, `-c 64`, `-t 00:30:00`, the module
lines of section 6 (each on its own line) and the build commands, then submit it as below. Tell the researcher it costs 0 SHr.

**Submit a job on a free partition.** Start from [`templates/job-gpu-limited.sbatch`](templates/job-gpu-limited.sbatch); fill in
the placeholders, keep `-t` short, then:
```
R 'mkdir -p <F>/runs'
R 'cd <F> && LANTA_LEDGER=<P>/ledger.tsv <P>/bin/free-sbatch <who> "<purpose>" <script>'
```
Exit 4 = the partition is not free (do not work around it: tell the researcher, and a paid run needs their approver's OK).
Never `bash <script>` (that runs it on the login node). Tell them the job id and that it is free.

**Submit a job on a paid partition.** Only after the approver's yes for that job, given the partition, GPUs, CPUs, `-t` and
the expected SHr (section 3, worked examples) and baht. Then `R 'cd <F> && sbatch <script>'` and write the ledger line yourself.

**Watch a job** (read-only).
- `R 'squeue -j <id>'`; once it runs, the free-job check: `R 'scontrol show job <id> | grep -o "billing=[0-9]*"'` must show
  `billing=0` or nothing (otherwise `scancel <id>` at once and tell them; rule 3).
- Its log: `R 'tail -n 40 <F>/runs/<name>-<id>.out'`.
- Poll at a sensible pace (every few minutes, not every second), and tell them when it starts and when it ends.

**Fetch results.**
- Small text: `R 'cat <file>'`; a small binary file: `R 'base64 -w0 <file>; echo'`, decode locally with `base64 -d`.
- Large: `scp -r lanta-transfer:<P>/<path> <local>` (Windows with the askpass variables, as for upload; a new OTP).
- Then fill the ledger line (`sacct -j <id> -X -o JobID,Elapsed,AllocTRES%60,State`, `sbalance`) and their
  `lanta-log.md`, and give the plain-words report.

**Cancel a job.** `R 'scancel <id>'`. Ask first (it throws away the work so far), unless the free-job billing check failed.

**Clean up.** List first: `R 'du -sh <F>/* | sort -h | tail'`, `R 'myquota'`. Delete only with the researcher's yes, and only
under their own sub-folder (never another member's files, never shared `models/` without the owner). `/scratch` is purged
after 30 days without access anyway (section 4). At the end of a session: `~/.lanta/lanta.sh close` (Windows) or
`ssh -O exit lanta` (macOS / Linux).

## 7. The ledger (e.g. `/project/<project-dir>/ledger.tsv`)

Tab-separated, one header line; one line per job, written at submit and completed after (example:
[`templates/ledger.tsv.example`](templates/ledger.tsv.example)):
`date  job_id  who  partition  gpus  time_limit  purpose  approved_by(who, date | free: weights 0 checked <time>)  est_SHr  balance_before  actual_SHr  state`
(`who` = the repo or member the job belongs to.)
Each repo also records its jobs in its own tree (results folder or ledger). Before asking for a new job, read the ledger and
`sbalance`, and state in the request what each repo or member has used and what is left. Where several repos share one
allocation, the split is the allocation owner's call; until one is set, name any job that would take more than 10 % of the
remaining balance as such in the request.

## 8. Support and documents

ThaiSC: `thaisc-support@nstda.or.th` (ticket template in the reference, section 9.5), user guide `http://thaisc.io/en/docs`,
Quick Start Guide `https://thaisc.atlassian.net/wiki/x/CAClGg`, announcements on Facebook @thaisupercomputer. The login motd
carries policy news (read it with `cat /etc/motd` after a long break). PI-only actions (add a member, buy SHr, extend the
project, more storage) are on the thaisc.io portal (reference, section 9.4).

## 9. Open unknowns (measure, then move the fact up and date it)

- `use-local-tmp` NVMe speed.
- `/scratch` per-project quota; whether the 30-day purge (guide) is still enforced.
- Whether `gpu-limited` stays free (the guard checks every time), and how long its queue really takes for longer jobs.
- The foreign-company rate (not on the pricing page).
- The transfer node: does not resolve inside the cluster (NXDOMAIN from the frontend), only publicly; scp to it works, an
  interactive login there (e.g. for `wget`) not tried yet.
