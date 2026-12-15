# Setup on the researcher's computer (agent-led): local setup and first-time setup

> ไฟล์นี้ย้ายมาจาก [`../SKILL.md`](../SKILL.md) ทั้งหัวข้อโดยไม่แก้เนื้อหา เพื่อให้ SKILL.md สั้นลง เขียนเป็นภาษาอังกฤษสำหรับ agent
> ป้าย (read), (guide ...), (ours), (Slurm), (unknown) มีความหมายตาม SKILL.md หัวข้อ "About this skill"; "section N" หมายถึงหัวข้อ N ของ SKILL.md (ตารางเส้นทางใน SKILL.md บอกว่าแต่ละหัวข้ออยู่ไฟล์ไหน) กฎใน SKILL.md ชนะเสมอ
> Moved verbatim from SKILL.md. Tags as defined in SKILL.md "About this skill"; "section N" = SKILL.md section N (its routing table maps each one to its file).

## Local setup on this machine

Before connecting, read `~/.lanta/LOCAL.md` (on Windows `%USERPROFILE%\.lanta\LOCAL.md`) if it exists. It holds what is
specific to this machine and person: the LANTA username, the ssh config entry, where the password file is, the names and
commands of the local helper scripts (connect / run / status / close, the askpass script, upload scripts), the project's
paths on LANTA. **Never copy its contents into a repository, an issue, a commit or a log**; refer to it by name. If it does
not exist, run "First-time setup (agent-led)" below with the researcher, which ends by writing `LOCAL.md`.

**Where things live on the researcher's computer** (ours):

| What | Windows | macOS / Linux |
|---|---|---|
| This skill, Claude Code | `%USERPROFILE%\.claude\skills\lanta\` (a copy, or a junction made in PowerShell: `New-Item -ItemType Junction -Path "$HOME\.claude\skills\lanta" -Target <the clone>\skills\lanta`) | `~/.claude/skills/lanta/` (copy or `ln -s`) |
| This skill, Codex and agents that read `~/.agents/skills` | `%USERPROFILE%\.agents\skills\lanta\` | `~/.agents/skills/lanta/` |
| Helpers and `LOCAL.md` | `%USERPROFILE%\.lanta\` | `~/.lanta/` |
| Password file | `%USERPROFILE%\.lanta.env` | `~/.lanta.env` |
| ssh config | `%USERPROFILE%\.ssh\config` | `~/.ssh/config` |

In Git Bash, `~` is the Windows profile folder (`C:\Users\<name>`), so `~/.lanta` and `%USERPROFILE%\.lanta` are the same
folder (read: one PC). Another agent: put `SKILL.md` where it reads instructions and keep `templates/` next to it.

**Can this agent keep a background process?** The helper (section 1) needs the agent's shell to leave a background `ssh`
running between tool calls. Test it once, before the first login, with nothing of LANTA in it: run `sleep 300 & echo $! >
~/.lanta/bgtest.pid`, then **in the next tool call** `kill -0 "$(cat ~/.lanta/bgtest.pid)" && echo alive || echo gone`, then
`kill "$(cat ~/.lanta/bgtest.pid)"; rm -f ~/.lanta/bgtest.pid`. `alive` → the helper works here (read: Claude Code with Git
Bash on Windows kept it). `gone` → this agent cannot keep the session: use section 6h's route (the researcher types, the
agent writes the commands). Record the result in `LOCAL.md`.

## First-time setup (agent-led)

Do these in order with the researcher, saying what each step is for. Never overwrite an existing file: check first
(`[ -e <file> ]`), and if it exists, read it (except the password file) and keep it. The templates are in this skill's
`templates/` folder (`<skill>` below = the folder SKILL.md is in, e.g. `~/.claude/skills/lanta`).

**0. Prerequisites (the researcher does these, not you; ask which are done):**
- **Windows only, first of all: Git for Windows** (https://git-scm.com/download/win, the default options). It brings
  "Git Bash" and `ssh`; every later step that says "open Git Bash" needs it, and so does the agent's helper. Check: the
  Start menu has "Git Bash", or in PowerShell `Get-Command git, ssh` finds both. Installing it is their decision on their
  computer (it may need an administrator); the agent does not install it for them (ours).
- **A ThaiSC portal account** on https://thaisc.io (sign up, verify the email, an identity check with the Thai ID card)
  (guide §9.1). It is **not** a LANTA account: "ThaiSC user account is NOT LANTA HPC account" (guide §9.1).
- **Membership of a project.** The project's PI submits the proposal, then invites members from the portal ("Add a Team
  Member"); the member accepts the email invitation and agrees to the agreements ("JOIN THIS PROJECT"); the LANTA account
  email arrives 1-3 business days later (guide §9.1, §9.3, §9.4). No invitation yet → they ask their PI, not ThaiSC.
- **The Authenticator app**: Google Authenticator (Android / iPhone) set up by scanning the QR code from ThaiSC's email, or
  by typing the secret key (guide §1.3); ThaiSC's how-to also shows the Chrome extension "Authenticator" (scan, Manual Entry
  with issuer `lanta`, the secret and the username, or Import QR Image; guide-howto p.431980548). The secret and the QR are
  credentials: they never go into a chat, a repository or a cloud note.
- **A forgotten or expired password**: reset through ThaiSC support, `thaisc-support@nstda.or.th`, up to 2 working days
  (guide §9.5); a self-service reset page is not stated in the guide (unknown: ask support). The portal password is a
  separate one (guide §1.1).
- **The very first login must be by hand**, because LANTA forces a password change on it (`Current password:`, `New password:`,
  `Retype new password:`, guide p.394559489), which no script may answer. The template `askpass.sh` stops ssh on any prompt
  with `new`, `again`, `retype`, `expire`, `change` or `current` in it (section 1); an older copy without that branch
  answers every prompt containing "pass" with the stored password, so it would send the old password as the new one (ours).
  The same holds later: if LANTA ever asks to change an expired password, the helper's login stops and the researcher
  does the change by hand in their own terminal, then writes the new password into the password file (step 4).
  Tell them to open a terminal (Windows: "Git Bash", from the first item of this step; macOS: "Terminal") and type `ssh <user>@lanta.nstda.or.th`, then the
  password, the 6-digit code, and the new password twice (guide §1.3). Ask them whether this is done. Before they type the
  password the first time, ssh shows the host key fingerprint and asks `yes/no`: see section 6g, "Security".
- **After one failed login, stop and ask the human.** Never retry a login in a loop, by hand or by script: how many failures
  lock the account, and for how long, is (unknown; not in the guide — ask ThaiSC support before testing it). Find the cause
  first, without reading the password file:
  - the file still holds the placeholder: `grep -c PUT_PASSWORD_HERE ~/.lanta.env` (`1` = not filled);
  - it is empty or oddly short: `wc -c ~/.lanta.env` (a byte count only);
  - it was saved with a BOM or Windows line ends: `file ~/.lanta.env` (prints e.g. "UTF-8 (with BOM) text, with CRLF line
    terminators", never the content; read: Git Bash has `file`); a BOM breaks the file: ask them to re-save it as UTF-8
    without BOM;
  - the code was late or reused: `~/.lanta/prompts.log` and `~/.lanta/out.log` show the prompts, never the answers;
  - a stale `~/.lanta/otp` from an earlier try: `rm -f ~/.lanta/otp` (the helper's `connect` does it too);
  - the wrong username in `~/.ssh/config`.
  Fix the cause, then **one** more try together with the researcher, a fresh code typed right after you say "ready". That
  retry is the one; if it fails too, stop and draft a support email for them (section 8). (A safety net, ours: the
  template `askpass.sh` stops ssh instead of sending an empty password when the password file is missing or unfilled, or
  when no code arrives within 3 minutes. An empty answer would count as a failed login.)

**1. Check the tools** (read-only): `ssh -V`, `bash --version`. On Windows the agent's shell must be Git Bash (comes with
"Git for Windows", step 0); if missing, stop here and ask them to install it from git-scm.com. On Windows, also note: Git Bash has no `rsync`
(use `scp`). Check where the skill is installed and that the agent can keep a background process ("Local setup", above).

**2. The local folder and helpers:**
```
mkdir -p ~/.lanta && chmod 700 ~/.lanta
[ -e ~/.lanta/lanta.sh ]   || cp <skill>/templates/lanta.sh   ~/.lanta/
[ -e ~/.lanta/askpass.sh ] || cp <skill>/templates/askpass.sh ~/.lanta/
chmod +x ~/.lanta/lanta.sh ~/.lanta/askpass.sh
```
**Helpers from before this version** (setup never overwrites them): `grep -c ssh.pid ~/.lanta/lanta.sh` → `0` = the old
`lanta.sh`, whose `close` leaves `ssh` and `tail` running; `grep -c stop_ssh ~/.lanta/askpass.sh` → `0` = the old
`askpass.sh`, which answers with an empty password or code instead of stopping; `grep -c retype ~/.lanta/askpass.sh` →
`0` = an older `askpass.sh` with no password-change stop, which would answer "New password:"
with the old password. Any of these three: tell the researcher, and with their yes,
while not connected (`~/.lanta/lanta.sh status` → not connected, and section 1 "Before `connect`" steps 1-2 show no
session): keep a copy (`cp ~/.lanta/lanta.sh ~/.lanta/lanta.sh.old`,
the same for `askpass.sh`), copy the new templates over, then check the `LANTA_PASS_FILE=` line of the new `askpass.sh`
against the old one (a researcher may have moved the password file, section 6g).

**3. The ssh config.** Ask for their LANTA username (not a secret). If `grep -q '^Host lanta' ~/.ssh/config` finds nothing,
append the two blocks of `templates/ssh_config.example` with `<user>` replaced (`mkdir -p ~/.ssh` first). Windows / Git
Bash: no ControlMaster lines. macOS / Linux: see step 6b.

**4. The password file (Windows route, and macOS/Linux if they choose `lanta.sh`).** Create it only if it does not exist,
with a placeholder, readable only by them:
```
[ -e ~/.lanta.env ] || { printf "LANTA_PASS='PUT_PASSWORD_HERE'\n" > ~/.lanta.env; chmod 600 ~/.lanta.env; }
```
Then tell them: "Open this file in your own editor (Windows, in Git Bash: `notepad "$USERPROFILE/.lanta.env"`; in
PowerShell: `notepad "$HOME\.lanta.env"`; in the old Command Prompt: `notepad %USERPROFILE%\.lanta.env`; macOS:
`open -e ~/.lanta.env`), replace `PUT_PASSWORD_HERE` with your LANTA password, keep the quotes, save. Use the **new**
password, the one you set at your first login (step 0), not the one from ThaiSC's account email. If your password
contains a `'`, write it as `'\''`. Save as UTF-8 (Notepad's default), not 'UTF-8 with BOM'." The forms differ because
`%USERPROFILE%` is expanded only by the Command Prompt; Git Bash and PowerShell print it literally (ours: shell syntax,
not tried on every Windows version). Then check it was filled **without reading it**:
`grep -c PUT_PASSWORD_HERE ~/.lanta.env` → `0` means filled. You never open, print, copy or upload this file, and you do
not read it later either. (It lives outside every repository; never `git add` it.)

**5. LOCAL.md.** `[ -e ~/.lanta/LOCAL.md ] || cp <skill>/templates/LOCAL.md.example ~/.lanta/LOCAL.md`, then fill in what is
known (username, OS, connection method); the project id and folder come in step 7.

**6a. First connect, Windows (Git Bash) — the persistent shell** (section 1):
- The host key first: the helper cannot answer ssh's `yes/no` question about a new host (section 6g, "The host key"), so
  the researcher's own first login (step 0) must already have put `lanta.nstda.or.th` into `~/.ssh/known_hosts`. Check:
  `ssh-keygen -F lanta.nstda.or.th >/dev/null && echo known || echo unknown`. `unknown` → they log in once by hand in
  their own Git Bash, compare the fingerprint as 6g says, and you record it in `LOCAL.md`.
- The checks of section 1, "Before `connect`" (never connect over a live session), then `~/.lanta/lanta.sh connect`, then tell them: "Open your Authenticator app and type the code that is showing now:
  `! echo <the 6 digits> > ~/.lanta/otp`" (or the command for their terminal, SKILL.md "Passwords and Authenticator codes" under "Working with a researcher who is not a Linux user"). The helper waits up to 3 minutes for
  the file; the code itself is only good for its 30-second window, so it must be the current one.
- `~/.lanta/lanta.sh run 'hostname' 30` must print a login node name (e.g. `x3002c0s9b0n0`). If not: read
  `~/.lanta/out.log` and `~/.lanta/prompts.log` (they hold prompts and ssh messages, never the password), translate the
  problem (wrong password → they fix the file; code too late → a new code), `~/.lanta/lanta.sh close`, and **stop: tell
  them what failed and retry only when they say so** (one failed login is the limit before asking, step 0).
- From now on every LANTA command is `~/.lanta/lanta.sh run '<commands>' [timeout]`.

**6b. First connect, macOS / Linux — ControlMaster.** ssh's ControlMaster works here (it fails only with Git Bash's OpenSSH
on Windows), and it is simpler: **no password file at all.** *(Not yet tested on LANTA as of 2026-12-15; the Windows route
is the tested one. If it fails, use 6a's `lanta.sh`, which also runs on macOS and Linux.)*
- Uncomment the `ControlMaster auto` / `ControlPath` / `ControlPersist` lines of the ssh config (both blocks) and run
  `mkdir -p ~/.ssh/cm && chmod 700 ~/.ssh/cm`.
- Tell them to type, **in their own terminal**: `ssh -fN lanta` (password, then the 6-digit code). It opens one
  background login that later commands reuse for `ControlPersist` (4 h), with no new Authenticator code.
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

**9. Their local log**: create `lanta-log.md` in their project folder with the header of the log table in SKILL.md "Working with a researcher who is not a Linux user" ("Keep a log for them").

**10. Tell them what is ready**, in their language: how to start a session (the one sentence they type to you), that
the Authenticator code is the only thing they type each session, and what costs SHr.
