# ภาษาโปรแกรมและ Python environment: Mamba, cray-python, uv, pip/conda (Programming language: Python environments)

ไฟล์นี้ย่อหน้าคู่มือทางการของ ThaiSC (ไม่ใช่เอกสารทางการ) อ่านหน้าต้นฉบับเมื่อ 2026-12-15 ความหมายของป้าย `[...]` อยู่ใน
[`README.md`](README.md) ในโฟลเดอร์เดียวกัน

## สรุปก่อนลงมือ (ใช้กับทุกหน้าในไฟล์นี้)

- **เลือกทางเดียวต่อหนึ่งงาน** ห้ามปน conda env กับ venv/uv กับ container ในงานเดียวกัน ("library conflicts may occur")
  ลำดับที่แนะนำและ env ที่มีให้ใช้อยู่แล้ว อยู่ใน `../SKILL.md` §6d (โฟลเดอร์ `/project/common/LLM`, env กลางของ
  `Miniforge3/25.3.0-3` เช่น `pytorch-2.8.0`) ใช้ของที่มีก่อนสร้างใหม่ `[ของเรา / ours]`
- **โมดูลที่มีจริง (อ่านสด 2026-12-15):** `Miniforge3/25.3.0-3` (conda 25.3.0, mamba 2.1.1), `Mamba/23.11.0-0` (conda 23.11.0),
  `cray-python/3.9.13.1, 3.10.10, 3.11.7, 3.12.12` (default 3.12.12) ไม่มีโมดูล Miniconda แล้ว และ**ไม่มี `uv` บนระบบ**
  (ต้องติดตั้งเองในพื้นที่ของผู้ใช้) Python ของระบบคือ 3.6.15 (เก่า ห้ามใช้สร้าง env) `[อ่านสดแล้ว / read live]`
  verify: `module -t avail Miniforge3 Mamba cray-python; command -v uv || echo "no uv"`
- **ระบุเวอร์ชันโมดูลเสมอ** (`module load cray-python/3.12.12` ไม่ใช่ `module load cray-python`) เพราะ default เปลี่ยนได้หลัง
  maintenance `[ของเรา / ours]`
- **env ไว้ใน project dir ไม่ใช่ home:** `$HOME` มี 100 GB และ 600,000 inodes ส่วน `/project/<project-dir>` มี 5 TB และ
  50,000,000 inodes `[อ่านสดแล้ว / read live]` verify: `myquota` ตัวอย่างในหน้าคู่มือหลายหน้า (`conda create -n myenv`,
  `python -m venv ./myenv` ที่ `~`, `/home/username/myenv`, `uv venv` ที่ `~`) ทั้งหมดลงที่ home ให้เปลี่ยนเป็น
  `<project-dir>/<F>/envs/<name>` (ต่อไปเขียนย่อว่า `<F>/envs/<name>`) `[ของเรา / ours]`
- **channel ของ conda: `conda-forge` และ `bioconda` เท่านั้น** `defaults` / `anaconda` เสียค่าบริการและทำให้เกิด
  `[Errno 101] Network is unreachable` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` `.condarc` ของโมดูล Miniforge3 ตั้งไว้
  `conda-forge` อย่างเดียว `[อ่านสดแล้ว / read live]` verify: `module load Miniforge3/25.3.0-3; conda config --show channels; cat ~/.condarc`
- **การติดตั้งบน frontend:** สร้าง env และ `pip`/`conda install` ทำได้บน frontend ตาม Frontend Usage Policy ("building and
  downloading packages via package managers such as pip, EasyBuild, mamba") แต่**การดาวน์โหลดต้องไม่เกิน 5 นาที**
  `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` (ดู `../reference-official-guide.md` §1.5) env ใหญ่ (เช่น PyTorch หลาย GB)
  ThaiSC แนะนำให้ทำบน transfer node `transfer.lanta.nstda.or.th` (ดู `../SKILL.md` §6d "Large environments") ส่วน
  `import`, ทดสอบ, `python file.py`, `jupyter` **ไม่รันบน frontend เด็ดขาด** ต้องเป็น job เสมอ `[ของเรา / ours]`
- **คำสั่งที่ถามกลับ:** หน้าคู่มือตอบ `Proceed ([y]/n)? y` ด้วยมือ ส่วน agent ต้องส่งแบบไม่ถาม: `conda create -y`,
  `conda install -y`, `pip install --no-input` (`../SKILL.md` "Before every command" ข้อ 4) `[ของเรา / ours]`
- **partition ในตัวอย่าง:** ทุกหน้าที่มี sbatch ใช้ `-p compute` / `-p gpu` **[เสียเงิน / PAID]** และ `-A ltxxxxxx`
  ให้เปลี่ยนเป็น `-p compute-limited` / `-p gpu-limited` (ฟรี, สูงสุด 1 วัน) และ `-A <project>` แล้วส่งผ่าน guard
  `free-sbatch` ส่วน partition ที่เสียเงินใช้ได้เมื่อผู้อนุมัติตกลงเท่านั้น (SKILL.md rule 3) `[ของเรา / ours]`
  ตัวอย่างใช้ `-t 120:00:00` (5 วัน) ซึ่งเกินเพดาน 1 วันของ `-limited` ต้องลด `-t` ด้วย `[อ่านสดแล้ว / read live]`
  verify: `scontrol show partition gpu-limited -o; scontrol show partition compute-limited -o`
- **ลบ env:** `rm -rf <path>` ไม่มีกู้คืน ให้ `ls -la <path>; du -sh <path>` แสดงให้นักวิจัยดู แล้วลบหลังเขาตอบตกลงเท่านั้น
  ห้ามมีตัวแปรหรือ wildcard ใน path (`../SKILL.md` §6g) `[ของเรา / ours]`

### job script แบบฟรีที่ใช้แทนตัวอย่างของคู่มือ `[ของเรา / ours]`

GPU (1 การ์ด; A100-SXM4-40GB 40 GB ต่อการ์ด `[อ่านสดแล้ว / read live]` verify: inside a job: `nvidia-smi`):
```bash
#!/bin/bash
#SBATCH -A <project>
#SBATCH -p gpu-limited          # ฟรี; ส่งผ่าน free-sbatch
#SBATCH -N 1
#SBATCH --gpus=1                # หลายการ์ด: --gpus-per-node=N --ntasks-per-node=N (N <= 4)
#SBATCH -c 16                   # <= 16 CPU ต่อ GPU
#SBATCH -t 02:00:00             # ตั้งเสมอ; เพดาน gpu-limited 1 วัน
#SBATCH -J <name>
#SBATCH -o <F>/runs/%x-%j.out
module purge
module load Miniforge3/25.3.0-3                 # หรือ: module load cray-python/3.12.12
conda activate <F>/envs/<name>                  # หรือ: source <F>/envs/<name>/bin/activate  (venv / uv)
cd <F>
python3 file.py
```
CPU: `-p compute-limited`, ตัด `--gpus` ออก, `-c` ตามที่ต้องการ (เต็มโหนด 128, ครึ่ง 64, หนึ่งในสี่ 32 ตามคู่มือ)
`compute-limited` มี QoS `limitedqueue` รันพร้อมกันได้ 5 job ต่อ account `[อ่านสดแล้ว / read live]`
verify: `scontrol show partition compute-limited -o; sacctmgr show qos limitedqueue format=Name,MaxJobsPA`

การ activate แบบ `module load Miniforge3/25.3.0-3` แล้ว `conda activate <path>` ใน job ใช้ได้จริง (ทดสอบใน job บน
gpu-limited 2026-12-15) `[อ่านสดแล้ว / read live]` ถ้า log ขึ้น `CondaError: Run 'conda init'` ให้เติม
`eval "$(conda shell.bash hook)"` ระหว่างสองบรรทัด ห้ามรัน `conda init` (มันแก้ `~/.bashrc`) `[ของเรา / ours]`
ส่ง job จาก shell ที่ไม่มี env เปิดอยู่ (`conda deactivate` / `deactivate` ก่อน) เพราะ `sbatch` คัดลอก environment ของ
shell ที่ส่งไปใน job `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`

---

## Programming language (R, Python, Perl) (p.259817598)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259817598 · แก้ล่าสุด / modified 2026-08-31 · อ่าน / read 2026-12-15

หน้าสารบัญ มีหน้าลูก 11 หน้า: Mamba (สร้าง env, รัน script, Jupyter), cray-python (venv, script, Jupyter), uv (สร้าง venv,
script, Jupyter, uv กับ Miniforge3/cray-python) อยู่ในไฟล์นี้ทั้งหมด และ "Using cuda-compat/13.0 to run PyTorch with CUDA
13.0" ซึ่งอยู่ใน `../reference-official-guide.md` §2.6 (และ `../SKILL.md` §5 "CUDA") แม้ชื่อหน้าจะมี R และ Perl แต่ไม่มี
หน้าลูกเรื่อง R หรือ Perl เลย `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` R หาได้จาก conda-forge (`r-base`) ใน env ของ
Miniforge3 `[ของเรา / ours]` verify: `module spider R; module spider Perl`

## Creating an environment using Mamba on LANTA HPC (p.264929281)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/264929281 · แก้ล่าสุด / modified 2026-09-01 · อ่าน / read 2026-12-15

ใช้ทำอะไร: สร้าง จัดการ และลบ conda env ด้วยโมดูล Mamba

- โหลด: `ml av Mamba` แล้ว `ml Mamba/23.11.0-0` (ไม่ระบุเวอร์ชันได้ default นี้) `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
  ยังมีจริงและเป็นเวอร์ชันเดียว คู่กับ `Miniforge3/25.3.0-3` ที่ใหม่กว่า (หน้าใหม่ ๆ และ FAQ Errno 101 ใช้ Miniforge3)
  `[อ่านสดแล้ว / read live]` verify: `module -t avail Mamba Miniforge3`
- ถอด: `conda deactivate` **ก่อน** แล้วจึง `module unload Mamba` หรือ `module purge` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- env กลางที่มากับโมดูล (`conda env list`): Mamba มี `lightning-2.2.5`, `netcdf-py39`, `pytorch-2.2.2`, `tensorflow-2.12.1`
  (หน้าคู่มือแสดง 3 ตัว ไม่มี lightning) ส่วน Miniforge3 มี `lightning-2.5.3`, `netcdf-py39`, `pytorch-2.8.0`, `tensorflow-2.20.0`
  base env ของโมดูลเป็น read-only `[อ่านสดแล้ว / read live]` verify: `module load Miniforge3/25.3.0-3; conda env list`
- สร้าง env (คู่มือ): `conda create -n myenv`, `conda create -n myenv python=3.9`, `conda create -n myenv python=3.9 numpy=1.23.5`
  แบบ `-n` ลงที่ `~/.conda/envs` (home) `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- สร้างใน project dir (คู่มือเรียก "project's home"): `conda create --prefix <path> python=3.9` แล้ว `conda activate <path>`
  `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` **ใช้แบบนี้เสมอ** และย้าย package cache ออกจาก home ด้วย `[ของเรา / ours]`:
  ```bash
  module load Miniforge3/25.3.0-3
  export CONDA_PKGS_DIRS=<F>/conda-pkgs
  conda create -y -p <F>/envs/<name> -c conda-forge python=3.12 numpy
  ```
  (บน frontend ได้ ถ้าดาวน์โหลดไม่เกิน 5 นาที; env ใหญ่ไปทำบน transfer node, ดู "สรุปก่อนลงมือ")
- จากไฟล์: `requirements.yml` ระบุ `name:` และ `dependencies:` (เช่น `python=3.9`, `numpy=1.23.5`, `pandas`) แล้ว
  `conda env create -f requirements.yml --prefix <path>` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` ก่อนใช้ไฟล์ yml ที่ได้มา
  ให้ `head` ดู `channels:` ถ้ามี `defaults` หรือ `anaconda` ให้ลบทิ้ง เหลือ `conda-forge` / `bioconda` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
  (FAQ Errno 101, `../reference-official-guide.md` §2.4)
- ลบ: env แบบชื่อ `conda remove --name myenv --all -y`; env แบบ path `rm -rf <path>` (ขอคำตอบตกลงก่อน, ดูข้อ "ลบ env" ด้านบน)
  `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`

## Running a Python script on LANTA HPC using Mamba (p.264929309)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/264929309 · แก้ล่าสุด / modified 2026-08-31 · อ่าน / read 2026-12-15

ใช้ทำอะไร: job script ที่โหลด Mamba, activate env แล้วรัน `python3 file.py`

- ตัวอย่างของหน้า: CPU `-p compute -N 1 -c 128 --ntasks-per-node=1 -t 120:00:00 -A ltxxxxxx` **[เสียเงิน / PAID]**;
  GPU `-p gpu -N 1 -c 16 --gpus-per-node=4 --ntasks-per-node=4 -t 120:00:00` **[เสียเงิน / PAID]** แล้ว
  `module load Mamba/23.11.0-0` → `conda activate tensorflow-2.12.1` → `python3 file.py` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- ขนาด: CPU เต็มโหนด `-c 128`, ครึ่ง `-c 64`, หนึ่งในสี่ `-c 32`; GPU 1/2/4 การ์ด = `--gpus-per-node=N --ntasks-per-node=N`
  `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- แบบฟรี: ใช้ "job script แบบฟรี" ด้านบน (`-p gpu-limited` หรือ `-p compute-limited`, `-A <project>`, `-t` ไม่เกิน 1 วัน,
  ส่งผ่าน `free-sbatch`) `[ของเรา / ours]`
- ส่ง: คู่มือเขียน `sbatch script.sh` และ "ensure that your environment is disabled" ก่อนส่ง `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`

## Running a Jupyter Notebook with Mamba on LANTA HPC (p.246546443)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/246546443 · แก้ล่าสุด / modified 2026-08-31 · อ่าน / read 2026-12-15

ใช้ทำอะไร: รัน Jupyter Notebook เป็น batch job บน compute/GPU node แล้วเปิดจากเบราว์เซอร์บนเครื่องตัวเองผ่าน ssh tunnel
**Jupyter ไม่รันบน frontend เด็ดขาด** `[ของเรา / ours]`

เตรียม env (คู่มือ): `ml Mamba/23.11.0-0`, `conda create -n myenv python=3.9`, `conda activate myenv`, `conda install jupyter`,
PyTorch ด้วย `pip3 install torch torchvision --index-url https://download.pytorch.org/whl/cu126` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
แบบที่ใช้จริง: env ที่ `<F>/envs/<name>` (`-p`), `conda install -y -c conda-forge jupyter`, `pip install --no-input ...`
wheel ของ torch ใหญ่หลาย GB ถ้าดาวน์โหลดเกิน 5 นาทีให้ทำบน transfer node `[ของเรา / ours]` driver ของ GPU node คือ
580.65.06 = CUDA 13.0 จึงใช้ wheel `cu126` ถึง `cu130` ได้ตรง ๆ `[อ่านสดแล้ว / read live]` verify: inside a job: `nvidia-smi`

script ของหน้า (ทั้ง CPU และ GPU) ทำ 4 อย่าง `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`:
1. `port=$(shuf -i 6000-9999 -n 1)`, `node=$(hostname -s)`, `USER=$(whoami)`
2. `echo` บรรทัด tunnel `ssh -L $port:$node:$port $USER@lanta.nstda.or.th -i id_rsa` และ `http://localhost:${port}/?token=...`
   ลงไฟล์ output
3. `unset XDG_RUNTIME_DIR` และถ้ามี `$SLURM_JOBTMP` ให้ `export XDG_RUNTIME_DIR=$SLURM_JOBTMP`
4. `jupyter notebook --no-browser --port $port --notebook-dir=$(pwd) --ip=$node`

partition ของตัวอย่าง: CPU `-p compute -c 128 -t 2:00:00`, GPU `-p gpu -c 16 --gpus-per-node=4 -t 2:00:00` **[เสียเงิน / PAID]**
โน้ตบุ๊กจองทรัพยากรทั้งหมดไว้จนหมด `-t` หรือจน `scancel` จึงควรขอเล็ก ๆ บน partition ฟรี `[ของเรา / ours]`:
```bash
#!/bin/bash
#SBATCH -A <project>
#SBATCH -p gpu-limited          # CPU อย่างเดียว: -p compute-limited และตัด --gpus
#SBATCH -N 1
#SBATCH --gpus=1
#SBATCH -c 16
#SBATCH -t 02:00:00
#SBATCH -J jupyter
#SBATCH -o <F>/runs/%x-%j.out
module purge
module load Miniforge3/25.3.0-3
conda activate <F>/envs/<name>
port=$(shuf -i 6000-9999 -n 1)
node=$(hostname -s)
echo "tunnel: ssh -L ${port}:${node}:${port} ${USER}@lanta.nstda.or.th"
unset XDG_RUNTIME_DIR
if [ -n "$SLURM_JOBTMP" ]; then export XDG_RUNTIME_DIR=$SLURM_JOBTMP; fi
cd <F>
jupyter notebook --no-browser --port "$port" --ip="$node" --notebook-dir=<F>
```
ThaiSC มีตัวอย่างพร้อมใช้ `/project/common/Miniforge3/Jupyter_GPU/Jupyter_Script.sh` ซึ่งเขียน `-p gpu` **[เสียเงิน / PAID]**
และ `-A zz991xxx` ถ้าคัดลอกมาใช้ต้องแก้เป็น `-p gpu-limited` และ `-A <project>` `[อ่านสดแล้ว / read live]`
verify: `ls /project/common/Miniforge3/Jupyter_GPU; grep SBATCH /project/common/Miniforge3/Jupyter_GPU/Jupyter_Script.sh`

ขั้นตอนใช้งาน (คู่มือมี 3 ขั้น, ปรับตามกฎของเรา):
1. ส่ง job ผ่าน `free-sbatch` รอให้ `squeue -j <id>` ขึ้น `R` แล้ว `cat` ไฟล์ output: มีบรรทัด tunnel และท้ายไฟล์มี URL
   `http://127.0.0.1:<port>/tree?token=...` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
2. **นักวิจัยพิมพ์บรรทัด `ssh -L <port>:<node>:<port> <user>@lanta.nstda.or.th` เองใน terminal ของตัวเอง** (เป็นการ login
   ใหม่: ถามรหัสผ่านและรหัสจาก Authenticator ชุดใหม่) แล้วเปิดค้างไว้ ใช้ค่า port และ node จากไฟล์ output ของ job ตัวเอง
   (บรรทัดสำรองในหน้าคู่มือมี port/node ไม่ตรงกับตัวอย่างของมันเอง) `[ของเรา / ours]` คู่มือพิมพ์ `-i id_rsa` ไว้ท้ายบรรทัด
   และบอกว่าถ้าไม่มี private key ให้ตัด `-i id_rsa` ออกแล้วใช้รหัสผ่านกับ verification code `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
   การใช้ SSH key เป็นทางเลือกของนักวิจัยเองผ่านหน้าของ ThaiSC; agent ไม่สร้าง ไม่ติดตั้ง และไม่ใช้ key เองโดยไม่ถูกขอ
   (`../SKILL.md` §6g "SSH keys") `[ของเรา / ours]`
3. เปิด URL ท้ายไฟล์ output (`http://127.0.0.1:<port>/tree?token=...`) ในเบราว์เซอร์ของเครื่องตัวเอง `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
4. เลิกใช้: ปิดเบราว์เซอร์และ terminal ที่เป็น tunnel แล้ว `scancel <jobid>` ไม่งั้น job ยังรันต่อจนหมด `-t`
   (บน partition ที่เสียเงินก็คิดเงินต่อ) `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`

ข้อควรระวัง `[ของเรา / ours]`: Jupyter ฟังที่ `--ip=$node` (ไม่ใช่ 127.0.0.1) token จึงเป็นตัวกันคนอื่นเพียงอย่างเดียว:
ห้ามวาง token ลงแชต, issue หรือ repo; port สุ่มอาจชนกับของคนอื่น ถ้า Jupyter เริ่มไม่ได้เพราะ port ถูกใช้ ให้ `scancel`
แล้วส่งใหม่; คำเตือน `jupyter_nbextensions_configurator could not be found` ใน log ไม่ใช่ error

## Using cray-python on LANTA HPC to generate a virtual environment (p.300875777)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/300875777 · แก้ล่าสุด / modified 2026-09-01 · อ่าน / read 2026-12-15

ใช้ทำอะไร: สร้าง Python venv ธรรมดาจาก Python ของ Cray PE (ไม่ใช้ conda)

- **[หน้าเก่า / OUTDATED]** หน้าบอกว่ามีแค่ `cray-python/3.9.13.1` และเป็น default; ตอนนี้มี `3.9.13.1, 3.10.10, 3.11.7, 3.12.12`
  default คือ **3.12.12** (3.9.13.1 ยังโหลดได้ถ้าระบุ) `[อ่านสดแล้ว / read live]`
  verify: `module -t avail cray-python; module spider cray-python/3.12.12`
- ขั้นตอน (คู่มือ): `ml cray-python/<ver>` → `python -m venv ./myenv` → `source ./myenv/bin/activate` → `deactivate`
  → ลบด้วย `rm -rf ./myenv` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` การสร้าง venv และ `pip install` เป็นงานจัดการ
  package จึงทำบน frontend ได้ภายใน 5 นาที; ใช้ path ใน project dir `[ของเรา / ours]`:
  ```bash
  module load cray-python/3.12.12
  python -m venv <F>/envs/<name>
  source <F>/envs/<name>/bin/activate
  pip install --no-input <packages>
  deactivate
  ```
- ต้อง `deactivate` ก่อน `module unload cray-python` หรือ `module purge` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- ต้องโหลด `cray-python/<ver>` ก่อน `python -m venv` เสมอ ไม่งั้นได้ Python 3.6.15 ของระบบ และใน job ให้โหลดเวอร์ชันเดียวกับ
  ที่ใช้สร้าง venv `[ของเรา / ours]`

## Utilizing cray-python to execute a Python script on LANTA HPC (p.317292545)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/317292545 · แก้ล่าสุด / modified 2026-08-31 · อ่าน / read 2026-12-15

ใช้ทำอะไร: job script ที่โหลด cray-python, `source` venv แล้วรัน `python3 file.py`

- ตัวอย่างของหน้า: CPU `-p compute -c 128 -t 120:00:00` และ GPU `-p gpu -c 16 --gpus-per-node=4 --ntasks-per-node=4 -t 120:00:00`
  **[เสียเงิน / PAID]**, `-A ltxxxxxx`, `module load cray-python/3.9.13.1`, `source /home/username/myenv/bin/activate`
  `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- **[หน้าเก่า / OUTDATED]** `cray-python/3.9.13.1` ไม่ใช่ default แล้ว (default 3.12.12) ให้โหลดเวอร์ชันที่สร้าง venv ไว้
  `[อ่านสดแล้ว / read live]` verify: `module -t avail cray-python`
- แบบฟรี: "job script แบบฟรี" ด้านบน โดยเปลี่ยนสองบรรทัดเป็น `module load cray-python/3.12.12` และ
  `source <F>/envs/<name>/bin/activate`; `-p gpu-limited`/`compute-limited`, `-A <project>`, `-t` ไม่เกิน 1 วัน, ส่งผ่าน `free-sbatch`
  `[ของเรา / ours]`
- ขนาด CPU/GPU และ "environment disabled ก่อน sbatch" เหมือนหน้า Mamba (p.264929309) `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`

## Executing a Jupyter Notebook with the cray-python module on the LANTA HPC (p.317358081)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/317358081 · แก้ล่าสุด / modified 2026-08-31 · อ่าน / read 2026-12-15

ใช้ทำอะไร: Jupyter ด้วย venv ของ cray-python, ผ่าน batch job + ssh tunnel

- เตรียม (คู่มือ): `ml cray-python/3.9.13.1`, `python -m venv ./myenv`, `source ./myenv/bin/activate`,
  `pip install jupyter notebook`, PyTorch: `pip3 install torch torchvision --index-url https://download.pytorch.org/whl/cu126`
  `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` **[หน้าเก่า / OUTDATED]** default ตอนนี้ 3.12.12 `[อ่านสดแล้ว / read live]`
  verify: `module -t avail cray-python` ใช้ venv ที่ `<F>/envs/<name>` และ `pip install --no-input` `[ของเรา / ours]`
- job script ของหน้าเหมือนหน้า Mamba ทุกอย่าง ยกเว้นสองบรรทัดแรก: `module load cray-python/3.9.13.1` และ
  `source /home/username/myenv/bin/activate`; partition `-p compute` / `-p gpu` **[เสียเงิน / PAID]**
  `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- แบบฟรีและขั้นตอน tunnel/ปิด: ใช้ script ฟรีและขั้น 1-4 ของหน้า Mamba Jupyter (p.246546443) โดยเปลี่ยนสองบรรทัดเป็น
  `module load cray-python/<ver>` และ `source <F>/envs/<name>/bin/activate` `[ของเรา / ours]`

## Creating a virtual environment using uv on LANTA HPC (p.1723564033)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1723564033 · แก้ล่าสุด / modified 2026-09-01 · อ่าน / read 2026-12-15

ใช้ทำอะไร: ติดตั้ง `uv` เอง (ไม่ต้องสิทธิ์ admin) แล้วสร้าง venv ด้วย uv

- **ระบบไม่มี `uv`** (ไม่มีโมดูล ไม่มีใน PATH) ต้องติดตั้งในพื้นที่ของผู้ใช้ `[อ่านสดแล้ว / read live]`
  verify: `command -v uv || echo "no uv"; module spider uv`
- ทางของคู่มือ: `curl -LsSf https://astral.sh/uv/install.sh | sh` หรือ `wget -qO- https://astral.sh/uv/install.sh | sh` แล้ว
  `uv --version` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- ข้อสังเกต `[ของเรา / ours]`: installer นี้ดาวน์โหลด script มารันทันที ลง binary ไว้ใต้ home และอาจแก้ไฟล์ profile ของ shell
  (`~/.bashrc` ฯลฯ) ซึ่งคู่มือ ThaiSC เตือนไม่ให้ใส่ path ไว้ใน `~/.bashrc` ทางที่แนะนำกว่าคือติดตั้ง `uv` จาก conda-forge
  ลงใน env ของ Miniforge3 (หน้า p.1728446492) ถ้าจะใช้ installer ให้ถามนักวิจัยก่อน และกำหนดที่ลงกับปิดการแก้ profile ผ่าน
  ตัวแปรของ installer (ชื่อตัวแปรตามเอกสารของ uv ให้ตรวจก่อนใช้) verify: https://docs.astral.sh/uv/reference/installer/
- สร้าง venv (คู่มือ): `uv venv` (สร้าง `.venv` ใน directory ปัจจุบัน) หรือ `uv venv --python 3.12.0` แล้ว
  `source .venv/bin/activate`, `deactivate`, ลบด้วย `rm -rf .venv` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- กับดัก: ตัวอย่าง `uv venv` แบบไม่ระบุ `--python` ในหน้าคู่มือได้ "CPython 3.6.15" คือ Python ของระบบ (เก่าเกินใช้) ให้ระบุ
  `--python <ver>` เสมอ `[ของเรา / ours]` การระบุเวอร์ชันที่ไม่มีในเครื่องทำให้ uv ดาวน์โหลด Python มาเก็บ และ cache ของ uv
  ก็อยู่ใต้ home โดยค่าเริ่มต้น จึงควรย้าย cache และที่เก็บ Python ไปไว้ใน project dir (ตัวแปร `UV_CACHE_DIR`,
  `UV_PYTHON_INSTALL_DIR` ตามเอกสาร uv) และสร้าง venv ที่ `<F>/envs/<name>` (`uv venv --python 3.12 <F>/envs/<name>`)
  `[ของเรา / ours]` verify: `uv --help; uv venv --help` และ https://docs.astral.sh/uv/reference/environment/

## Running a Python script using uv on LANTA HPC (p.1728446480)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1728446480 · แก้ล่าสุด / modified 2026-08-31 · อ่าน / read 2026-12-15

ใช้ทำอะไร: job script ที่ `source /path-to-.venv/bin/activate` แล้วรัน `python3 file.py` (ไม่มี `module load`)

- ตัวอย่างของหน้า: `-p compute -c 128` และ `-p gpu -c 16 --gpus-per-node=4 --ntasks-per-node=4`, `-t 120:00:00`,
  `-A ltxxxxxx` **[เสียเงิน / PAID]** `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- แบบฟรี: "job script แบบฟรี" ด้านบน แทนสองบรรทัด module/activate ด้วย `source <F>/envs/<name>/bin/activate`
  (ถ้า venv สร้างจาก cray-python ให้ `module load cray-python/<ver>` เดิมก่อน; ถ้า uv ดาวน์โหลด Python มาเอง venv ชี้ไปที่
  Python นั้น ต้องอยู่ในที่ที่ node มองเห็น เช่น project dir) `[ของเรา / ours]`
- ส่งจาก shell ที่ `deactivate` แล้ว `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`

## Running a Jupyter Notebook with uv on LANTA HPC (p.1728348164)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1728348164 · แก้ล่าสุด / modified 2026-08-31 · อ่าน / read 2026-12-15

ใช้ทำอะไร: Jupyter ด้วย venv ของ uv

- เตรียม (คู่มือ): ติดตั้ง uv (installer เดียวกับ p.1723564033), `uv venv --python 3.10.0`, `source .venv/bin/activate`,
  `uv pip install jupyter`, PyTorch: `uv pip install torch torchvision --index-url https://download.pytorch.org/whl/cu126`
  `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` ใช้ venv ที่ `<F>/envs/<name>` และ cache ของ uv ใน project dir `[ของเรา / ours]`
- job script: เหมือนหน้า Mamba ทุกอย่าง แต่บรรทัด env คือ `source /path-to-.venv/bin/activate`; partition `-p compute` /
  `-p gpu` **[เสียเงิน / PAID]** `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- แบบฟรีและขั้นตอน tunnel/ปิด: script ฟรีและขั้น 1-4 ของหน้า Mamba Jupyter (p.246546443) แทนบรรทัด module/activate ด้วย
  `source <F>/envs/<name>/bin/activate` `[ของเรา / ours]`

## Using uv with Miniforge3 and cray-python on LANTA HPC (p.1728446492)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1728446492 · แก้ล่าสุด / modified 2026-09-01 · อ่าน / read 2026-12-15

ใช้ทำอะไร: ได้ `uv` มาโดยไม่ต้องใช้ installer แล้วใช้ `uv pip install` (เร็วกว่า pip) ใน env ที่มีอยู่

- กับ Miniforge3 (คู่มือ): `ml Miniforge3/25.3.0-3` → `conda create -n envname python=3.10 uv` → `conda activate envname` →
  `uv --version` (ตัวอย่างแสดง `uv 0.12.6`); env ที่มีแล้ว: `conda install uv` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
  แบบที่ใช้จริง `[ของเรา / ours]`:
  ```bash
  module load Miniforge3/25.3.0-3
  export CONDA_PKGS_DIRS=<F>/conda-pkgs
  conda create -y -p <F>/envs/<name> -c conda-forge python=3.12 uv
  conda activate <F>/envs/<name>
  uv pip install <package>            # ลงใน env ที่ activate อยู่
  ```
  verify: `module -t avail Miniforge3`
- กับ cray-python (คู่มือ): `python -m venv ./myenv` → `source ./myenv/bin/activate` → `pip install uv` → `uv pip install <package>`
  `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` หน้านี้ไม่ได้ `ml cray-python/<ver>` ก่อน `python -m venv` ทำให้ได้ Python 3.6.15
  ของระบบ ให้โหลด `cray-python/3.12.12` (หรือเวอร์ชันที่ต้องการ) ก่อนเสมอ `[ของเรา / ours]` verify: `module -t avail cray-python`
- PyTorch: `uv pip install torch torchvision --index-url https://download.pytorch.org/whl/cu126` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
  ขนาดหลาย GB: เกิน 5 นาทีให้ทำบน transfer node `[ของเรา / ours]`
- การใช้ `uv pip install` ใน conda env คือการผสม pip เข้า conda env: ลง package จาก conda ให้ครบก่อน แล้วค่อยใช้ uv/pip
  เป็นขั้นสุดท้าย `[ของเรา / ours]` หน้าที่เกี่ยวข้องคือ cuda-compat (`../reference-official-guide.md` §2.6)

## การใช้งานคำสั่ง pip และ conda บน LANTA (p.560791555)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/560791555 · แก้ล่าสุด / modified 2024-09-05 · อ่าน / read 2026-12-15

ใช้ทำอะไร: อธิบายความต่างของ pip กับ conda และวิธีใช้ทั้งสองบน LANTA (หน้าภาษาไทย อยู่ใต้ "ทักษะพื้นฐานสำคัญ")

- ความต่าง `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`: pip ติดตั้งเฉพาะ Python package ทำงานใน venv ระดับ Python;
  conda ติดตั้ง dependency ที่ไม่ใช่ Python ได้ด้วย (C library, R library) env เป็นระดับระบบ แก้ปัญหาเวอร์ชันไม่เข้ากันได้ดีกว่า
- pip ใน conda env (Mamba): `ml Mamba/23.11.0-0` → `conda create -n env-name python=3.9` → `conda activate env-name` →
  `pip install package_name` / `pip uninstall package_name` / `pip list` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`
- pip ใน venv (cray-python): `ml cray-python/3.10.10` → `python -m venv ./env-name` → `source ./env-name/bin/activate` → pip
  เหมือนข้างบน `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` (หน้าพิมพ์หัวข้อย่อยผิดเป็น "เรียกใช้งานโปรแกรม Mamba" ทั้งที่
  คำสั่งเป็น cray-python) `Mamba/23.11.0-0` และ `cray-python/3.10.10` ยังมีอยู่จริง แต่ default ของ cray-python คือ 3.12.12
  `[อ่านสดแล้ว / read live]` verify: `module -t avail Mamba cray-python`
- conda (Mamba): `conda install package_name`, `conda remove --name env-name package_name`, `conda list`
  `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` env แบบ path ใช้ `-p <path>` แทน `--name` `[ของเรา / ours]`
- **channel:** ใช้ได้เฉพาะ channel ฟรี เช่น `conda-forge`, `bioconda`; ห้าม channel ที่คิดค่าบริการ (หน้าเขียน "default" หมายถึง
  channel `defaults`) และ `anaconda` `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` ระบุ channel ตรง ๆ ได้:
  `conda install -y -c conda-forge <pkg>` และตรวจ `~/.condarc` ว่าไม่มี `defaults` `[ของเรา / ours]`
  verify: `cat ~/.condarc; module load Miniforge3/25.3.0-3; conda config --show channels`
- แบบที่ใช้จริง: env ที่ `<F>/envs/<name>`, `-y` / `--no-input`, ติดตั้งบน frontend ภายใน 5 นาที; ทุกคำสั่งที่ `import`
  หรือรันโค้ดอยู่ใน job (ดู "สรุปก่อนลงมือ") `[ของเรา / ours]`
