# Common tasks, command by command (SKILL.md section 6c)

> ไฟล์นี้ย้ายมาจาก [`../SKILL.md`](../SKILL.md) ทั้งหัวข้อโดยไม่แก้เนื้อหา เพื่อให้ SKILL.md สั้นลง เขียนเป็นภาษาอังกฤษสำหรับ agent
> ป้าย (read), (guide ...), (ours), (Slurm), (unknown) มีความหมายตาม SKILL.md หัวข้อ "About this skill"; "section N" หมายถึงหัวข้อ N ของ SKILL.md (ตารางเส้นทางใน SKILL.md บอกว่าแต่ละหัวข้ออยู่ไฟล์ไหน) กฎใน SKILL.md ชนะเสมอ
> Moved verbatim from SKILL.md. Tags as defined in SKILL.md "About this skill"; "section N" = SKILL.md section N (its routing table maps each one to its file).

## 6c. Common tasks

`R '<commands>'` below means "run on LANTA" with the method set up in First-time setup: Windows
`~/.lanta/lanta.sh run '<commands>' [timeout]`; macOS / Linux with ControlMaster `ssh lanta '<commands>'`. Start every
`R` that needs them with its own `cd` and `module load` lines. `<P>` = `/project/<project-dir>`, `<F>` = the researcher's
sub-folder in it. Read-only tasks need no OK; the others follow "Working with a researcher who is not a Linux user".

**Check the balance** (read-only). `R 'sbalance; sbalance -g'`. What `sbalance` prints (read 2026-12-15, placeholders):
```
Account    Descr   Remaining(%)  Allocation(SHr)        Used(SHr)   Remaining(SHr)
----------------------------------------------------------------------------------
<project>  <descr>      100.00%           108.00             0.00           108.00
```
The first column is the account for `-A`; the last is what is left. (`sbalance -d`, per-member use, is in the guide, §4.9,
but untried here: (unknown).) Say: "The project has <Remaining> SHr left of <Allocation> (≈ <Remaining / 0.75>
A100-hours on the paid `gpu` partition). Free partitions do not use it." Baht only as "≈ <x 15> THB at the academic rate
of 15 THB/SHr, as of 2026-12-15 (ThaiSC's pricing page)", after asking which rate applies to them (section 3, "Price").
Add what the ledger shows each member used, if it is shared. Use per job: `sbill` (frontend only, not the transfer
node; `sbill -j <id>[,<id>]`, `sbill -S MM/DD/YY -E MM/DD/YY`, `sbill -A <project>`, `sbill -o default,SHrPerHour -j <id>`,
`--trim` for week or month totals; guide p.557776898, whose example has an `SHr` column; rule 3 notes what a live `sbill -j`
showed, so the change in `sbalance` stays the check of what was really spent).

**Check the queue and past jobs** (read-only; real numbers only, never an estimate from memory).
- Their jobs now: `R 'squeue -u $USER -o "%.10i %.14P %.24j %.2t %.10M %.10l %R"'` (`ST`: `R` running, `PD` waiting;
  the last column is why it waits, section 6e).
- Their jobs of the last days: `R 'sacct -u $USER -S now-3days -X -o JobID,JobName%24,Partition,State,Elapsed,AllocTRES%50'`.
- How busy a partition is: `R 'squeue -p gpu-limited -h -t PD | wc -l; squeue -p gpu-limited -h -t R | wc -l'`;
  a start estimate without submitting: `R 'sbatch --test-only -A <project> -p gpu-limited --gpus=1 -c 16 -t 10 --wrap=true'`
  (section 3, "Queue waits": the estimate can be far off; say so).

**Upload data or a model.**
- Small (well under 5 minutes, a few MB): through the open session as base64 (no new Authenticator code): locally
  `base64 -w0 <file>; echo`, then `R 'echo <base64> | base64 -d > <F>/<file>'`; or, for code, `R 'cd <F> && git clone <url>'`.
- Large (a model, a dataset, anything over 5 minutes): **from their computer by `scp` to the transfer node** (section 1,
  "The transfer node"; the tested route). It is a new login with its own Authenticator code. Tell the researcher it will
  ask for one, then, in the background on their computer:
  Windows: `SSH_ASKPASS=~/.lanta/askpass.sh SSH_ASKPASS_REQUIRE=force scp -o BatchMode=no -o PreferredAuthentications=keyboard-interactive,password -r <local> lanta-transfer:<P>/<dest>`
  and ask them to write the current code into `~/.lanta/otp`; macOS / Linux: `scp -r <local> lanta-transfer:<P>/<dest>`,
  which they may need to run in their own terminal to type the password and code. Without a terminal habit (Windows): the
  guide's alternative is MobaXterm's SFTP session to `transfer.lanta.nstda.or.th`, drag and drop, with the password and the
  6-digit code (guide §7); untried with this skill.
  Check the quota first (`R 'myquota'`). Afterwards `R 'ls -l <P>/<dest>'`: the group must be the project id
  (otherwise `chgrp -R <project> <dest>`, section 4). Weights shared by the project go under `<P>/models/`.
- **Making a large upload safe** (ours; the commands are standard and present in Git Bash, read):
  - **Many small files** (a dataset folder, an env): pack them first, `tar czf data.tar.gz <folder>` (or `tar cf` for
    data that is already compressed); one file goes much faster than thousands, and costs one inode. Unpack on LANTA:
    small ones on the frontend (`tar xzf`); a big archive as a `compute-limited` job (unpacking is heavy I/O).
  - **Very big files** (many GB): `scp` cannot resume a broken transfer, so split first, straight from `tar` so no
    full-size archive sits on their disk: `tar czf - <folder> | split -b 2G -d -a 3 - data.tar.gz.part-`, then
    `ls -l data.tar.gz.part-* > parts.list` and `sha256sum data.tar.gz.part-* > parts.sha256`. **Their computer needs free
    disk equal to the archive's size** (the parts wait there until sent); check `df -h .` first.
  - **Send all the parts in ONE scp**: `scp data.tar.gz.part-* parts.sha256 lanta-transfer:<dir>/`. Every `scp` is a new
    login and needs a new Authenticator code, and how many failed logins lock the account is unknown (section 9): **never
    loop `scp` once per part.** If the connection drops, compare the parts on LANTA with `R 'ls -l <dir>'` against
    `parts.list` (names **and** sizes: a part cut off mid-transfer exists but is short), then resend only the missing or
    short parts, again in one `scp` (`scp data.tar.gz.part-017 data.tar.gz.part-042 lanta-transfer:<dir>/`).
  - **Verify and unpack as a job**: `sha256sum -c parts.sha256` then `cat data.tar.gz.part-* | tar xzf - -C <dest>`
    (no joined copy, so no double space), in a free `compute-limited` job:
    [`templates/job-unpack.sbatch`](../templates/job-unpack.sbatch). A few GB may be checked on the frontend. Delete the
    parts afterwards only with the researcher's yes. Full recipe, resume steps and the 300 GB case (about 6-7 hours at the
    ~13 MB/s measured once): [`guide/storage-transfer.md`](storage-transfer.md), "ส่งไฟล์ใหญ่".
  - **Training on millions of small files**: keep them packed (WebDataset tar shards, HDF5, Arrow/Parquet, LMDB) and
    read the packs directly; if the code needs loose files, unpack inside the job to `$TMPDIR` after
    `module load use-local-tmp/1.0` (node-local NVMe, deleted at job end) or to `/scratch` (purged after 30 days), never
    loose in `/project` (Lustre is slow on many small files, and each one costs an inode) (ours; same guide section).
  - **rsync**: not in Git Bash by default. Alternatives on Windows: MobaXterm's SFTP (above), or `rsync -rvz` inside WSL
    (untried). On macOS / Linux `rsync -rvz --partial` resumes (generic). Always `-rvz`, **never `-a`** (guide p.259883051:
    `-a` gives "permission denied" / "disk quota exceeded" because of the project dirs' setgid group).
- From the internet: the nodes have none (section 5). Small downloads on the frontend (under 5 minutes); large ones on the
  researcher's computer, then `scp` to the transfer node (tested), or on the transfer node itself (ThaiSC's documented route,
  untried by this skill: section 1, "The transfer node", says how to make the first login there safely).

**Build code.** Short and light (`-j8` at most) on the login node; anything bigger as a CPU job on the free `compute-limited`
partition through the guard. Write a job script with `#SBATCH -p compute-limited`, `-N 1`, `-c 64`, `-t 00:30:00`, the module
lines of section 6 (each on its own line) and the build commands, then submit it as below. Tell the researcher it costs 0 SHr.

**Submit a job on a free partition.** Start from [`templates/job-gpu-limited.sbatch`](../templates/job-gpu-limited.sbatch); fill in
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
- Large: `scp -r lanta-transfer:<P>/<path> <local>` (Windows with the askpass variables, as for upload; a new Authenticator code). The
  reverse direction of the tested upload; not yet tried (unknown): try it first on one small file. If it fails, pack the
  results into fewer files (`tar czf`, as a job if large) and try again; ask ThaiSC support if the transfer node refuses.
- Then fill the ledger line (`sacct -j <id> -X -o JobID,Elapsed,AllocTRES%60,State`, `sbalance`) and their
  `lanta-log.md`, and give the plain-words report.

**Cancel a job.** `R 'scancel <id>'`. Ask first (it throws away the work so far), unless the free-job billing check failed.

**Clean up.** List first: `R 'du -sh <F>/.[!.]* <F>/* 2>/dev/null | sort -h | tail'`, `R 'myquota'`. Delete only with the researcher's yes, and only
under their own sub-folder (never another member's files, never shared `models/` without the owner); the deletion rules of
section 6g hold (no undelete). `/scratch` is purged after 30 days without access anyway (section 4). At the end of a
session: the checklist of section 6g, "Sessions".
