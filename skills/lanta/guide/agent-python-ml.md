# Python and machine learning (SKILL.md section 6d)

> ไฟล์นี้ย้ายมาจาก [`../SKILL.md`](../SKILL.md) ทั้งหัวข้อโดยไม่แก้เนื้อหา เพื่อให้ SKILL.md สั้นลง เขียนเป็นภาษาอังกฤษสำหรับ agent
> ป้าย (read), (guide ...), (ours), (Slurm), (unknown) มีความหมายตาม SKILL.md หัวข้อ "About this skill"; "section N" หมายถึงหัวข้อ N ของ SKILL.md (ตารางเส้นทางใน SKILL.md บอกว่าแต่ละหัวข้ออยู่ไฟล์ไหน) กฎใน SKILL.md ชนะเสมอ
> Moved verbatim from SKILL.md. Tags as defined in SKILL.md "About this skill"; "section N" = SKILL.md section N (its routing table maps each one to its file).

## 6d. Python and machine learning

Choose **one** way per application and do not mix them ("library conflicts may occur", guide §2.2). In order of least work:

1. the shared LLM folder `/project/common/LLM` (models already downloaded, one ready env) — below;
2. a shared conda env of the `Miniforge3/25.3.0-3` module: `pytorch-2.8.0`, `tensorflow-2.20.0`, `lightning-2.5.3`
   (read; the older `Mamba/23.11.0-0` has `pytorch-2.2.2`, `tensorflow-2.12.1`) — `conda env list` after `module load`;
3. their own conda env under the project dir;
4. an Apptainer container (guide §3);
5. a `cray-python` venv (`module load cray-python/3.12.12; python -m venv <path>`, guide §2.3) or `uv` (user-installed,
   no module, guide §2.5).

Nothing in this list runs Python on a login node except installing packages, and downloading on the transfer node (usage
rule 9): imports, tests and smoke runs go in a job.

**Large environments: which route, in order** (the nodes have no internet, so a job cannot install anything):
1. **Use what is there first** (read): the shared envs above and `/project/common/LLM` (models and `env/hf_trl_cu130`). No
   install, no quota, no transfer.
2. **A small install on the frontend**: a few packages, downloads well under 5 minutes (guide §1.5, §0), e.g.
   `R 'module load Miniforge3/25.3.0-3; conda create -y -p <F>/envs/<name> -c conda-forge python=3.12' 300` (always
   `-y`, always `--no-input` for pip: "Before every command", item 4).
3. **ThaiSC's documented route for a big env or big downloads: the transfer node** (guide §0, §2.4, p.744423439: it loads
   Mamba, creates the env, `pip install`s, and downloads Hugging Face models there). Untried by this skill: the first time,
   the researcher logs in there in their own terminal (section 1, "The transfer node", `hostname` first), and runs the
   commands you write for them (as plain lines; no `-i`, no pager). Use the module versions of section 5, not the page's
   old ones (its `cu118` wheel index and "driver 12.0" are outdated: the driver is 580 / CUDA 13.0; use `cu126`-`cu130`).
4. (ours, untried) **Wheels from the researcher's computer**: below, "Where to build it".
5. **An Apptainer image** built or pulled on their computer (or on the transfer node), sent as one `.sif` (below).

**Adding packages to a shared env:** you cannot; shared envs are read-only for users (read: `/project/common/LLM`). Two
ways, both (ours, untried on LANTA): a venv on top of the shared env's Python that sees its packages,
`python -m venv --system-site-packages <F>/envs/<name>` run after activating the shared env (then `pip install
--no-input <extra>` into it; activate both in the job, the shared env first); or a full copy with
`conda create -y -p <F>/envs/<name> --clone <shared-env-path>` (unknown whether it works offline from a read-only
source, and it can be large: check `myquota` first).

**Datasets for a job** (the nodes have no internet). Some guide pages download data by running Python on the frontend
(`datasets.MNIST(..., download=True)`, guide §5.2; `apptainer exec ... python Setup.py`, guide §3.5), but Python is not on
the frontend's permitted list (guide §1.5), and the policy wins (precedence level 1). So: (ours) download the data on the
researcher's computer (the same script, or `hf download <dataset> --repo-type dataset --local-dir <dir>`), send it by scp to
the transfer node (the tested route), or download it on the transfer node itself (ThaiSC's route, below), and in the job
point the code at the local copy (`download=False`, a local path, `HF_DATASETS_OFFLINE=1`). A tiny download by Python on
the frontend only if ThaiSC says yes (usage rule 16).

**Hugging Face models: ThaiSC's route** (guide p.744423439, Mar 2025, condensed; untried by this skill):
1. First check `/project/common/LLM` (below): the model may already be there.
2. On the **transfer node** (not the frontend), in the researcher's terminal: point every cache into the project dir, never
   home: `export HF_HOME=<F>/.cache/huggingface HF_HUB_CACHE=<F>/.cache/huggingface/hub
   HF_DATASETS_CACHE=<F>/.cache/huggingface/datasets` (the page uses `/project/<proj>/<name>/.cache/huggingface`),
   and `export HF_HUB_ENABLE_HF_TRANSFER=1` (faster, needs the `hf_transfer` package); then download (the page uses
   `snapshot_download` / the "Load model directly" snippet; `hf download <org>/<name>` does the same, ours).
3. **Gated models** (a licence to accept on the website): the researcher accepts it on huggingface.co, then logs in on the
   transfer node with `hf auth login` (generic Hugging Face CLI: it asks for the token and stores it under `$HF_HOME`),
   or sets `HF_TOKEN` in that shell only (generic). (ours) The token never goes into a file inside a repository, a job
   script, or the chat; `hf auth logout` when done (generic). The page's `huggingface_hub.login(token=...)` inside a Python file is the form to avoid.
4. **In the job**: the same `HF_HOME` / `HF_HUB_CACHE` / `HF_DATASETS_CACHE` values, plus `HF_HUB_OFFLINE=1
   HF_DATASETS_OFFLINE=1 TRANSFORMERS_OFFLINE=1` (the nodes have no internet).

**The shared LLM folder `/project/common/LLM` (read 2026-12-15; read-only for users).**
- `HF/setup.sh` sets `HF_HOME=/project/common/LLM/HF` and `HF_HUB_CACHE=/project/common/LLM/HF/model`; its README ("updated
  5th June 2026") says the models were downloaded with `hf download`, unmodified.
- Models seen in `HF/model` (HF cache layout; the listing was cut at 16 entries, so read it live:
  `ls /project/common/LLM/HF/model` and the README there: `ls /project/common/LLM /project/common/LLM/HF`): ThaiLLM-8B, ThaiLLM-30B, gemma-4-12B /
  E4B / E2B (with -it), Qwen3.5-4B, Qwen3.5-2B (with -Base), Qwen3-VL-4B/2B Instruct and Thinking, Qwen3-0.6B, Qwen3-8B,
  DeepSeek-OCR-2. **Use these before downloading a model:** no transfer, no quota.
- `env/hf_trl_cu130`: a conda env with python 3.12.13, CUDA 13.0, torch 2.13.0, transformers 5.14.1, trl 1.9.2, peft 0.20.0,
  accelerate 1.14.0, datasets 5.0.1 (read from its metadata; never run).
- `check_script/check_cuda.py` and `check_script/smoke_test.py` (prints torch / CUDA / GPU, loads Qwen3-0.6B, a tiny TRL SFT
  with LoRA): a ready first GPU test. Read a script before running it (`cat`), and check where it writes.
- Offline: the nodes have no internet, so a job sets `HF_HUB_OFFLINE=1`, `HF_DATASETS_OFFLINE=1` and `TRANSFORMERS_OFFLINE=1`, and points what must
  be writable away from the read-only folder: `HF_DATASETS_CACHE=<F>/hf-datasets`.
- **Read live 2026-12-15, job 6809226** (`gpu-limited`, `--gpus=1 -c 16 -t 20:00`, through the guard; COMPLETED in 5 min 09 s,
  exit 0:0, no billing term in `AllocTRES`, `sbalance` unchanged): every line of the smoke job below returned 0. `conda activate
  /project/common/LLM/env/hf_trl_cu130` after `module load Miniforge3/25.3.0-3` **works** (`CONDA_PREFIX` is that path);
  torch `2.13.0+cu130`, CUDA 13.0; `smoke_test.py` ran a full SFT (peak 4.46 GB GPU memory, 28 s) and a LoRA run (peak 2.26 GB);
  transformers warns that `torch_dtype` is deprecated for `dtype`; `WANDB_MODE=offline` was enough **(read)**.
- `/project/common/LLM/HF` is **read-only** for users (`touch` → Permission denied) **(read)**: read the shared models offline
  (`HF_HUB_OFFLINE=1 TRANSFORMERS_OFFLINE=1 HF_DATASETS_OFFLINE=1`); everything that writes (the datasets cache, your own
  downloads) points to your own folder (`HF_DATASETS_CACHE=<F>/...`, or your own `HF_HOME` for your own models). If a load
  still tries to write, give `from_pretrained` the snapshot folder itself
  (`/project/common/LLM/HF/model/models--<org>--<name>/snapshots/<hash>`) (ours).

The first LLM job (free, ~20 min; submit through the guard like any free job, section 6c). It tests the environment
(GPU, CUDA, the shared env, offline loading of a small model), **not the researcher's own model or code**: their first own
job comes after, also short.
```
#!/bin/bash
#SBATCH -A <project>
#SBATCH -p gpu-limited
#SBATCH -N 1
#SBATCH --gpus=1
#SBATCH -c 16
#SBATCH -t 00:20:00
#SBATCH -J llm-smoke
#SBATCH -o <F>/runs/%x-%j.out
module purge
module load Miniforge3/25.3.0-3
conda activate /project/common/LLM/env/hf_trl_cu130      # works (read, job 6809226)
source /project/common/LLM/HF/setup.sh
export HF_HUB_OFFLINE=1 HF_DATASETS_OFFLINE=1 TRANSFORMERS_OFFLINE=1 WANDB_MODE=offline
export HF_DATASETS_CACHE=<F>/hf-datasets
mkdir -p "$HF_DATASETS_CACHE" <F>/runs/llm-smoke && cd <F>/runs/llm-smoke
python -c "import torch; print(torch.__version__, torch.version.cuda, torch.cuda.is_available())"
python /project/common/LLM/check_script/check_cuda.py
python /project/common/LLM/check_script/smoke_test.py
```

**Their own conda env.**
```
module load Miniforge3/25.3.0-3
export CONDA_PKGS_DIRS=/project/<project-dir>/<my-folder>/conda-pkgs    # (ours) keep the package cache out of $HOME
conda create -y -p /project/<project-dir>/<my-folder>/envs/<name> -c conda-forge python=3.12
conda activate /project/<project-dir>/<my-folder>/envs/<name>
```
- Where: under the project dir with `-p` / `--prefix` (guide §2.4), never the default `~/.conda/envs`: `$HOME` has 100 GB
  and 600,000 inodes (read), and an env holds tens of thousands of files. Check `~/.condarc` first: channels `conda-forge`,
  `bioconda` only (usage rule 14).
- Where to build it: package installs on the frontend are permitted (guide §1.5) while the downloads stay under 5 minutes
  (guide §0). For a large env ThaiSC recommends the transfer node (guide §0, §2.4, p.744423439): untried by this skill
  ("Large environments", above). A job cannot build it: the nodes have no internet. Other ways:
  - (ours, untried on LANTA) download the wheels on the researcher's computer for LANTA's platform
    (`pip download <pkgs> --platform manylinux2014_x86_64 --python-version 3.12 --only-binary=:all: -d wheels/`), send
    `wheels/` by scp (tested route), then install with no network: `pip install --no-input --no-index --find-links <path>/wheels <pkgs>`;
  - or build an Apptainer image on their own computer (guide §3.3; on Windows inside WSL2, guide §3.6) and send the `.sif`;
  - or ask ThaiSC support.
- **PyTorch and CUDA.** The GPU nodes run driver 580.65.06 = CUDA 13.0 (read). (ours, from the driver) wheels built for CUDA
  13.0 or older (`cu126`, `cu128`, `cu130`) run as they are; a wheel for CUDA newer than 13.0 needs `module load
  cuda-compat/13.3` in the job (read: it carries libcuda 610.43.02). The guide installs with
  `pip install torch torchvision --index-url https://download.pytorch.org/whl/cu126` (guide §2.3, §2.5); its cuda-compat page
  (guide §2.6) dates from the older 565 driver. Check in a job:
  `python -c "import torch; print(torch.__version__, torch.version.cuda, torch.cuda.is_available())"`.
- **Activation inside an sbatch script** (non-interactive). The guide's form, used in ThaiSC's own batch examples (guide §2.4;
  read in `/project/common/Miniforge3/DDP_1N`): `module load Miniforge3/25.3.0-3` on its own line, then
  `conda activate <env-name-or-path>`. If the job log says conda must be initialised (`CondaError: Run 'conda init' before
  'conda activate'`), add between the two lines (generic conda, not tried on LANTA): `eval "$(conda shell.bash hook)"` (or
  `source "$(conda info --base)/etc/profile.d/conda.sh"`). Never run `conda init` (it edits `~/.bashrc`; the guide warns
  against search paths there, guide §2.1).
- `conda deactivate` before `module unload` / `module purge` (guide §2.3, §2.4), and submit from a shell with no env active
  ("ensure that your environment is disabled", guide §2.4): (Slurm) `sbatch` copies the submitting shell's environment into
  the job by default.

**Weights & Biases and other online loggers.** No internet on the nodes: `export WANDB_MODE=offline` in the job; runs are
saved under `wandb/offline-run-*`. (ours) To upload them, copy that folder to the researcher's computer and run
`wandb sync <folder>` there. `wandb` is not on the frontend's permitted list (guide §1.5), so not there unless ThaiSC says
yes (usage rule 16).

**Apptainer** (guide §3). `module load Apptainer/1.1.6` (read: the only version). Before a pull, keep the cache out of
`$HOME` (guide §3.2):
```
export APPTAINER_CACHEDIR=/scratch/<project-dir>/<my-folder>/.apptainer
export APPTAINER_TMPDIR=/scratch/<project-dir>/<my-folder>/.apptainer
mkdir -p /scratch/<project-dir>/<my-folder>/.apptainer
```
Pulling on the frontend is permitted (guide §1.5) within 5 minutes; a big image: the transfer node (guide §0, untried by
this skill) or pull/build it on their own computer and scp the `.sif` (tested route). In the job:
`apptainer exec --nv -B $PWD:$PWD <image>.sif python3 <file>.py` (`--nv` gives the container the GPU; `-B` binds a folder,
guide §3.4). The guide's examples use `-p gpu` (paid): write `-p gpu-limited` for the free partition.
Where the `.sif` goes, and Docker Hub (ours; details in [`guide/containers.md`](containers.md), "ภาพจาก Docker Hub"):
- save images under the project, `/project/<project-dir>/<F>/containers/<name>.sif` (not home: 100 GB; not `/scratch`:
  purged after 30 days); pin a tag, never `latest`;
- without WSL2 or admin rights on their computer: pull on the frontend if the download ends within 5 minutes
  (`timeout 280 apptainer pull ...` through `run ... 300`), else on the transfer node in the researcher's own terminal
  (ThaiSC's route, untried). **A `compute-limited` job cannot pull**: the nodes have no internet; a job can only build
  from files already on LANTA (a local `.sif` or sandbox);
- private images: the researcher sets `APPTAINER_DOCKER_USERNAME` and `APPTAINER_DOCKER_PASSWORD` (a read-only Docker
  Hub access token, not the account password) in their own terminal for that one pull, then `unset`s them; never in a
  file the agent reads, a job script, `LOCAL.md`, the repository or the chat;
- Docker Hub limits pulls per time window (anonymous pulls counted per IP address, which LANTA's users probably share);
  on `toomanyrequests` / HTTP 429: pull with the token, use another registry (`nvcr.io`, `ghcr.io`, `quay.io`), or retry
  once later, never in a loop. Current numbers: https://docs.docker.com/docker-hub/usage/.

**Jupyter** (read: the official example `/project/common/Miniforge3/Jupyter_GPU/Jupyter_Script.sh`; not run with this skill).
A notebook never runs on a login node; it runs as a batch job, reached through an ssh tunnel:
1. Copy the example into `<F>`, read it, and **change `#SBATCH -p gpu` (paid) to `-p gpu-limited`** and its `-A zz991xxx` to
   `-A <project>` (the official examples are written for the paid partition); set a short `-t` (a notebook holds its GPU
   until `-t` or `scancel`). Submit through the guard.
2. When it runs (`squeue -j <id>`: `R`), read its output file: it prints an `ssh -L <port>:<node>:<port> <user>@lanta.nstda.or.th`
   line and a `http://localhost:<port>/?token=...` address.
3. The researcher types that `ssh -L` line **in their own terminal** (a new login: password and a new Authenticator code; leave out any
   `-i id_rsa`, which the guide says is only for those who have a key, guide §1.3) and leaves it open, then opens the address
   in their browser.
4. When done: close the browser tab, close the tunnel, `scancel <id>` (guide §4.3: otherwise the job keeps running; on a paid
   partition it keeps billing).

**Several GPUs** (guide §5; read: `/project/common/Miniforge3/DDP_1N`, `DDP_2N`). One task per GPU: `--gpus-per-node=4
--ntasks-per-node=4 -c 16`; `MASTER_ADDR` = the first host of `scontrol show hostnames "$SLURM_JOB_NODELIST"`, `MASTER_PORT`
from the job id, `export NCCL_SOCKET_IFNAME=hsn`, then `srun python <script>.py` (the guide uses `srun`; `torchrun` is not in
the guide). Copy the example, change `-p gpu` to `-p gpu-limited` (at most 4 nodes per job there, read). A100s here have
40 GB each (read).
