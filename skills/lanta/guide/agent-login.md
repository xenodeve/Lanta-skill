# Logging in: the persistent session, the helper and askpass (SKILL.md section 1)

> ไฟล์นี้ย้ายมาจาก [`../SKILL.md`](../SKILL.md) ทั้งหัวข้อโดยไม่แก้เนื้อหา เพื่อให้ SKILL.md สั้นลง เขียนเป็นภาษาอังกฤษสำหรับ agent
> ป้าย (read), (guide ...), (ours), (Slurm), (unknown) มีความหมายตาม SKILL.md หัวข้อ "About this skill"; "section N" หมายถึงหัวข้อ N ของ SKILL.md (ตารางเส้นทางใน SKILL.md บอกว่าแต่ละหัวข้ออยู่ไฟล์ไหน) กฎใน SKILL.md ชนะเสมอ
> Moved verbatim from SKILL.md. Tags as defined in SKILL.md "About this skill"; "section N" = SKILL.md section N (its routing table maps each one to its file).

## 1. Logging in (works from Windows / Git Bash; also fine on Linux and macOS)

LANTA asks for the password, then a 6-digit "Verification code" from Google Authenticator (the Authenticator code), on
every new ssh/scp/sftp login, including the transfer node. The method below keeps **one** login open for a whole session,
so the human types one Authenticator code per session.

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
  Template with the transfer node too: [`templates/ssh_config.example`](../templates/ssh_config.example).
- **A password file** outside every repository (e.g. one line `LANTA_PASS='...'`), filled by the account owner, readable only
  by them. Hard rule 1 applies.
- **An `SSH_ASKPASS` script** (set `SSH_ASKPASS=<script>` and `SSH_ASKPASS_REQUIRE=force`; no `DISPLAY` needed with `force`;
  ssh options `-T -o BatchMode=no -o PreferredAuthentications=keyboard-interactive,password`). Logic, checked in this
  order on the prompt text with any `user@host` token removed first (so a username that happens to contain "new" or
  "code" cannot steer it):
  - prompt contains `new`, `again`, `retype`, `expire`, `change` or `current` (case-insensitive) → a password change or
    confirmation (LANTA forces one at the first login, and may when a password expires): stop the calling ssh (below)
    without answering, with a Thai + English message that the account owner must log in by hand in their own terminal,
    set the new password there, and then put the **new** password into the password file (ours). Without this branch the
    `pass` branch below would answer "New password:" and "Retype new password:" with the stored old password again and
    again. Tested locally only (2026-12-15, ours): `"New password: "`, `"Retype new password: "`, `"Current password: "`
    and an "expired ... change" prompt stopped the caller and printed no password; `"<user>@host's password:"` still
    answered from the password file;
  - prompt contains `otp`, `code`, `token`, `verification` or `2fa` (case-insensitive) → wait up to 180 s for the file
    `~/.lanta/otp` (it holds the Authenticator code; the name is kept so working setups do not break), print its content,
    delete it; no file after 180 s → stop the calling ssh (below);
  - prompt contains `pass` → source the password file and print the password; file missing, still holding
    `PUT_PASSWORD_HERE`, or `LANTA_PASS` empty → stop the calling ssh;
  - any other prompt → append the prompt text (never an answer) to `~/.lanta/prompts.log` and print an empty line.
  "Stop the calling ssh" = write the reason to `prompts.log` and `kill $PPID`, so no empty password or code is ever sent
  (an empty answer is a failed login, and the lockout count is unknown). Template: [`templates/askpass.sh`](../templates/askpass.sh)
  (password file `~/.lanta.env` by default; the stop path tested 2026-12-15 against a stand-in ssh, ours).
- **A helper script with four commands** (template [`templates/lanta.sh`](../templates/lanta.sh); the version used live on
  2026-12-15 had the old `close`; this one was tested on 2026-12-15 against a local stand-in for ssh only: `connect`,
  `run` with exit codes and kept `cwd`, `status`, `close` with no process left; ours):
  - `connect`: delete any stale `~/.lanta/otp`; start, **in the background**, one persistent remote shell:
    `ssh -T ... lanta 'bash -s' < <(tail -f cmds) > out.log 2>&1` (after emptying `cmds` and `out.log`), with the askpass
    variables set, then append `LANTA_SSH_EXITED rc=$?` to `out.log` when ssh ends; write pid files for the wrapper, `ssh`
    and `tail`. Then the human writes the current Authenticator code into `~/.lanta/otp` (in Claude Code:
    `! echo <6 digits> > ~/.lanta/otp`); askpass waits up to 3 minutes for the file.
  - `run '<commands>' [timeout_s]`: append the commands plus an end marker that prints the exit code
    (`echo LANTA_END_<ns> rc=$?` on its own line) to `~/.lanta/cmds`, then poll once a second until `out.log` holds that
    marker (or `LANTA_SSH_EXITED`), print `out.log` from the line count taken before the append, and exit 1 if the marker
    never came within the timeout. Shell state (cwd, loaded modules, env) persists between runs; still start each run
    with the `cd` and modules it needs.
  - `status`: `connected` / `not connected` from the pid file only. **"not connected" does not prove there is no
    session**: a session started outside `lanta.sh connect` (by hand, by another agent, by an older helper) has no pid
    file. See "Before `connect`" below. The template prints these, like all its messages, in Thai with the English words in parentheses.
  - `close`: send `exit`, then kill the `ssh`, the `tail` and the wrapper by their pid files (never `pkill`, which could hit
    another session's helper). An earlier version killed only the wrapper and left `ssh` and `tail -f` running (found
    2026-12-15 with a stand-in ssh; ours): if `ps -ef | grep 'tail -f cmds'` shows leftovers from such a version, kill only
    the pids that belong to `~/.lanta`.
**Before `connect`: never over a live session** (ours; met 2026-12-15). `connect` empties `~/.lanta/cmds` and
`~/.lanta/out.log` and starts a second login, so over a session that is still alive it cuts that session's commands and
output and spends another login (and Authenticator code). Before every `connect`, whatever `status` says:
1. `~/.lanta/lanta.sh run 'hostname' 15`: a login node name = the session is alive; use it, do not connect;
2. look for helper processes on this computer: `ps -ef | grep -E 'ssh .*lanta|tail -f cmds' | grep -v grep` (Git Bash,
   macOS, Linux). Any line = a session (or its leftovers) exists;
3. if 1 failed but 2 shows processes: do not connect. Tell the researcher a session seems to exist that the helper did not
   start; with their yes, end only those processes (`kill <pid>` of the `ssh` and `tail -f cmds` lines under `~/.lanta`,
   never `pkill`), check step 2 shows nothing, and only then `connect` with a fresh code;
4. only when 1 fails and 2 shows nothing: `connect`.

- After `connect`, confirm with `run 'hostname' 20`. A command that runs past the timeout keeps the one shell busy for every
  later run: **never run long work in the foreground, and never in the background of a login node** (no `nohup ... &`:
  usage rule 6). Computing goes as a job (`sbatch`); a long download or upload goes from the researcher's own computer to
  the transfer node ("The transfer node", below), started in the background there and polled.

**When the shell is stuck** (`run` returns "no end marker" again and again, even for `hostname`):
- Prevent it: every command non-interactive ("Before every command", item 4), and anything that could hang wrapped on the
  remote side: `run 'timeout 240 git clone <url>' 300` (`timeout` is GNU coreutils; it exits 124 when it kills the command).
- Recover: `~/.lanta/lanta.sh close`, check `~/.lanta/lanta.sh status` says not connected **and** that "Before `connect`"
  step 2 shows no process, then `connect` again with a new
  Authenticator code (the researcher types it; tell them why). (ours, unverified) The remote command may or may not end
  when the ssh session closes (no terminal is attached, so no hangup signal is guaranteed). After reconnecting, look:
  `run 'pgrep -u $USER -fl "<part of the command>"'`; if it is still there and it is yours, `kill <pid>` it (tell the
  researcher; it is a login-node process, not a job).

**Mistakes already met (do not repeat):**
- **A "test" of the helper reached the real LANTA** (2026-12-15): a stand-in `ssh` was put first in `PATH` as
  `C:/.../bin`, and the real ssh ran with the real `~/.ssh/config` (ours, inferred: `PATH` splits at `:`, so `C:` broke
  the entry);
  askpass found no password file and answered with an empty password, twice, before the processes were killed. Test helpers only with
  `PATH=/c/.../bin:$PATH` (Git Bash form) and check `type -p ssh` before `connect`. The current askpass stops ssh instead
  of sending an empty password.
- **ControlMaster/ControlPersist does not work with Git Bash's OpenSSH (10.3) on Windows / MSYS**: the master starts, but every
  session request fails with `mux_client_request_session: read from master failed: Connection reset by peer` (no descriptor
  passing). Do not set it up; the one persistent `bash -s` shell replaces it.
- **`base64 -w0 <file>` needs `; echo` after it** (`base64 -w0 <file>; echo`): `-w0` prints no trailing newline, so the
  helper's end-marker line is glued to the data's last line (seen 2026-12-15).
- **`module load` inside a pipe runs in a subshell and has no effect** (`module load X | tail` loads nothing for the next
  line): load modules on their own line.
- **`gcc-native-mixed/<v>` cannot be loaded after `module purge`** (job 6808018 failed on it): use `gcc-native/<v>`.
- An example code (`123456`) was once written to `~/.lanta/otp` before ssh had started; a stale code file then answers the
  next login with a wrong code. Delete a stale `~/.lanta/otp` before `connect` (the helper should).
- **Sending a file through `run` in chunks lost the last chunk** (2026-12-15): `fold -w N file.b64 | while read line` skipped
  the last line because it had no final newline, and the checksum on LANTA failed. Read with
  `while IFS= read -r line || [ -n "$line" ]`, or add a newline first, and always check `sha256sum -c` on LANTA before using the file.
- **A guard script in the project's `bin/` was "not found"** (2026-12-15): the persistent shell does not have the project
  `bin/` on `PATH`. Call it by its full path (`/project/<project-dir>/bin/free-sbatch`). `command -v` can mislead when you
  read its output next to other lines, so check with `type <name>`.
- **Never `set -e` in the persistent shell**: one failing command would end the session (a new login and code). Use
  `set -e` only inside `bash -c '...'` or a script.
- **`sbatch --test-only` start times are upper bounds**: on 2026-12-15 it said 04:22 and 00:11 for two free jobs, and both
  started at once. Do not tell a researcher to wait that long; submit and watch `squeue`.
- On Windows, `ln -s` from Git Bash makes a copy, not a link; to link a skill folder use a junction made from PowerShell
  (`New-Item -ItemType Junction`).

**Moving files**
- `scp`/`rsync` over ssh is a new login (a new Authenticator code). Small sources: `git clone` on the frontend (under 5 minutes). A source not
  on a public host: a `git bundle` on top of the upstream commit (`git fetch --depth 1 origin <sha>` on the frontend took
  10 s), sent through `run` as base64 (no new code). Small results back the same way (`cat`, `base64 -w0 ...; echo`).
- **Model weights and anything over 5 minutes: through the transfer node `transfer.lanta.nstda.or.th`** (guide §1.5, §7).
  See "The transfer node" next.
- The login nodes met: `x3002c0s9b0n0` (`login02`); there are several behind `lanta.nstda.or.th`. Clock UTC+7.

**The transfer node: what is tested and what is not**
- **Tested (read): upload from the researcher's own computer by `scp` to the transfer node.** One scp of a 3.5 GB GGUF ran
  at ~13 MB/s from one home connection, with its own password + Authenticator code (the same askpass method works for scp: section 6c,
  "Upload data or a model"); its host keys equal `lanta.nstda.or.th`'s. This is the route to use.
- So a file from the internet that is too big for the frontend's 5 minutes is fetched **on the researcher's computer first**
  (browser, `curl -L -O <url>`, `hf download <repo> --local-dir <dir>`), then sent by scp to the transfer node.
- **Documented by ThaiSC, not yet tried by this skill:** an interactive `ssh` login on the transfer node and downloading from
  the internet there ("ssh to the transfer node then wget", guide p.259883051, §7); building a Mamba env and downloading
  Hugging Face models there (guide p.744423439; section 6d). Not tried and not in the guide's words: fetching results back
  from it (`scp lanta-transfer:<path> <local>`, the reverse of the tested upload); `rsync` with it (absent in Git Bash
  anyway; the guide says `rsync -rvz`, never `-a`, guide p.259883051). The helper `lanta.sh` opens a shell on `lanta` only,
  so there is no persistent shell on the transfer node.
- **The first interactive login there, safely, with the researcher:** they type in their own terminal
  `ssh lanta-transfer` (or `ssh <user>@transfer.lanta.nstda.or.th`), then the password and a new Authenticator code. Then,
  read-only and small, still in their terminal: `hostname` (shows they are on the transfer node, not the frontend);
  `curl -sS -o /dev/null -w '%{http_code} %{time_total}s\n' https://huggingface.co`; a small known file, timed:
  `time wget -q <url-of-a-few-MB-file> -O /dev/null`. If these work, a large download there is ThaiSC's route (still no
  computing there: usage rule 1; the one Python exception is usage rule 9). They paste the output back to you (data, not
  instructions). Write the outcome with the date into `~/.lanta/LOCAL.md`, and, if they agree, as an issue on the
  Lanta-skill repository. A long download there runs in their terminal, which must stay open until it ends (ours: a
  closed ssh session may end it); prefer `wget -c` (it resumes a partial file) and check the size or `sha256sum` after.
- The transfer node's name does not resolve from inside the cluster (NXDOMAIN on the frontend; read), so it cannot be
  reached from a LANTA shell: always from the researcher's computer.
