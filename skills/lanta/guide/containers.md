# คอนเทนเนอร์ Apptainer (Singularity) บน LANTA (Containers: Apptainer / Singularity)

ไฟล์นี้ย่อหน้าคู่มือทางการของ ThaiSC (ไม่ใช่เอกสารทางการ) อ่านเมื่อ 2026-12-15 ความหมายของแท็ก `[...]` ดูที่ [`README.md`](README.md) ในโฟลเดอร์เดียวกัน รายละเอียดคำสั่งเต็มของชุดหน้า Apptainer อยู่ใน `../reference-official-guide.md` §3

ทุกตัวอย่างในหน้าทางการใช้ `-p gpu` / `-p compute` ซึ่ง **เสียเงิน (SHr)** ในไฟล์นี้เขียนแบบฟรีให้เสมอ (`gpu-limited`, `compute-limited`, ส่งผ่าน guard `free-sbatch`, SKILL.md §3 และ §6c) แบบเสียเงินใช้ได้เฉพาะเมื่อผู้อนุมัติ OK งานนั้น (SKILL.md กฎข้อ 3) และ `-A ltxxxxxx` ให้เปลี่ยนเป็น `-A <project>` [ของเรา / ours]

## สรุปสั้นก่อนใช้ (รวมจากหลายหน้า)

- **เวอร์ชัน**: มีแค่ `Apptainer/1.1.6` (เป็น default) `apptainer --version` ได้ `apptainer version 1.1.6-1.el8` [อ่านสดแล้ว / read live] ระบุเวอร์ชันทุกครั้ง: `module load Apptainer/1.1.6` [ของเรา / ours]
  verify: `module -t avail Apptainer`
- มี `/project/common/Apptainer/template-script.sh` บนเครื่อง [อ่านสดแล้ว / read live]
  verify: `ls /project/common/Apptainer`
- **cache และ tmp อย่าให้ลง `$HOME`** (home มี 100 GB / 600,000 inode [อ่านสดแล้ว / read live]): ก่อน `pull` / `build` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  ```bash
  export APPTAINER_CACHEDIR=/scratch/<project-dir>/<F>/.apptainer
  export APPTAINER_TMPDIR=/scratch/<project-dir>/<F>/.apptainer
  mkdir -p /scratch/<project-dir>/<F>/.apptainer
  ```
  verify: `myquota`
- **`--nv`** ให้คอนเทนเนอร์เห็น GPU, **`-B <host>:<container>`** bind โฟลเดอร์จากเครื่องเข้าไป (หน้าใช้ `-B $PWD:$PWD`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] bind ทุกโฟลเดอร์ที่งานอ่านหรือเขียน เช่น `-B /project/<project-dir>,/scratch/<project-dir>` [ของเรา / ours]
- **ดึงภาพ (pull) และ build บน frontend ได้ตามนโยบาย** ("Building and downloading images through the Singularity/Apptainer command") แต่ต้องไม่เกิน 5 นาที; ภาพใหญ่ (หลาย GB เช่น NGC PyTorch) ให้ดึงหรือ build บนเครื่องของผู้วิจัยแล้ว scp ไฟล์ `.sif` ไป transfer node (เส้นทางที่ลองแล้ว) หรือดึงบน transfer node (เส้นทางที่ ThaiSC แนะนำ ยังไม่ได้ลอง) [ของเรา / ours] (จากนโยบาย; SKILL.md usage rules 2, 7, 9)
- **คำนวณใน job เท่านั้น**: `apptainer exec ... python ...` บน frontend คือการรัน Python บน login node ซึ่งนโยบายไม่อนุญาต หน้าใดที่ทำแบบนั้นจะมีป้าย [ของเรา / ours] และรูปแบบ job ให้ [ของเรา / ours]
- **CUDA ในภาพ**: โหนด GPU ใช้ driver 580.65.06 = CUDA 13.0 [อ่านสดแล้ว / read live] เลือกภาพที่ build กับ CUDA 13.0 หรือเก่ากว่า; ภาพที่ใหม่กว่านั้นอาจใช้ GPU ไม่ได้ (module `cuda-compat` ของเครื่องไม่ได้ถูกส่งเข้าคอนเทนเนอร์เอง ยังไม่ได้ลอง) [ของเรา / ours]
  verify: inside a job: nvidia-smi
- โหนดคำนวณไม่มีอินเทอร์เน็ต ภาพและข้อมูลต้องอยู่บน LANTA ก่อน `sbatch` [อ่านสดแล้ว / read live]

## Container (Apptainer/Singularity) (p.259817577)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259817577 · แก้ล่าสุด / modified 2023-02-19 · อ่าน / read 2026-12-15

หน้าสารบัญภาษาอังกฤษ ใต้หน้านี้มีสองหน้า: รันสคริปต์ Python ด้วย Apptainer และรัน Jupyter ด้วย Apptainer (ด้านล่าง) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## Executing a Python script on LANTA HPC using Apptainer (Singularity) (p.246775809)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/246775809 · แก้ล่าสุด / modified 2026-03-04 · อ่าน / read 2026-12-15

ฉบับภาษาอังกฤษของหน้า p.455049218 (ด้านล่าง) เนื้อหาเหมือนกัน [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `module -t avail Apptainer`

**โหนด compute** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
```bash
#SBATCH -p compute              # [เสียเงิน / PAID] -> ฟรี: -p compute-limited (สูงสุด 1 วัน, 5 งานพร้อมกันต่อ account)
#SBATCH -N 1 -c 128             # เต็มโหนด -c 128, ครึ่งโหนด -c 64, หนึ่งในสี่ -c 32
#SBATCH --ntasks-per-node=1
#SBATCH -t 120:00:00            # บน compute-limited ไม่เกิน 1-00:00:00
#SBATCH -A ltxxxxxx             # -> -A <project>
module load Apptainer/1.1.6
apptainer exec -B $PWD:$PWD file.sif python3 file.py
```
**[เสียเงิน / PAID]** แบบฟรี `-p compute-limited` [ของเรา / ours] ข้อจำกัดของ `compute-limited` [อ่านสดแล้ว / read live]
verify: `scontrol show partition compute-limited -o`

**โหนด GPU** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
```bash
#SBATCH -p gpu                  # [เสียเงิน / PAID] -> ฟรี: -p gpu-limited (สูงสุด 1 วัน, 4 โหนดต่องาน)
#SBATCH -N 1 -c 16
#SBATCH --gpus-per-node=4       # 1 การ์ด: =1 กับ --ntasks-per-node=1; 2 การ์ด: =2/=2; 4 การ์ด: =4/=4
#SBATCH --ntasks-per-node=4
#SBATCH -t 120:00:00            # บน gpu-limited ไม่เกิน 1-00:00:00
#SBATCH -A ltxxxxxx             # -> -A <project>
module load Apptainer/1.1.6
apptainer exec --nv -B $PWD:$PWD file.sif python3 file.py
```
**[เสียเงิน / PAID]** แบบฟรี `-p gpu-limited` ส่งผ่าน `free-sbatch` [ของเรา / ours]
verify: `scontrol show partition gpu-limited -o`

ส่งงาน: หน้าใช้ `sbatch script.sh` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] สำหรับ partition ฟรีให้ส่งผ่าน `free-sbatch` แทน `sbatch` ตรง ๆ [ของเรา / ours]

ข้อสังเกต: บรรทัด `apptainer exec` ไม่ได้รันผ่าน `srun` จึงเป็น process เดียว `--ntasks-per-node=4` จะไม่สร้าง 4 process เอง ถ้าโปรแกรมเป็นแบบ 1 process ต่อการ์ด (DDP) ต้องใช้ `srun apptainer exec ...` (ยังไม่ได้ลองบน LANTA) [ของเรา / ours]

## Utilizing Apptainer (Singularity) to run Jupyter Notebooks on LANTA HPC (p.299237377)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/299237377 · แก้ล่าสุด / modified 2026-03-04 · อ่าน / read 2026-12-15

**ใช้ทำอะไร**: เปิด Jupyter Notebook ในคอนเทนเนอร์บนโหนด GPU ผ่าน batch job แล้วเชื่อมเข้าจากเบราว์เซอร์ของผู้วิจัยด้วย ssh tunnel [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `module -t avail Apptainer`

- **[หน้าเก่า / OUTDATED]** ย่อหน้าแรกของหน้าบอกว่าใช้ "Miniconda" แต่สคริปต์จริงใช้ Apptainer; module Miniconda ไม่มีแล้ว [อ่านสดแล้ว / read live] ถ้าจะใช้ Jupyter แบบ conda ให้ดูตัวอย่าง `/project/common/Miniforge3/Jupyter_GPU/Jupyter_Script.sh` (SKILL.md §6d "Jupyter") [ของเรา / ours]
  verify: `ls /project/common/Miniforge3/Jupyter_GPU`

**Job script ของหน้า** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
```bash
#SBATCH -p gpu                  # [เสียเงิน / PAID] -> ฟรี: -p gpu-limited
#SBATCH -N 1 -c 16
#SBATCH --gpus-per-node=4
#SBATCH --ntasks-per-node=4
#SBATCH -t 2:00:00
#SBATCH -A ltxxxxxx             # -> -A <project>
module load Apptainer/1.1.6
port=$(shuf -i 6000-9999 -n 1)
USER=$(whoami)
node=$(hostname -s)
echo "ssh -L $port:$node:$port $USER@lanta.nstda.or.th"     # หน้าทางการต่อท้ายด้วย -i id_rsa (ดูด้านล่าง)
unset XDG_RUNTIME_DIR
if [ "$SLURM_JOBTMP" != "" ]; then export XDG_RUNTIME_DIR=$SLURM_JOBTMP; fi
apptainer exec --nv -B $PWD:$PWD file.sif jupyter notebook --no-browser --port $port --notebook-dir=$(pwd) --ip=$node
```
- **[เสียเงิน / PAID]** แบบฟรี `-p gpu-limited` ส่งผ่าน `free-sbatch`; notebook ถือ GPU ไว้จนหมด `-t` หรือจน `scancel` จึงตั้ง `-t` สั้น ๆ และขอการ์ดเท่าที่ใช้จริง (เช่น `--gpus-per-node=1 --ntasks-per-node=1`) [ของเรา / ours]
- ภาพ `file.sif` ต้องมี `jupyter` อยู่ข้างใน [ของเรา / ours]

**3 ขั้นตอนของหน้า** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
1. ส่งงาน แล้วอ่านไฟล์ `slurm-<jobid>.out` (ใน log จะมีชื่อโหนด, บรรทัด `ssh -L ...` และ URL `http://127.0.0.1:<port>/?token=...`)
2. ผู้วิจัยพิมพ์บรรทัด `ssh -L <port>:<node>:<port> <user>@lanta.nstda.or.th` **ในเทอร์มินัลของตัวเอง** แล้วเปิดค้างไว้ (เป็นการล็อกอินใหม่ ถามรหัสผ่านและรหัสจาก Authenticator ใหม่)
3. เปิด URL บรรทัดสุดท้ายของ log ในเบราว์เซอร์บนเครื่องตัวเอง

- **เรื่อง `-i id_rsa`**: หน้าทางการเขียนคำสั่ง tunnel พร้อม `-i id_rsa` (ล็อกอินด้วย SSH key) และบอกว่าถ้าไม่มี private key ให้ตัด `-i id_rsa` ออกแล้วใช้รหัสผ่านกับรหัสยืนยันแทน [จากคู่มือ ยังไม่ได้ลอง / guide, untried] การใช้ key เป็นทางเลือกของผู้วิจัยเองผ่านหน้าของ ThaiSC; agent ไม่สร้าง ไม่ติดตั้ง และไม่ใช้ key เองโดยพลการ (SKILL.md §6g "SSH keys") ให้ใช้รูปแบบไม่มี `-i` เป็นค่าเริ่มต้น [ของเรา / ours]
- token ใน URL คือรหัสเข้า notebook อย่าวางในแชตหรือ commit [ของเรา / ours]
- log อาจมีบรรทัด `INFO: underlay of /usr/bin/nvidia-smi required more than 50 (601) bind mounts` ซึ่งเป็นแค่ข้อมูล [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- พอร์ตสุ่ม 6000-9999 อาจชนกับคนอื่นบนโหนดเดียวกัน ถ้า notebook เปิดไม่ขึ้นให้ดู log แล้วส่งงานใหม่ [ของเรา / ours]

**ปิดงาน**: ปิดเบราว์เซอร์และเทอร์มินัล tunnel แล้ว `scancel <jobid>` ไม่อย่างนั้นงานยังรัน (บน partition เสียเงินก็ยังเสียเงิน) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## การใช้งานโปรแกรม Apptainer (p.502956036)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/502956036 · แก้ล่าสุด / modified 2024-07-14 · อ่าน / read 2026-12-15

หน้าแม่ของชุดภาษาไทย: Apptainer (ชื่อเดิม Singularity) คือแพลตฟอร์มคอนเทนเนอร์ สร้างภาพบนเครื่องตัวเองแล้วนำมารันบน HPC ได้ ภาพเป็นไฟล์เดียว ย้ายและทำซ้ำได้ ไม่ต้องติดตั้งซอฟต์แวร์ใหม่ทุกระบบ ใต้หน้านี้มี 5 หน้า: ดาวน์โหลดภาพ, ติดตั้งบน WSL2, สร้างภาพ, รันสคริปต์ Python, รัน Training (ด้านล่าง) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## การดาวน์โหลดไฟล์ Container โดยใช้โปรแกรม Apptainer (p.451117059)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/451117059 · แก้ล่าสุด / modified 2025-07-04 · อ่าน / read 2026-12-15

**โหลด module** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]: `ml av Apptainer` แล้ว `ml Apptainer/1.1.6` (ไม่ระบุเวอร์ชันได้ 1.1.6) ตรงกับเครื่องตอนนี้ [อ่านสดแล้ว / read live]
verify: `module -t avail Apptainer`

**ตั้ง cache ก่อน pull** (กัน `/home/<user>` เต็ม) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]: `APPTAINER_CACHEDIR` และ `APPTAINER_TMPDIR` ไปที่ `/scratch/<project-dir>/<F>/.apptainer` (หน้าเขียน `/scratch/yourproject/username/.apptainer`) ดู "สรุปสั้น" ด้านบน

**รูปแบบคำสั่ง**: `apptainer pull [pull options] [output file] <URI>` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- URI: `library://user/collection/container[:tag]` (library ที่ตั้งค่าไว้), `docker://user/image:tag` (Docker Hub), `shub://user/image:tag` (Singularity Hub)
- options ที่ใช้บ่อย: `--arch` (ค่าเริ่มต้น `amd64`), `--arch-variant`, `--dir` (โฟลเดอร์ปลายทาง), `-F` / `--force` (เขียนทับ), `--library`
  verify: `module load Apptainer/1.1.6; apptainer pull --help`
- แหล่งภาพ: Docker Hub (https://hub.docker.com/), NVIDIA NGC (https://catalog.ngc.nvidia.com/containers)

**ตัวอย่างของหน้า** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
```bash
apptainer pull alpine.sif library://alpine:latest
apptainer pull tensorflow.sif docker://tensorflow/tensorflow:latest-gpu
apptainer pull --arch arm --arch-variant 6 alpine.sif docker://alpine:latest
apptainer pull pytorch.sif docker://nvcr.io/nvidia/pytorch:24.05-py3
apptainer build tensorflow.sif docker://tensorflow/tensorflow:latest      # build ก็ดึงจาก Docker Hub ได้
wget https://data.broadinstitute.org/Trinity/TRINITY_SINGULARITY/trinityrnaseq.v2.15.1.simg
```
- ภาพ `--arch arm` รันบน LANTA ไม่ได้ (โหนดเป็น AMD EPYC x86-64) เป็นแค่ตัวอย่าง option [ของเรา / ours]
- ภาพ GPU (TensorFlow, NGC PyTorch) มักใหญ่หลาย GB ดึงบน frontend อาจเกิน 5 นาที ให้ใช้เครื่องของผู้วิจัยหรือ transfer node (ดู "สรุปสั้น") [ของเรา / ours]
- "24.05" ในหน้านี้คือแท็กภาพ NGC `pytorch:24.05-py3` ไม่ใช่เวอร์ชัน Slurm ภาพนี้น่าจะยังใช้ได้กับ driver ปัจจุบัน (CUDA ในภาพเก่ากว่า 13.0, ยังไม่ได้ลอง) และมีภาพใหม่กว่าใน NGC ให้เลือก [ของเรา / ours]

## การสร้างไฟล์ Container โดยใช้โปรแกรม Apptainer (p.451510274)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/451510274 · แก้ล่าสุด / modified 2024-07-15 · อ่าน / read 2026-12-15

ตัวอย่างของหน้า: เอาภาพ TensorFlow-GPU 2.17.0 มาเพิ่ม OpenCV มีสองวิธี [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**วิธีที่ 1: Sandbox directory** (หน้าบอกว่าง่ายและนิยม)
```bash
apptainer pull original_tensorflow-gpu.sif docker://tensorflow/tensorflow:2.17.0-gpu
apptainer build --sandbox tensorflow_sandbox original_tensorflow-gpu.sif
apptainer shell --writable tensorflow_sandbox
#   ข้างใน: apt-get -y update; apt-get -y install libgl-dev; pip install --upgrade pip; pip install opencv-python; exit
apptainer build modified_tensorflow-gpu.sif tensorflow_sandbox
```

**วิธีที่ 2: ไฟล์ Definition** (`AddOpenCV.def`)
```
Bootstrap: docker
From: tensorflow/tensorflow:2.17.0-gpu
%post
    apt-get -y update
    apt-get -y install libgl-dev
    pip install --upgrade pip
    pip install opencv-python
```
แล้ว `apptainer build tensorflow-gpu_OpenCV.sif AddOpenCV.def`

ข้อสังเกต:
- หน้าไม่ได้บอกว่าบน LANTA ต้องใช้ `--fakeroot` หรือสิทธิ์ root สำหรับ `apt-get` ใน `shell --writable` / `%post` หรือไม่; หน้า WSL2 (ด้านล่าง) ชี้ว่าให้สร้างบนเครื่องตัวเองที่มี `sudo` [ของเรา / ours] ทางที่แนะนำ: build บนเครื่องของผู้วิจัย (Linux หรือ WSL2) แล้วส่งไฟล์ `.sif` ไฟล์เดียวไป transfer node [ของเรา / ours]
- การ build บน frontend อยู่ในรายการที่นโยบายอนุญาต แต่ build ใหญ่ ๆ กิน CPU และอาจดาวน์โหลดเกิน 5 นาที; ถ้าจำเป็นต้อง build บน LANTA และใช้เวลานาน ให้ทำเป็น job บน `compute-limited` (และภาพต้องอยู่บน LANTA แล้วเพราะโหนดไม่มีเน็ต) [ของเรา / ours]
- Sandbox directory มีไฟล์เล็กจำนวนมาก อย่าสร้างใน home [ของเรา / ours] home จำกัด 600,000 inode [อ่านสดแล้ว / read live]
  verify: `myquota`

## การรัน Python Script บน LANTA โดยใช้โปรแกรม Apptainer (p.455049218)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/455049218 · แก้ล่าสุด / modified 2024-07-15 · อ่าน / read 2026-12-15

ฉบับภาษาไทยของ p.246775809 (ด้านบน) job script เหมือนกันทุกบรรทัด (`-p compute` และ `-p gpu` **[เสียเงิน / PAID]** แบบฟรีคือ `compute-limited` / `gpu-limited`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] สิ่งที่หน้าไทยอธิบายเพิ่ม [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- `-c` คือจำนวน core บนโหนด compute (เต็ม 128, ครึ่ง 64, หนึ่งในสี่ 32) โหนด compute มี 128 CPU จริง [อ่านสดแล้ว / read live]
  verify: `sinfo -p compute-limited -o '%P %c'`
- `-B $PWD:$PWD` ทำให้ path ของไฟล์ `.sif` และสคริปต์ Python ในคอนเทนเนอร์ตรงกับ path ที่ส่งงาน
- `--ntasks-per-node` ปกติตั้งให้เท่าจำนวน GPU ที่ใช้; `--gpus-per-node` = จำนวน GPU ต่อโหนด (1, 2 หรือ 4)
- `--nv` เปิดใช้ GPU
- ส่งงานด้วย `sbatch script.sh` (partition ฟรี: ผ่าน `free-sbatch`) [ของเรา / ours]

## การรัน Training ด้วยโปรแกรม Apptainer (p.502398986)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/502398986 · แก้ล่าสุด / modified 2024-07-15 · อ่าน / read 2026-12-15

**ใช้ทำอะไร**: เทรน Fashion-MNIST ด้วย TensorFlow 2.17.0 ในภาพ `tensorflow_2.17.0-gpu.sif` บนโหนด GPU [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `module -t avail Apptainer`

**ไฟล์ 3 ไฟล์** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- `Setup.py`: ดาวน์โหลด `tf.keras.datasets.fashion_mnist` แล้วบันทึกเป็น `mnist_data.npy` (train/test images และ labels)
- `MNIST.py`: โหลด `mnist_data.npy` (ไม่ดาวน์โหลด), normalize / 255, สร้างโมเดล Flatten > Dense(128, relu) > Dense(10) ภายใต้ `tf.distribute.MirroredStrategy()` (ใช้ทุกการ์ดในโหนดจาก process เดียว), เทรน 10 epoch แล้ว evaluate (โค้ดจาก tutorial ของ TensorFlow, MIT License)
- `Submit.sh`: `-p gpu -N 1 -c 16 --gpus-per-node=4 --ntasks-per-node=4 -t 120:00:00 -A ltxxxxxx`, `module load Apptainer/1.1.6`, `apptainer exec --nv -B $PWD:$PWD tensorflow_2.17.0-gpu.sif python3 MNIST.py`

**ขั้นตอนของหน้า** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
1. `ml Apptainer/1.1.6`; `apptainer pull tensorflow_2.17.0-gpu.sif docker://tensorflow/tensorflow:2.17.0-gpu`
2. `apptainer exec -B $PWD:$PWD tensorflow_2.17.0-gpu.sif python Setup.py` (บน frontend เพื่อดาวน์โหลดข้อมูล)
3. `sbatch Submit.sh`

**สิ่งที่ต้องแก้**:
- `Submit.sh` ใช้ `-p gpu` **[เสียเงิน / PAID]** แบบฟรี: `-p gpu-limited`, `-t` ไม่เกิน `1-00:00:00` (งานนี้เล็ก `-t 00:30:00` ก็พอ), `-A <project>`, ส่งผ่าน `free-sbatch` [ของเรา / ours]
  verify: `scontrol show partition gpu-limited -o`
- ขั้นที่ 2 รัน Python (TensorFlow) บน frontend ซึ่งนโยบายไม่อนุญาต [ของเรา / ours] ทางที่ถูก: รัน `Setup.py` บนเครื่องของผู้วิจัย (ใน TensorFlow ธรรมดาหรือภาพเดียวกัน) แล้ว scp `mnist_data.npy` ขึ้น LANTA (เส้นทางที่ลองแล้วคือ scp ไป transfer node) จากนั้น job ก็ใช้ไฟล์นั้นได้เลยเพราะโหนดไม่มีเน็ต (SKILL.md §6d "Datasets for a job") [ของเรา / ours]
- ภาพ TensorFlow-GPU เป็นไฟล์ใหญ่ ถ้าดึงบน frontend เกิน 5 นาทีให้ใช้เครื่องตัวเองหรือ transfer node [ของเรา / ours]
- `MirroredStrategy` เป็น process เดียว `--ntasks-per-node=4` จึงไม่ได้ใช้; สิ่งที่ต้องมีคือ `--gpus-per-node` ตามจำนวนการ์ดที่ต้องการ [ของเรา / ours]

## การติดตั้งโปรแกรม Apptainer โดยใช้โปรแกรม WSL2 บน WINDOW 10/11 (p.506855444)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/506855444 · แก้ล่าสุด / modified 2024-07-15 · อ่าน / read 2026-12-15

**ใช้ทำอะไร**: ติดตั้ง Apptainer บนเครื่อง Windows ของผู้วิจัยเอง (ผ่าน Ubuntu ใน WSL2) เพื่อ build ภาพเองตามหน้า "การสร้างไฟล์ Container" แล้วส่งไฟล์ `.sif` ขึ้น LANTA [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**ขั้นตอนของหน้า** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
1. ค้นหา `cmd` แล้วเปิด Command Prompt แบบ "Run as administrator"
2. `wsl --install` ตั้ง username และรหัสผ่านของ Ubuntu
3. `exit` แล้วเช็ก `wsl --list --verbose` ว่า VERSION เป็น 2
4. `wsl` เพื่อเข้า Ubuntu แล้วติดตั้ง:
   ```bash
   sudo add-apt-repository -y ppa:apptainer/ppa
   sudo apt update
   sudo apt install -y apptainer
   ```
   `sudo` ถามรหัสผ่านที่ตั้งตอนสร้าง Ubuntu
5. `apptainer --version` ถ้าเห็นเวอร์ชันแสดงว่าติดตั้งสำเร็จ

ข้อสังเกต:
- ทั้งหมดนี้ทำบนเครื่องของผู้วิจัย ไม่ใช่บน LANTA และต้องใช้สิทธิ์ผู้ดูแลเครื่อง ผู้วิจัยเป็นคนตัดสินใจและพิมพ์เอง agent ไม่ติดตั้งโปรแกรมระดับระบบบนเครื่องผู้วิจัยโดยพลการ [ของเรา / ours]
- PPA จะติดตั้ง Apptainer รุ่นล่าสุด ซึ่งใหม่กว่า 1.1.6 บน LANTA; ไฟล์ `.sif` ปกติรันข้ามรุ่นได้ แต่ถ้า LANTA รันภาพไม่ได้ ให้ลองบนเครื่องตัวเองก่อนด้วย `apptainer exec <image>.sif <cmd>` แล้วรายงาน ThaiSC (ยังไม่ได้ลอง) [ของเรา / ours]
  verify: `module load Apptainer/1.1.6; apptainer --version`
- ไฟล์ `.sif` ใหญ่ส่งด้วย scp ไป `transfer.lanta.nstda.or.th` (ไฟล์ที่ใช้เวลาเกิน 5 นาทีห้ามส่งผ่าน frontend ตามนโยบาย) [ของเรา / ours]

## ภาพจาก Docker Hub: ที่เก็บ `.sif`, ภาพส่วนตัวกับ token, เพดานการดึง, ทางที่ไม่ต้องใช้ WSL2

หัวข้อนี้เป็นของเราเอง หน้าคู่มือไม่ได้พูดถึงเรื่องเหล่านี้ (ยกเว้นที่ระบุ) [ของเรา / ours]

**เก็บไฟล์ `.sif` ไว้ที่ไหน**
- ไว้ใต้ project: `/project/<project-dir>/<F>/containers/<name>.sif` ภาพ GPU หนึ่งภาพมักหลาย GB home มีแค่ 100 GB และ `/scratch` ล้างไฟล์ที่ไม่ได้แตะ
  30 วัน [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ภาพที่จะใช้ซ้ำจึงไม่ควรอยู่ทั้งสองที่ [ของเรา / ours]
- ส่วน cache และ tmp ของ Apptainer ให้อยู่ใน `/scratch` ตามหน้าคู่มือ ("สรุปสั้น" ข้างบน) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ระบุ path ปลายทางตอน pull เลย: `apptainer pull /project/<project-dir>/<F>/containers/<name>.sif docker://<org>/<image>:<tag>`
  ใส่ tag ที่แน่นอนเสมอ (ไม่ใช้ `latest`) จะได้รู้ว่าผลลัพธ์มาจากภาพไหน [ของเรา / ours]

**ทางที่ไม่ต้องติดตั้ง WSL2 (ไม่ต้องมีสิทธิ์ admin บนเครื่องตัวเอง)** [ของเรา / ours]
1. **ดึงบน frontend** ถ้าภาพเล็กพอที่จะดาวน์โหลดเสร็จใน 5 นาที (นโยบายอนุญาตการดึงภาพบน frontend, `policy-support.md`) ผ่านตัวช่วยแบบมี timeout:
   `R 'module load Apptainer/1.1.6; export APPTAINER_CACHEDIR=... APPTAINER_TMPDIR=...; timeout 280 apptainer pull <dest>.sif docker://<image>:<tag>' 300`
   ถ้าโดน timeout ตัด (exit 124) แปลว่าภาพใหญ่เกิน 5 นาที ห้ามลองซ้ำบน frontend ไปข้อ 2
2. **ดึงบน transfer node** (`transfer.lanta.nstda.or.th`) ซึ่ง ThaiSC แนะนำให้ pull container image ที่นั่น (`access-login.md`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
   นักวิจัยพิมพ์เองในเทอร์มินัลของตัวเอง (transfer node ไม่มี shell ของตัวช่วย) ด้วยคำสั่งเดียวกับข้อ 1 แต่ไม่ต้องมี `timeout`
3. **งาน `compute-limited` ดึงภาพไม่ได้**: node คำนวณไม่มีอินเทอร์เน็ต [อ่านสดแล้ว / read live] สิ่งที่งานทำได้คือส่วนที่ใช้ CPU หนักกับไฟล์ที่อยู่บน LANTA แล้ว
   เช่น `apptainer build` จากไฟล์ `.def` ที่ `Bootstrap: localimage` ชี้ไปที่ `.sif` ที่ดึงมาแล้ว หรือจากโฟลเดอร์ sandbox (ยังไม่ได้ลองบน LANTA;
   หน้าคู่มือไม่ได้บอกว่าต้องใช้ `--fakeroot` หรือไม่ ดูหัวข้อ "การสร้างไฟล์ Container" ข้างบน)
4. ถ้าทั้งหมดนี้ไม่ได้: ดึงบนเครื่องอื่นที่นักวิจัยมีสิทธิ์ (เครื่อง Linux ของแล็บ) แล้ว `scp` ไฟล์ `.sif` ไป transfer node (เส้นทางที่ลองแล้ว)

**ภาพส่วนตัว (private) และ token**
- Apptainer อ่านชื่อผู้ใช้และรหัสของ registry จากตัวแปร `APPTAINER_DOCKER_USERNAME` และ `APPTAINER_DOCKER_PASSWORD`
  (ตัวเลือกของ Apptainer ทั่วไป ยังไม่ได้ลองบน LANTA) ให้ใช้ **access token ของ Docker Hub** ที่ตั้งสิทธิ์อ่านอย่างเดียว ไม่ใช่รหัสผ่านบัญชี
- **คน (นักวิจัย) เป็นคนตั้งค่าเอง** ในเทอร์มินัลของตัวเอง เฉพาะ shell นั้น แล้วล้างทิ้งทันทีหลังดึงเสร็จ:
  ```bash
  read -r -p "Docker Hub username: " APPTAINER_DOCKER_USERNAME
  read -rs -p "Docker Hub token: " APPTAINER_DOCKER_PASSWORD; echo
  export APPTAINER_DOCKER_USERNAME APPTAINER_DOCKER_PASSWORD
  apptainer pull /project/<project-dir>/<F>/containers/<name>.sif docker://<org>/<private-image>:<tag>
  unset APPTAINER_DOCKER_USERNAME APPTAINER_DOCKER_PASSWORD
  ```
  หรือ `apptainer pull --docker-login ...` ซึ่งถามชื่อและ token ในเทอร์มินัล
- token **ไม่อยู่ในไฟล์ใดที่ agent อ่าน** ไม่อยู่ใน repo, job script, `~/.bashrc`, `LOCAL.md` หรือในแชต และไม่ส่งผ่าน shell ของตัวช่วย
  (agent พิมพ์แทนไม่ได้และไม่ควรเห็นค่า) งานใน job ไม่ต้องใช้ token เพราะรันจาก `.sif` ที่ดึงมาแล้ว
- เลี่ยง `apptainer remote login` / `registry login` เพราะเก็บรหัสไว้ในไฟล์ใต้ `~/.apptainer` บน LANTA
- ภาพส่วนตัวที่ดึงมาแล้วเป็นข้อมูลของเจ้าของภาพ อยู่ในโฟลเดอร์ของนักวิจัยเท่านั้น ไม่ไว้ใน `models/` หรือที่แชร์โดยไม่ถามเจ้าของ

**เพดานการดึง (pull rate limit) ของ Docker Hub**
- Docker Hub จำกัดจำนวนครั้งที่ดึงได้ต่อช่วงเวลา ผู้ใช้ที่ไม่ login นับตาม IP address ส่วนบัญชีที่ login ได้เพดานสูงกว่า ตัวเลขเปลี่ยนเป็นระยะ
  ดูค่าปัจจุบันที่ https://docs.docker.com/docker-hub/usage/ (ไม่จดตัวเลขไว้ที่นี่เพราะจะล้าสมัย)
- ผู้ใช้ LANTA ทุกคนน่าจะออกอินเทอร์เน็ตจาก IP ชุดเดียวกัน (เดาเอง ยังไม่ได้วัด) การดึงแบบไม่ login จึงอาจโดนเพดานตั้งแต่ครั้งแรกได้
  อาการคือ `toomanyrequests` หรือ HTTP `429`
- ทางแก้ตามลำดับ: ดึงแบบ login ด้วย token (ข้างบน); ใช้ภาพเดียวกันจาก registry อื่นถ้ามี (NVIDIA NGC `nvcr.io`, `ghcr.io`, `quay.io`);
  รอแล้วลองใหม่ **ครั้งเดียว** (ไม่วนลูป); หรือดึงบนเครื่องอื่นแล้ว `scp` ไฟล์ `.sif` ขึ้นไป
- ดึงภาพหนึ่งครั้งแล้วใช้ไฟล์ `.sif` ซ้ำ ไม่ดึงใหม่ทุกงาน
