# GPU, AI และ Deep Learning บน LANTA (GPU, AI, ML and Deep Learning)

ไฟล์นี้ย่อหน้าคู่มือทางการของ ThaiSC (ไม่ใช่เอกสารทางการ) อ่านเมื่อ 2026-12-15 ความหมายของแท็ก `[...]` ดูที่ [`README.md`](README.md) ในโฟลเดอร์เดียวกัน

ทุกตัวอย่างในหน้าทางการที่ใช้ `-p gpu` / `-p compute` คือ partition ที่ **เสียเงิน (SHr)** ในไฟล์นี้จะเขียนแบบฟรีให้ด้วยเสมอ (`gpu-limited`, `compute-limited`, `memory-limited` ส่งผ่าน guard `free-sbatch`, SKILL.md §3 และ §6c) ส่วนแบบเสียเงินใช้ได้เฉพาะเมื่อผู้อนุมัติ OK งานนั้น (SKILL.md กฎข้อ 3) และ account ตัวอย่าง (`ltxxxxxx`, `xxyyyyyy`) ให้เปลี่ยนเป็น `-A <project>` [ของเรา / ours]

## ก่อนเริ่ม: ของที่มีให้ใช้แล้วบน LANTA (ไม่ได้มาจากหน้าใดหน้าหนึ่ง)

ส่วนนี้รวบรวมข้อเท็จจริงที่อ่านสดบนเครื่อง ไว้ให้ agent เช็กก่อนทำตามหน้าคู่มือด้านล่าง

- **การ์ด GPU**: โหนด GPU ทุกโหนดของ LANTA มี 4x NVIDIA A100-SXM4 40 GB (job ที่อ่านเห็น 40 GB และ Slurm ไม่มี GPU ชนิดอื่นในรายการ: `gpu:a100:4` บน `gpu` (174 โหนด), `gpu-devel` (2), `gpu-limited` (143) ไม่มี node feature ที่แยกการ์ด) driver 580.65.06 = CUDA 13.0, compute capability 8.0, รองรับ bf16 [อ่านสดแล้ว / read live]
  verify: `sinfo -o '%P %D %G' -p gpu,gpu-devel,gpu-limited`
  verify: inside a job: nvidia-smi
- โมเดลพร้อม KV cache ต้องลงใน 40 GB ต่อการ์ด [อ่านสดแล้ว / read live]
- **`CUDA_VISIBLE_DEVICES`**: job ที่ขอ `--gpus=1` ได้ `CUDA_VISIBLE_DEVICES=2`; `nvidia-smi` ยังแสดงการ์ดครบ 4 ใบ แต่ torch เห็นแค่ใบของตัวเอง (เป็น `cuda:0`) [อ่านสดแล้ว / read live] ดังนั้นห้ามเลือกการ์ดด้วยเลขจริงของเครื่อง ให้ใช้เลขที่ torch เห็น (0 ถึง จำนวนที่ขอ - 1) [ของเรา / ours]
- **partition GPU ฟรี**: `gpu-limited` ฟรี (billing weight 0) สูงสุด 1 วันต่องาน, 4 โหนดต่องาน; smoke job `--gpus=1 -c 16 -t 20:00` จบ COMPLETED ใน 00:05:09 exit 0:0, `AllocTRES` ไม่มี billing, `sbalance` ไม่เปลี่ยน (ใช้ไป 0.00) [อ่านสดแล้ว / read live]
  verify: `scontrol show partition gpu-limited -o`
- **ไม่ระบุ `-t` = 6 ชั่วโมง** (30 นาทีบน `-devel`) ใส่ `-t` เสมอ [อ่านสดแล้ว / read live]
  verify: `scontrol show partition gpu-limited -o`
- **โฟลเดอร์ LLM กลาง `/project/common/LLM`** (อ่านได้อย่างเดียวสำหรับผู้ใช้ `touch` ได้ Permission denied) [อ่านสดแล้ว / read live]
  verify: `ls /project/common/LLM /project/common/LLM/HF /project/common/LLM/HF/model`
  - `HF/setup.sh` ตั้ง `HF_HOME=/project/common/LLM/HF` และ `HF_HUB_CACHE=/project/common/LLM/HF/model`; ในนั้นมีโมเดลที่โหลดไว้แล้ว (เช่น ThaiLLM-8B/30B, gemma-4 หลายขนาด, Qwen3.5-4B/2B, Qwen3-0.6B, Qwen3-8B, Qwen3-VL, DeepSeek-OCR-2; รายชื่อเต็มอ่านจาก README ในโฟลเดอร์) [อ่านสดแล้ว / read live] **เช็กที่นี่ก่อนดาวน์โหลดโมเดลเอง** ไม่ต้องโอนไฟล์ ไม่กิน quota [ของเรา / ours]
  - `env/hf_trl_cu130`: conda env สำเร็จรูป (python 3.12, torch 2.13.0+cu130, CUDA 13.0, transformers, trl, peft, accelerate, datasets) [อ่านสดแล้ว / read live]
    verify: `ls /project/common/LLM/env`
  - เปิดใช้ใน job ได้จริง: `module purge; module load Miniforge3/25.3.0-3; conda activate /project/common/LLM/env/hf_trl_cu130` (`CONDA_PREFIX` เป็น path นั้น, `python` มาจาก env นั้น) แล้ว `source /project/common/LLM/HF/setup.sh` [อ่านสดแล้ว / read live]
    verify: `module -t avail Miniforge3`
  - `check_script/smoke_test.py` ใน job: Full SFT ผ่าน (peak 4.46 GB, 28 s) และ LoRA ผ่าน (peak 2.26 GB); transformers เตือนว่า `torch_dtype` เลิกใช้แล้ว ให้ใช้ `dtype`; `WANDB_MODE=offline` พอ [อ่านสดแล้ว / read live]
  - เพราะโฟลเดอร์นี้อ่านได้อย่างเดียว: อ่านโมเดลกลางแบบ offline ด้วย `HF_HUB_OFFLINE=1 TRANSFORMERS_OFFLINE=1 HF_DATASETS_OFFLINE=1` และอะไรที่ต้องเขียน (cache ของ datasets, โมเดลที่โหลดเอง) ให้ชี้ไปโฟลเดอร์ของตัวเอง (`HF_DATASETS_CACHE=<F>/hf-datasets` หรือ `HF_HOME` ของตัวเองสำหรับโมเดลของตัวเอง) [อ่านสดแล้ว / read live]
  - สคริปต์ smoke job แบบเต็ม (ฟรี ~20 นาที): SKILL.md §6d "The first LLM job" [ของเรา / ours]
- **conda env กลางของ module**: `Miniforge3/25.3.0-3` มี `pytorch-2.8.0`, `tensorflow-2.20.0`, `lightning-2.5.3`; `Mamba/23.11.0-0` (เก่ากว่า) มี `pytorch-2.2.2`, `tensorflow-2.12.1` [อ่านสดแล้ว / read live]
  verify: `module -t avail Mamba Miniforge3`
- **ตัวอย่าง DDP / Jupyter ของ ThaiSC บนเครื่อง** อยู่ที่ `/project/common/Miniforge3` (`DDP_1N`, `DDP_2N`, `Finetune_BERT_1N/2N`, `Jupyter_GPU`) ใช้ `Miniforge3/25.3.0-3` + `pytorch-2.8.0` และ `export NCCL_SOCKET_IFNAME=hsn` แต่ **เขียนไว้กับ `-p gpu` (เสียเงิน) และ `-A zz991xxx`** ก๊อปมาแล้วต้องแก้เป็น `-p gpu-limited` และ `-A <project>` [อ่านสดแล้ว / read live]
  verify: `ls /project/common/Miniforge3`
- **โหนดคำนวณไม่มีอินเทอร์เน็ต**: โมเดล ข้อมูล wheel ทุกอย่างต้องเตรียมไว้ก่อน `sbatch` [อ่านสดแล้ว / read live]
- **Token ของ Hugging Face (โมเดลที่ต้องขอสิทธิ์ / gated)**: ห้ามใส่ token ในไฟล์ใด ๆ (สคริปต์ Python, job script, repo) และห้ามวางในแชต ผู้วิจัยใส่เองในเทอร์มินัลของตัวเองด้วย `hf auth login` หรือ `HF_TOKEN` เฉพาะ shell นั้น แล้ว `hf auth logout` เมื่อเสร็จ (SKILL.md §6d) [ของเรา / ours]
- **ห้ามรัน Python คำนวณบน frontend** (import torch, เทสต์, smoke ก็ไม่ได้): ทำใน job เท่านั้น ยกเว้นการติดตั้งแพ็กเกจ และการดาวน์โหลดบน transfer node (SKILL.md "LANTA's usage rules" ข้อ 1, 2, 9) [ของเรา / ours]

## AI, Machine learning, and Deep learning (p.259850310)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259850310 · แก้ล่าสุด / modified 2024-02-28 · อ่าน / read 2026-12-15

หน้าสารบัญเท่านั้น ใต้หน้านี้มีสองหน้า: DataParallel (DP) และ Distributed Data-Parallel (DDP) ด้านล่าง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## Multi-GPUs Training with PyTorch on LANTA -- DataParallel (DP) (p.238419982)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/238419982 · แก้ล่าสุด / modified 2024-03-29 · อ่าน / read 2026-12-15

**ใช้ทำอะไร**: ตัวอย่างเล็กที่สุดของ `nn.DataParallel` ใน PyTorch: process เดียว แบ่ง batch ไปทุกการ์ดในโหนดเดียว [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**โค้ด (`basic-multi-gpu-pytorch.py`)** ทำตามลำดับนี้ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
1. พิมพ์ `torch.__version__`, `torch.cuda.is_available()`, `torch.version.cuda`, `torch.cuda.device_count()` (ใช้เช็กสภาพแวดล้อม)
2. สร้าง `RandomDataset` (100 แถว, 5 feature) และ `DataLoader(batch_size=30)`
3. โมเดล `nn.Linear(5, 2)` ที่พิมพ์ขนาด input/output ใน `forward`
4. `device = torch.device("cuda:0" if torch.cuda.is_available() else "cpu")`; ถ้า `device_count() > 1` ห่อด้วย `nn.DataParallel(model)` แล้ว `model.to(device)`
5. วนทุก batch: `output = model(data.to(device))`

**ผลที่หน้าแสดง** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- บนโหนด compute (ไม่มี GPU): `cuda available? : False`, batch 30 ไม่ถูกแบ่ง
- บนโหนด GPU: `Let's use 4 GPUs!` batch 30 ถูกแบ่งเป็น 8/8/8/6 ต่อการ์ด (batch สุดท้าย 10 แบ่งเป็น 3/3/3/1)

**Job script ของหน้า** ใช้ `module load Mamba/23.11.0-0` + `conda activate pytorch-2.2.2` แล้ว `python3 basic-multi-gpu-pytorch.py` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `module -t avail Mamba`
- แบบโหนด compute: `-p compute -N 1 -c 128 --ntasks-per-node=1 -t 120:00:00` **[เสียเงิน / PAID]** แบบฟรี: `-p compute-limited` และ `-t` ไม่เกิน 1 วัน (`compute-limited` สูงสุด 1 วัน) [ของเรา / ours] (การรัน DP บน CPU มีไว้ดูว่าโค้ดทำงานเท่านั้น ใช้ `-c` น้อย ๆ และ `-t` สั้น ๆ ก็พอ [ของเรา / ours])
- แบบโหนด GPU: `-p gpu -N 1 -c 16 --gpus-per-task=1 --ntasks-per-node=4 -t 120:00:00` **[เสียเงิน / PAID]** แบบฟรี: `-p gpu-limited`, `-t` ไม่เกิน `1-00:00:00` ส่งผ่าน `free-sbatch` [ของเรา / ours]
  verify: `scontrol show partition gpu-limited -o`
- DP เป็น process เดียว (`python3` ไม่ได้รันผ่าน `srun`) task ที่ 2-4 ของ `--ntasks-per-node=4` จึงไม่ได้ใช้ ถ้าต้องการแค่ "1 process เห็น 4 การ์ด" ให้ขอการ์ดตรง ๆ เช่น `--gpus=4 -c 64` (ยังไม่ได้ลองบน LANTA) [ของเรา / ours]

**ของเก่าในหน้า**:
- **[หน้าเก่า / OUTDATED]** ผลลัพธ์ของหน้าแสดง `torch 2.2.2+cu118` / CUDA 11.8 จาก env `pytorch-2.2.2` ของ `Mamba/23.11.0-0` env นี้ยังอยู่ [อ่านสดแล้ว / read live] และ build cu118 ยังรันบน driver ใหม่ได้ตามหลักที่ driver ใหม่รันโค้ด CUDA เก่าได้ (ยังไม่ได้ลอง) [ของเรา / ours] แต่ env ใหม่กว่าคือ `pytorch-2.8.0` ใน `Miniforge3/25.3.0-3` [อ่านสดแล้ว / read live]
  verify: `module -t avail Miniforge3 Mamba`
- หน้าแนะนำให้ใช้ DDP แทน DP เมื่อทำงานจริง (หน้า DDP บอกว่า DDP "more powerful") [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## Multi-GPUs Training with PyTorch on LANTA -- Distributed Data-Parallel (DDP) (p.239075329)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/239075329 · แก้ล่าสุด / modified 2024-03-29 · อ่าน / read 2026-12-15

ย่อไว้แล้วบางส่วนใน `../reference-official-guide.md` §5.2 [ของเรา / ours]

**เมื่อไรควรใช้หลายการ์ด**: (1) การ์ดเดียวช้าเกินไป (2) โมเดลใหญ่เกินการ์ดเดียว ยิ่งขอการ์ดเยอะ ยิ่งรอคิวนาน เช็กคิวด้วย `squeue` และโหนดว่างด้วย `sinfo` ก่อน [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**หลักการ DDP (SPMD)**: โมเดลถูกคัดลอกไปทุกการ์ด ข้อมูลแบ่งเท่า ๆ กัน gradient ถูกเฉลี่ยด้วย all-reduce ทุกรอบ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**จุดตั้งค่าหลักในโค้ด** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- `dist.init_process_group("nccl", rank=rank, world_size=world_size)` จะ "block" รอจนทุก process มาครบ
- ค่าที่อ่านจาก Slurm:
  - `rank = int(os.environ["SLURM_PROCID"])` (0 ถึง N-1, N = จำนวน task ของ `srun`; `-N 2 --ntasks-per-node=4` ได้ 8 process)
  - `world_size = int(os.environ["WORLD_SIZE"])` (export เองใน job script = จำนวนโหนด x task ต่อโหนด)
  - `gpus_per_node = int(os.environ["SLURM_GPUS_ON_NODE"])` และ `assert gpus_per_node == torch.cuda.device_count()`
  - `local_rank = rank - gpus_per_node * (rank // gpus_per_node)` แล้ว `torch.cuda.set_device(local_rank)`
- `model = Net().to(local_rank)`; `ddp_model = DDP(model, device_ids=[local_rank])`; optimizer ใช้ `ddp_model.parameters()`
- `DistributedSampler(dataset, num_replicas=world_size, rank=rank)` ใส่ใน `DataLoader(..., sampler=train_sampler, num_workers=int(os.environ["SLURM_CPUS_PER_TASK"]), pin_memory=True)`
- ทดสอบ / บันทึกโมเดลเฉพาะ `rank == 0`; ปิดท้ายด้วย `dist.destroy_process_group()`

**Job script ของหน้า (`SimpleScriptDDP.sh`, `script-N-2-worldsize-8.sh`)** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
```bash
#SBATCH -p gpu                 # [เสียเงิน / PAID] -> ฟรี: -p gpu-limited
#SBATCH -N 2 -c 16
#SBATCH --ntasks-per-node=4
#SBATCH --gpus=8
#SBATCH -t 120:00:00           # gpu-limited สูงสุด 1 วัน -> -t 1-00:00:00 หรือสั้นกว่า
#SBATCH -A ltxxxxxx            # -> -A <project>
module load Mamba/23.11.0-0
conda activate pytorch-2.2.2
export MASTER_PORT=$(expr 10000 + $(echo -n $SLURM_JOBID | tail -c 4))
export WORLD_SIZE=8            # ควรเป็น $(($SLURM_NNODES * $SLURM_NTASKS_PER_NODE))
export MASTER_ADDR=$(scontrol show hostnames "$SLURM_JOB_NODELIST" | head -n 1)
srun python DDP.py
```
verify: `module -t avail Mamba Miniforge3`
- `-p gpu` **[เสียเงิน / PAID]**; แบบฟรีคือ `-p gpu-limited` ส่งผ่าน `free-sbatch` 2 โหนดอยู่ในเพดาน 4 โหนดต่องานของ `gpu-limited` [อ่านสดแล้ว / read live]
  verify: `scontrol show partition gpu-limited -o`
- ใช้ `WORLD_SIZE=$(($SLURM_NNODES * $SLURM_NTASKS_PER_NODE))` แทนการเขียนเลขตายตัว (หน้าเองก็บอกไว้ในคอมเมนต์) [ของเรา / ours]
- ตัวอย่างบนเครื่องรุ่นใหม่ (`/project/common/Miniforge3/DDP_1N`) ใช้ `--gpus-per-node=4 --ntasks-per-node=4 -c 16`, `Miniforge3/25.3.0-3` + `pytorch-2.8.0` และ `export NCCL_SOCKET_IFNAME=hsn` [อ่านสดแล้ว / read live] ใช้ตัวนี้เป็นฐานดีกว่าหน้าเก่า (แต่แก้ `-p gpu` และ `-A`) [ของเรา / ours]
- หน้าใช้ `srun python ...` (ไม่ใช่ `torchrun`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**ค่า Slurm ที่หน้าอธิบาย** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- `-c 16` สำหรับทุกโหนด GPU (64 core / 4 การ์ด) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] โหนด GPU มี 64 CPU จริง [อ่านสดแล้ว / read live]
  verify: `sinfo -p gpu-limited -o '%P %c %G'`
- `--ntasks-per-node` 1 ถึง 4 (= จำนวนการ์ดต่อโหนด); จำนวนการ์ดรวม = `-N` x `--ntasks-per-node`
- **[หน้าเก่า / OUTDATED]** หน้าบอกว่ามี GPU partition แค่ 2 ตัว (`gpu`, `gpu-devel`) และ `-N` บน `gpu` ได้ 1 ถึง 176 ตอนนี้มี `gpu` (174 โหนด), `gpu-limited` (143 โหนด, ฟรี, สูงสุด 4 โหนดต่องาน, 1 วัน), `gpu-devel` (2 โหนด, 2 ชั่วโมง, เสียเงิน) [อ่านสดแล้ว / read live]
  verify: `sinfo -s`
- เพดานต่อ account: `gres/gpu=160`, 5120 CPU [อ่านสดแล้ว / read live]
  verify: `sacctmgr show qos format=Name,MaxTRESPA`
- เวลา `--gpus-per-node=4` job ถือการ์ดครบ 4 ใบ torch เห็น `cuda:0` ถึง `cuda:3` เป็นเลขเทียบกับ `CUDA_VISIBLE_DEVICES` เสมอ ไม่ใช่เลขการ์ดจริง [ของเรา / ours]

**ผลที่หน้าแสดง**: 8 rank บน 2 โหนด (`Group initialized? True`); MNIST DDP 14 epoch ได้ Test accuracy 99% [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**การเตรียมข้อมูล MNIST**: หน้าให้รัน `python` บน frontend แล้ว `datasets.MNIST('data', train=True, download=True, ...)` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] นโยบายไม่อนุญาตให้รัน Python บน frontend (ยกเว้นติดตั้งแพ็กเกจ) และโหนดคำนวณไม่มีเน็ต ทางที่ถูก: ดาวน์โหลดข้อมูลบนเครื่องของผู้วิจัย (สคริปต์เดียวกัน) แล้ว scp ไป transfer node (เส้นทางที่ลองแล้ว) หรือดาวน์โหลดบน transfer node (เส้นทางของ ThaiSC) แล้วใน job ใช้ `download=False` (SKILL.md §6d "Datasets for a job") [ของเรา / ours]

**อ่านต่อ (ลิงก์ในหน้า)**: Princeton scaling analysis และ GPU computing, PyTorch DataLoader docs; หน้านี้อิงจาก repo `PrincetonUniversity/multi_gpu_training` (02_pytorch_ddp) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## การตั้งค่า NCCL Parameters สำหรับการเชื่อมต่อแบบ Multinode (p.522715140)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/522715140 · แก้ล่าสุด / modified 2024-09-04 · อ่าน / read 2026-12-15

**ใช้ทำอะไร**: บทความเชิงเทคนิค (blog) ว่าด้วย NCCL (NVIDIA Collective Communications Library) และผลทดลองปรับค่า 2 ตัวสำหรับเทรนข้ามโหนด [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**สองค่าที่ทดสอบ** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- `NCCL_SOCKET_NTHREADS`: จำนวน CPU thread ที่ใช้เปิดการเชื่อมต่อระหว่างโหนดผ่าน network socket
- `NCCL_NSOCKS_PERTHREAD`: จำนวน socket ต่อ thread
- ตัวอย่าง 8 x 2 = 16 socket; LANTA ปิด Hyper-threading ไว้ จำนวน thread จึงเท่ากับ CPU core ที่ใช้
- **ผลคูณของสองค่าไม่ควรเกิน 64** เพื่อไม่ให้แย่ง CPU จากงานหลัก

**ผลทดลอง** (Llama2-13b, dataset alpaca 52k, 32 โหนด, 1 epoch, DeepSpeed ZeRO stage 3) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- เร็วสุด 8 x 2 = 307.91 s (SD 3.21); 16 x 2 = 309.88 s; 8 x 4 = 311.61 s; 16 x 4 = 313.36 s; 4 x 4 = 316.64 s
- ช้าสุด 1 x 1 = 373.15 s (ช้ากว่า 8 x 2 ราว 21%); 2 x 16 = 348.85 s
- หน้าเตือนว่าโมเดลหรือข้อมูลอื่นอาจได้ผลต่างไป

**ตัวอย่าง job (`submit-batch.sh` + `submit-node.sh`)** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- `#SBATCH -p gpu -c 64 --ntasks-per-node=1 --gpus-per-node=4 -t 1:00:00 -A xxyyyyyy -o ./logs/finetune-%j.out` (ไม่ระบุ `-N` ในไฟล์ ใส่ตอน submit) **[เสียเงิน / PAID]** แบบฟรี: `-p gpu-limited` ได้สูงสุด 4 โหนดต่องาน [อ่านสดแล้ว / read live] ดังนั้นการทดลอง 32 โหนดของหน้าทำได้เฉพาะบน `gpu` ที่เสียเงิน และต้องได้ OK จากผู้อนุมัติพร้อมประมาณ SHr ก่อน [ของเรา / ours]
  verify: `scontrol show partition gpu-limited -o`
- 1 task ต่อโหนด แล้วแต่ละโหนดเรียก `accelerate launch --num_processes $((4 * $COUNT_NODE)) --num_machines $COUNT_NODE --multi_gpu --mixed_precision bf16 --machine_rank $SLURM_PROCID --main_process_ip $MASTER_ADDR --main_process_port $MASTER_PORT --dynamo_backend inductor <train.py> ... --deepspeed <config>.json --bf16 True --tf32 True` ผ่าน `srun --output=${LOG_DIR}/node_log/node-%t.out sh submit-node.sh`
- ตัวแปรสำคัญที่ export: `NCCL_SOCKET_IFNAME=hsn`, `NCCL_SOCKET_NTHREADS`, `NCCL_NSOCKS_PERTHREAD`, `NCCL_TIMEOUT=3600000`, `NCCL_DEBUG=DEBUG`, `NCCL_DEBUG_FILE`, `NCCL_TOPO_DUMP_FILE`, `TORCH_NCCL_BLOCKING_WAIT=0`, `MASTER_ADDR` (โหนดแรกของ `scontrol show hostnames`), `MASTER_PORT=12802`, `COUNT_NODE` (นับจาก `scontrol show hostnames ... | wc -l`), `WANDB_MODE=offline`
- cache ทั้งหมดชี้ไปที่ `$CACHE_PATH`: `TORCH_EXTENSIONS_DIR`, `HF_HUB_CACHE`, `HF_HOME`, `HF_DATASETS_CACHE`, `TORCH_HOME`, `XDG_CACHE_HOME` และ `HF_DATASETS_OFFLINE=1 HF_HUB_OFFLINE=1` (โหนดไม่มีเน็ต)
- `NCCL_SOCKET_IFNAME=hsn` ตรงกับตัวอย่าง DDP รุ่นใหม่บนเครื่อง [อ่านสดแล้ว / read live]

**ของเก่าในหน้า**:
- **[หน้าเก่า / OUTDATED]** หน้าโหลด `module load Mamba` (ไม่ระบุเวอร์ชัน), `PrgEnv-gnu`, `cpe-cuda/23.03`, `cudatoolkit/23.3_11.8` ตอนนี้ `cudatoolkit` เปลี่ยนชื่อเป็น `cuda` แล้ว (Update Notice #1/2025) มี `cuda/10.2 11.0 11.7 11.8 12.0 12.6 12.9 13.0` (default 13.0) [อ่านสดแล้ว / read live] ให้ระบุเวอร์ชันเสมอ เช่น `module load cuda/11.8` แทน `cudatoolkit/23.3_11.8` [ของเรา / ours]
  verify: `module -t avail cuda`
  verify: `module -t avail cpe-cuda`
- โมเดล `meta-llama/Llama-2-*-chat-hf` เป็น gated ต้องขอสิทธิ์และโหลดล่วงหน้า (ดูหัวข้อ Hugging Face ด้านล่าง) [ของเรา / ours]

**ข้อควรระวัง** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]: ตั้งค่าสูงเกินทำให้กิน CPU และ RAM เกินจำเป็น แย่งกับการโหลดข้อมูลและการปรับ weight และเพิ่ม overhead ในการจัดการ thread/socket

**อ้างอิงในหน้า**: เอกสาร NCCL ของ NVIDIA, คู่มือ DeepSpeed ของ Hugging Face Accelerate, และ repo ทดสอบที่หน้าลิงก์ไว้ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## การดาวน์โหลด Model จาก Hugging Face (p.744423439)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/744423439 · แก้ล่าสุด / modified 2025-03-17 · อ่าน / read 2026-12-15

ก่อนทำตามหน้านี้: เช็ก `/project/common/LLM/HF/model` ก่อน โมเดลอาจมีอยู่แล้ว (ดู "ก่อนเริ่ม") [ของเรา / ours]

**ทำที่ไหน**: หน้าแนะนำให้ทำ **ทุกขั้นบน transfer node** `transfer.lanta.nstda.or.th` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] การล็อกอินบน transfer node แบบ interactive และการดาวน์โหลดจากเน็ตบนนั้น skill นี้ยังไม่ได้ลอง (เส้นทางที่ลองแล้วคือดาวน์โหลดบนเครื่องผู้วิจัยแล้ว scp ไป transfer node) [อ่านสดแล้ว / read live] การรัน Python สั้น ๆ เพื่อดาวน์โหลดบน transfer node เป็นข้อยกเว้นเดียวของ "ห้าม Python บน login node" ห้ามใช้โหลด/รัน/ทดสอบโมเดล (SKILL.md usage rule 9) [ของเรา / ours]

**ขั้นตอนของหน้า** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
1. `ml av Mamba` แล้ว `ml Mamba/23.11.0-0`
2. `conda create -n envname python=3.9` แล้ว `conda activate envname`
3. `pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118` แล้ว `pip install huggingface_hub transformers hf_transfer`
4. ตั้ง cache ไปที่โฟลเดอร์ project: `export HF_HUB_CACHE=... HF_HOME=... HF_DATASETS_CACHE=...` (หน้าใช้ `/project/your_project/your_name/.cache/huggingface` ทั้งสามตัว) และ `export HF_HUB_ENABLE_HF_TRANSFER=1` เพื่อให้เร็วขึ้น
5. หาโมเดลบน huggingface.co (ตัวอย่าง `google-bert/bert-base-uncased`) > "Use this model" > Transformers > คัดลอกโค้ด "Load model directly" ไปเป็น `file.py`
6. `chmod u+x file.py` แล้ว `python file.py` ไฟล์จะลงที่ cache ที่ตั้งไว้
7. ใน job script ตั้ง cache สามตัวเดิม และ `export HF_DATASETS_OFFLINE=1 HF_HUB_OFFLINE=1` กันไม่ให้พยายามดาวน์โหลดเพิ่ม

**สิ่งที่ต้องแก้จากหน้า**:
- **[หน้าเก่า / OUTDATED]** หน้าบอกว่า "เครื่อง GPU ทั้งหมดยังใช้ CUDA driver เวอร์ชัน 12.0" จึงแนะนำ wheel `cu118` ตอนนี้ driver คือ 580.65.06 = CUDA 13.0 [อ่านสดแล้ว / read live] ใช้ wheel `cu126` ถึง `cu130` ได้โดยไม่ต้องโหลด `cuda-compat` [ของเรา / ours]
  verify: inside a job: nvidia-smi
- **[หน้าเก่า / OUTDATED]** `Mamba/23.11.0-0` ยังมีอยู่ แต่ module ใหม่คือ `Miniforge3/25.3.0-3` [อ่านสดแล้ว / read live]
  verify: `module -t avail Miniforge3 Mamba`
- สร้าง env ใต้ project ด้วย `conda create -y -p <F>/envs/<name> ...` แทน `-n` (ซึ่งไปลง `~/.conda/envs` ใน home) [ของเรา / ours] home จำกัด 100 GB / 600,000 inode [อ่านสดแล้ว / read live]
  verify: `myquota`
- แยก `HF_HUB_CACHE=<F>/.cache/huggingface/hub` และ `HF_DATASETS_CACHE=<F>/.cache/huggingface/datasets` ใต้ `HF_HOME=<F>/.cache/huggingface` จะเป็นระเบียบกว่าใช้ path เดียวกันทั้งสาม [ของเรา / ours]
- จะใช้ `hf download <org>/<name>` แทนการเขียน `file.py` ก็ได้ผลเดียวกัน [ของเรา / ours]; `chmod u+x` ไม่จำเป็นเมื่อรันด้วย `python file.py` [ของเรา / ours]
- **โมเดล gated**: หน้าให้ใส่ `from huggingface_hub import login; login(token='your_token')` ลงใน `file.py` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] **ห้ามทำแบบนี้**: token ห้ามอยู่ในไฟล์ใด ๆ และห้ามวางในแชต ผู้วิจัยกดยอมรับ licence บนเว็บ แล้วพิมพ์ `hf auth login` เองในเทอร์มินัลของตัวเองบน transfer node (หรือ `HF_TOKEN` เฉพาะ shell นั้น) และ `hf auth logout` เมื่อเสร็จ [ของเรา / ours]
- ใน job ใส่ `TRANSFORMERS_OFFLINE=1` เพิ่มด้วย และ `WANDB_MODE=offline` ถ้าใช้ wandb [ของเรา / ours] smoke job ผ่านด้วยชุดตัวแปรนี้ [อ่านสดแล้ว / read live]
- งานดาวน์โหลดใหญ่บน frontend ห้ามเกิน 5 นาที (นโยบาย Frontend Usage Policy) จึงต้องเป็น transfer node หรือเครื่องของผู้วิจัย [ของเรา / ours]

## วิธีการ download จาก Hugging face (PREP p.519340039)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/519340039 · แก้ล่าสุด / modified 2024-07-25 · อ่าน / read 2026-12-15

หน้าสั้นใน space "How-to" (PREP) เนื้อหาหลักยกมาจากเอกสาร offline mode ของ Transformers [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- ดาวน์โหลดผ่าน `transfer.lanta.nstda.or.th` แล้วใช้งานแบบ offline ในงาน
- `TRANSFORMERS_OFFLINE=1` ให้ Transformers ใช้ไฟล์ในเครื่องอย่างเดียว คู่กับ `HF_DATASETS_OFFLINE=1` สำหรับ Datasets วิธีคือรันโปรแกรมครั้งแรกบนเครื่องที่มีเน็ตให้ cache ไว้ แล้วรันซ้ำบนเครื่องที่ไม่มีเน็ตด้วยตัวแปรสองตัวนี้ บนระบบไฟล์เดียวกัน
- โหลดล่วงหน้าแบบตั้งใจ: `snapshot_download` (ทั้ง repo) หรือ `hf_hub_download` (ไฟล์เดียว) จาก `huggingface_hub`
- โมเดล / dataset ใหญ่: ตั้ง `HF_HOME`, `HF_HUB_CACHE`, `HF_DATASETS_CACHE` ไว้ใน project กัน home เต็ม

ข้อสังเกต:
- การ "รันโปรแกรมครั้งแรกเพื่อ cache" บน transfer node หมายถึงโหลดโมเดลด้วย ซึ่งเกินการดาวน์โหลด ให้ใช้ `snapshot_download` / `hf download` ที่ดาวน์โหลดอย่างเดียวแทน และรันโปรแกรมจริงใน job [ของเรา / ours]
- ใช้ `HF_HUB_OFFLINE=1` เพิ่มด้วย (หน้า p.744423439 และ smoke job ใช้) [ของเรา / ours]
- ลิงก์อ้างอิงของหน้าเป็นเอกสาร Transformers v4.15.0 (เก่า) ชื่อตัวแปรยังเหมือนเดิม [ของเรา / ours]

## Using cuda-compat/13.0 to run PyTorch with CUDA 13.0 on LANTA HPC (p.1730281478)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1730281478 · แก้ล่าสุด / modified 2026-09-01 · อ่าน / read 2026-12-15

ย่อไว้ใน `../reference-official-guide.md` §2.6 ด้วย [ของเรา / ours]

**ใช้ทำอะไร**: ตอนเขียนหน้า driver บนโหนด GPU รองรับแค่ CUDA 12.7 จึงต้องโหลด `cuda-compat/13.0` เพื่อให้ PyTorch ที่ build กับ CUDA 13.0 ใช้การ์ดได้ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**ขั้นตอนของหน้า** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
1. `ml av cuda-compat` เห็น `cuda-compat/13.0` และ `cuda-compat/13.3 (D)` (ไม่ระบุเวอร์ชันจะได้ 13.3) แล้ว `ml cuda-compat/13.0`; เอาออกด้วย `module unload cuda-compat/13.0` หรือ `module reset`
2. `ml Miniforge3/25.3.0-3`; `conda create -n myenv python=3.10`; `conda activate myenv`; `pip3 install torch torchvision` (ไม่ระบุ index URL)
3. เช็กบนโหนด GPU: `srun -p gpu -N 1 --gpus=1 python -c "import torch; print(torch.cuda.is_available())"` ถ้าไม่โหลด cuda-compat จะได้คำเตือน "The NVIDIA driver on your system is too old (found version 12070)" และ `False`; โหลดแล้วได้ `True`

**สถานะตอนนี้**:
- `cuda-compat/13.0` และ `cuda-compat/13.3` (default 13.3) มีจริง [อ่านสดแล้ว / read live]
  verify: `module -t avail cuda-compat`
- **[หน้าเก่า / OUTDATED]** เหตุผลของหน้า (driver CUDA 12.7) ไม่จริงแล้ว: โหนด GPU ใช้ driver 580.65.06 = CUDA 13.0 [อ่านสดแล้ว / read live] และ smoke job ที่ใช้ torch `2.13.0+cu130` จาก `hf_trl_cu130` รันผ่านโดยไม่ได้โหลด `cuda-compat` [อ่านสดแล้ว / read live]
  verify: inside a job: nvidia-smi
- ตอนนี้จึงต้องใช้ cuda-compat เฉพาะโปรแกรมที่ build กับ CUDA **ใหม่กว่า 13.0**: `module load cuda-compat/13.3` ใน job (มี libcuda 610.43.02 รองรับถึง CUDA 13.3, อ่านจาก module file) [อ่านสดแล้ว / read live]
  verify: `module show cuda-compat/13.3`
- **`srun -p gpu` ของหน้า [เสียเงิน / PAID]** และการเรียก `srun` ตรงจาก frontend ข้าม guard ไป แบบฟรี: เขียนเป็น job script สั้น ๆ `-p gpu-limited --gpus=1 -c 16 -t 00:05:00 -A <project>` ที่มี `module load cuda-compat/<ver>` (ถ้าต้องใช้) ก่อนบรรทัด `python -c "import torch; print(torch.__version__, torch.version.cuda, torch.cuda.is_available())"` แล้วส่งผ่าน `free-sbatch` [ของเรา / ours]
- `conda create -n myenv` ไปลงใน home สร้างใต้ project ด้วย `-p <F>/envs/<name>` แทน [ของเรา / ours]
- `pip3 install torch torchvision` บน frontend ดาวน์โหลดหลาย GB อาจเกิน 5 นาที ถ้าใหญ่ให้ใช้ transfer node หรือ env กลางที่มีอยู่แล้ว (`hf_trl_cu130`, `pytorch-2.8.0`) [ของเรา / ours]
- ใน job script: บรรทัด `module load cuda-compat/...` อยู่ก่อนบรรทัด python (หน้าแสดงแค่แบบ interactive) [ของเรา / ours]
