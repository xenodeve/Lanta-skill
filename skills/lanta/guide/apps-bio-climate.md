# ชีวสารสนเทศ ภูมิอากาศ (WRF) และ how-to อื่น ๆ (Bioinformatics, Climate and Weather, How-to articles)

ไฟล์นี้ย่อเนื้อหาจากหน้าคู่มือทางการของ ThaiSC (ไม่ใช่เอกสารทางการของ ThaiSC) อ่านเมื่อ 2026-12-15 ความหมายของป้าย `[...]` และบรรทัด `verify:` ดูที่ [`README.md`](README.md) ในโฟลเดอร์เดียวกัน

หน้าที่อยู่ในบทนี้: หมวด Bioinformatics (BLAST+, RAxML-NG, BWA, minimap2, Bowtie, MrBayes, BEAST, MAFFT, Trinity, InterProScan),
หมวด Climate and Weather (WRF และหน้า "Install your own" ของ WRF, WPS, WRF-Chem, WRFDA, WRF-Chem preprocessing tools รวมหน้า
cpeIntel-23.09 ที่ถูกเก็บเข้า archive) และหน้า How-to ใน space `PREP` (OpenTOPAS, MPAS, ROOT, FindFungi, NCL, gridss และสองหน้าของเครื่อง TARA)

---

## ใช้ก่อนอ่านทุกสูตรในบทนี้ (read this before any recipe here)

สูตรของ ThaiSC ในบทนี้แทบทุกหน้าใช้ partition ที่เสียเงิน จะแปลงเป็นแบบฟรีต้องทำมากกว่าเปลี่ยน `-p` อย่างเดียว:

- partition ฟรีที่มีอยู่ตอนนี้ (billing weight = 0): `compute-limited` (สูงสุด 1 วัน, 4 node), `gpu-limited` (1 วัน, 4 node, 143 node), `memory-limited` (2 วัน, 2 node); `compute-limited` กับ `memory-limited` ติด QoS `limitedqueue` = รันพร้อมกันได้ 5 job ต่อ account; ถ้าไม่ใส่ `-t` จะได้ 6 ชั่วโมง [อ่านสดแล้ว / read live]
  verify: `scontrol show partition compute-limited -o` · `scontrol show partition memory-limited -o` · `scontrol show partition gpu-limited -o` · `sacctmgr show qos limitedqueue`
- ส่ง job ฟรีผ่าน guard `free-sbatch` เท่านั้น (SKILL.md "Before every sbatch") ส่วน `-p compute`, `-p memory`, `-p gpu`, `-p *-devel`, `-p *-long` **[เสียเงิน / PAID]** เสีย SHr ต้องได้ OK จากผู้อนุมัติก่อนทุก job (SKILL.md rule 3) [ของเรา / ours]
- ตัวอย่างของ ThaiSC หลายหน้าใช้ `-t 5-00:00:00` หรือ `-t 120:00:00` ซึ่งเกินเพดานของ partition ฟรี (1 วัน / 2 วัน) ฉบับฟรีจึงต้องลด `-t` และงานยาวอย่าง WRF ต้องแบ่งเป็นช่วงด้วย restart file (ดูหัวข้อ WRF) [ของเรา / ours]
- account ในตัวอย่าง (`-A ltxxxxxx` และรูปคล้ายกัน) เป็น placeholder ให้ใส่ `-A <project>` ของเราเอง [ของเรา / ours]
- module ของแอปในบทนี้ (เช่น `BLAST+/2.14.0-cpeGNU-23.03`, `WRF/4.7.1-DMSM-cpeCray-25.03`) **ไม่ได้อ่านสด** ตอนนี้ CPE default คือ 26.03 แล้ว module ที่ build ด้วย toolchain 23.03 / 23.09 / 25.03 อาจยังอยู่หรือถูกซ่อน ให้เช็คก่อนเขียน script ทุกครั้ง [ของเรา / ours]
  verify: `module -t avail <name>` · `module spider <name>/<ver>`
- compute / GPU / memory node ไม่มี internet ทุกอย่างที่ต้องดาวน์โหลด (source code, database, container image) ต้องโหลดก่อน submit บน frontend (ไม่เกิน 5 นาที) หรือบน transfer node `transfer.lanta.nstda.or.th` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- frontend อนุญาตให้ compile และดาวน์โหลด package ได้ แต่ห้ามรันโปรแกรมคำนวณ, post-processing หนัก หรือโปรแกรมที่ไม่อยู่ในรายการที่นโยบายอนุญาต (SKILL.md "LANTA's usage rules") build ที่ใช้เวลานาน (WRF ~1 ชั่วโมง) ให้ส่งเป็น job `compute-limited` และ `make -j` ไม่เกิน 8 บน frontend [ของเรา / ours]

---

## Bioinformatics (p.259883096)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259883096 · แก้ล่าสุด / modified 2023-02-19 · อ่าน / read 2026-12-15

หน้าสารบัญเปล่า ๆ ลิงก์ไปยังหน้าย่อย 10 หน้า: BLAST+, BWA, Bowtie, BEAST, MAFFT, minimap, MrBayes, RAxML-NG, Trinity, InterProScan (หัวข้อถัดไปในไฟล์นี้) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

ลักษณะร่วมของทุกหน้าในหมวดนี้: module ส่วนใหญ่ build ด้วย `cpeGNU-23.03`; script ขึ้นต้นด้วย `module restore` (คืนชุด default) แล้ว `module load`; ใช้ `-N 1` (งานส่วนใหญ่เป็น multithread ใน node เดียว) และส่งจำนวน thread ผ่าน `$SLURM_CPUS_PER_TASK`; ทุกหน้าใช้ `-p compute` หรือ `-p memory` (หรือ `-p gpu`) **[เสียเงิน / PAID]** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## BLAST+ (p.322338817)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/322338817 · แก้ล่าสุด / modified 2023-09-11 · อ่าน / read 2026-12-15

- module: `BLAST+/2.14.0-cpeGNU-23.03` (version 2.14.0) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail BLAST+`
- ฐานข้อมูล NCBI `nt` และ `nr` มีให้แล้วผ่าน module `BLASTDB` (`module load BLASTDB` แล้วใช้ `-db nr` / `-db nt` ได้เลย ไม่ต้องโหลดเอง) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail BLASTDB` · `module show BLASTDB` (ดูว่าตั้ง `BLASTDB` ชี้ไปที่ไหน)
- รูป job script ตามหน้าคู่มือ: `#SBATCH -p compute` **[เสียเงิน / PAID]**, `-N 1 -c 16` ("-N 1 must be 1", `-c` เลือก 4/8/16/32/64), `-t 24:00:00`, `-A <project>`, แล้ว
  ```bash
  module restore
  module load BLAST+
  module load BLASTDB
  blastp -num_threads $SLURM_CPUS_PER_TASK -db nr -query input_blastp
  ```
  [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ฉบับฟรี: `#SBATCH -p compute-limited` และ `-t` ไม่เกิน `1-00:00:00` ส่งด้วย `free-sbatch`; ระบุ version เต็ม `module load BLAST+/2.14.0-cpeGNU-23.03` แทนชื่อเปล่า [ของเรา / ours]
- gotcha: หน้าคู่มือพิมพ์ผิดเป็น `module resotre` ให้ใช้ `module restore`; BLAST กับ `nr` ใช้ RAM เยอะ ถ้าโดน OOM ใน `compute-limited` (RAM ต่อ core จำกัดที่ 1900 MB) ให้ขอ core มากขึ้นหรือใช้ `memory-limited` [ของเรา / ours]
  verify: `scontrol show partition compute-limited -o` (ดู `DefMemPerCPU` / `MaxMemPerCPU`)

## RAxML-NG (p.322371594)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/322371594 · แก้ล่าสุด / modified 2024-01-10 · อ่าน / read 2026-12-15

- module: `RAxML-NG/1.2.0-cpeGNU-23.03` มีสองโปรแกรม: `raxml-ng` (OpenMP) และ `raxml-ng-mpi` (OpenMP+MPI) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail RAxML-NG`
- OpenMP ใน node เดียว: `-p compute` **[เสียเงิน / PAID]** `-N 1 -c 128` แล้ว
  `raxml-ng --all --msa aligned.fasta --prefix output_prefix --model LG+G8+F --bs-trees 200 --thread $SLURM_CPUS_PER_TASK` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- OpenMP+MPI: 1 node `-N 1 -n 8 -c 16` (8 rank × 16 thread) หรือ 2 node `-N 2 -n 16 -c 16` แล้วรันด้วย `srun raxml-ng-mpi ...` ตัวเลือกเดียวกัน (`-p compute` **[เสียเงิน / PAID]**) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ฉบับฟรี: `-p compute-limited` (สูงสุด 4 node, 1 วัน) ส่งด้วย `free-sbatch`; bootstrap 200 ต้นอาจเกิน 1 วันกับชุดข้อมูลใหญ่ ให้ใช้ checkpoint ของ RAxML-NG (รันซ้ำด้วย `--prefix` เดิมเพื่อทำต่อ) [ของเรา / ours]
- gotcha: ใน MPI ต้องเรียกผ่าน `srun` ไม่ใช่ `mpirun` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## BWA (p.322568208)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/322568208 · แก้ล่าสุด / modified 2026-01-13 · อ่าน / read 2026-12-15

- module: `BWA/0.7.17-cpeGNU-23.03` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail BWA`
- สองขั้น: index (`-N 1 -c 16`, `bwa index ref.fasta`) แล้ว align (`-N 1 -c 32`, `bwa mem -t $SLURM_CPUS_PER_TASK ref.fasta read1.fastq read2.fastq > aln-pe.sam`); ทั้งสอง script ใช้ `-p compute` **[เสียเงิน / PAID]** `-t 24:00:00` และขึ้นต้นด้วย `module restore` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ฉบับฟรี: `-p compute-limited` ส่งด้วย `free-sbatch` [ของเรา / ours]
- gotcha: `bwa index` ใช้ thread เดียวเป็นหลัก ขอ `-c` เยอะไปก็ไม่เร็วขึ้น (แต่ RAM ผูกกับจำนวน core ที่ 1900 MB/core บน compute) ไฟล์ SAM ใหญ่มาก เขียนลง `/scratch/<project-dir>/<F>` แทน home (home มี quota 100 GB) [ของเรา / ours]
  verify: `myquota`

## minimap (p.322600965)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/322600965 · แก้ล่าสุด / modified 2023-09-11 · อ่าน / read 2026-12-15

- module: `minimap2/2.26-cpeGNU-23.03` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail minimap2`
- index: `-N 1 -c 16`, `minimap2 -t $SLURM_CPUS_PER_TASK -d ref.mni ref.fasta`; align: `-N 1 -c 128`, `minimap2 -t $SLURM_CPUS_PER_TASK -a ref.mni read.fastq > aligned.sam`; ทั้งคู่ `-p compute` **[เสียเงิน / PAID]** `-t 24:00:00` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ฉบับฟรี: `-p compute-limited` ผ่าน `free-sbatch` [ของเรา / ours]

## Bowtie (p.322732034)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/322732034 · แก้ล่าสุด / modified 2023-09-11 · อ่าน / read 2026-12-15

- module: `Bowtie/1.3.1-cpeGNU-23.03` และ `Bowtie2/2.5.1-cpeGNU-23.03` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail Bowtie` · `module -t avail Bowtie2`
- ตัวอย่างใช้ Bowtie2: index `-N 1 -c 16`, `bowtie2-build --threads $SLURM_CPUS_PER_TASK -f ref.fasta index_ndx`; align `-N 1 -c 128`, `bowtie2 --threads $SLURM_CPUS_PER_TASK -x index_ndx -1 read1.fastq -2 read2.fastq -S aligned.sam`; `-p compute` **[เสียเงิน / PAID]** `-t 24:00:00` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ฉบับฟรี: `-p compute-limited` ผ่าน `free-sbatch` [ของเรา / ours]

## MrBayes (p.322994177)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/322994177 · แก้ล่าสุด / modified 2023-09-13 · อ่าน / read 2026-12-15

- module: `MrBayes/3.2.7-cpeGNU-23.03` (รุ่น parallel / MPI) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail MrBayes`
- script: `-p memory` **[เสียเงิน / PAID]** (memory node คิด 4 SHr ต่อ node-hour), `-N 1`, `--ntasks-per-node=8` (ค่าสูงสุดที่มีประโยชน์ = จำนวน runs × จำนวน chains ใน input), `-t 24:00:00`, แล้ว `srun mb < input > output` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ฉบับฟรี: ถ้า RAM พอ ใช้ `-p compute-limited`; ถ้าต้องการ RAM มาก ใช้ `-p memory-limited` (2 วัน, 2 node) ทั้งคู่ผ่าน `free-sbatch` [ของเรา / ours]
  verify: `scontrol show partition memory-limited -o`

## BEAST (p.323354625)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/323354625 · แก้ล่าสุด / modified 2023-09-13 · อ่าน / read 2026-12-15

- module: `Beast/2.7.5-cpeGNU-23.03` (BEAST 2) แนะนำให้อ่าน option ที่ https://www.beast2.org/2021/03/31/command-line-options.html [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail Beast`
- script แบบ CPU ในหน้าคู่มือเขียน `#SBATCH -p gpu` แต่ comment บรรทัดเดียวกันบอก "compute or memory" **นี่คือหน้าเขียนผิด**: รัน CPU บน `gpu` เสีย SHr ตามอัตรา GPU node โดยไม่ได้ใช้ GPU **[เสียเงิน / PAID]**; ฉบับฟรีของงาน CPU คือ `-p compute-limited` [ของเรา / ours]
  - คำสั่ง: `beast -threads $SLURM_CPUS_PER_TASK input.xml` (`--cpus-per-task=16`, `-t 24:00:00`, shebang `#!/bin/bash -l`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- script แบบ GPU: `-p gpu` **[เสียเงิน / PAID]** `--cpus-per-task=16 --gpus=1` แล้ว `beast -beagle_gpu -beagle_order 1 -threads $SLURM_CPUS_PER_TASK input.xml` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  ฉบับฟรี: `-p gpu-limited` (A100-SXM4-40GB, 4 ใบต่อ node) ผ่าน `free-sbatch` [อ่านสดแล้ว / read live]
  verify: `scontrol show partition gpu-limited -o` · inside a job: `nvidia-smi`

## MAFFT (p.323584001)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/323584001 · แก้ล่าสุด / modified 2023-09-14 · อ่าน / read 2026-12-15

- module: `MAFFT/7.505-cpeGNU-23.03-with-extensions` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail MAFFT`
- มีโฟลเดอร์ `/project/common/MAFFT` อยู่จริง (เนื้อในยังไม่ได้อ่าน) [อ่านสดแล้ว / read live]
  verify: `ls /project/common/MAFFT`
- multithread 1 node: `-p compute` **[เสียเงิน / PAID]** `-N 1 -c 16` (`-c` 16/32/64/128), `-t 02:00:00`, แล้ว
  `mafft --thread $SLURM_CPUS_PER_TASK --threadtb 16 --threadit 16 input.fasta > aligned.fasta` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `--large`: เก็บข้อมูลลงไฟล์ชั่วคราวแทน RAM ช่วยเรื่อง out of memory แต่ช้าลง ไฟล์ชั่วคราวไปที่ `$HOME/maffttmp/` โดย default ถ้าใหญ่จะเจอ "disk quota exceeded" ให้ตั้ง `MAFFT_TMPDIR` ไปที่ project หรือ scratch เช่น
  `mkdir -p /scratch/<project-dir>/$USER/$SLURM_JOB_ID; export MAFFT_TMPDIR=/scratch/<project-dir>/$USER/$SLURM_JOB_ID` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  (home quota 100 GB [อ่านสดแล้ว / read live]; verify: `myquota`)
- MPI หลาย node: `-p memory` **[เสียเงิน / PAID]** `-N 2 --ntasks-per-node=1 -c 128`, ตั้ง `export MAFFT_MPIRUN="srun"`, `export MAFFT_N_THREADS_PER_PROCESS="128"` แล้ว `mafft --mpi --large --thread $SLURM_CPUS_PER_TASK input.fasta > aligned.fasta` (รายละเอียด https://mafft.cbrc.jp/alignment/software/mpi.html) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ฉบับฟรี: 1 node `-p compute-limited`; MPI 2 node `-p memory-limited` (เพดาน 2 node พอดี) ผ่าน `free-sbatch` [ของเรา / ours]

## Trinity (p.323977217)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/323977217 · แก้ล่าสุด / modified 2024-06-10 · อ่าน / read 2026-12-15

- LANTA **ไม่ได้ติดตั้ง Trinity** แนะนำให้ใช้ Singularity image ของ Trinity เอง: archive ที่ https://data.broadinstitute.org/Trinity/TRINITY_SINGULARITY/ เช่น `wget https://data.broadinstitute.org/Trinity/TRINITY_SINGULARITY/trinityrnaseq.v2.15.1.simg` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ไฟล์ image ใหญ่ ให้ `wget` บน transfer node (`transfer.lanta.nstda.or.th`) ไม่ใช่ frontend ถ้าคาดว่าเกิน 5 นาที และเก็บไว้ใน project / scratch ไม่ใช่ home [ของเรา / ours]
- container: `module load Apptainer/1.1.6` (version เดียวที่มี) [อ่านสดแล้ว / read live]
  verify: `module -t avail Apptainer`
- script ในหน้า: `-p compute` **[เสียเงิน / PAID]** `-N 1 -c 128 --mem=250G -t 02:00:00` และ `-A` เป็นชื่อ account ของ admin ให้เปลี่ยนเป็น `-A <project>`; คำสั่ง:
  ```bash
  module load Apptainer/1.1.6
  singularity exec -B $PWD:$PWD trinityrnaseq.v2.15.1.simg Trinity \
      --seqType fq --SS_lib_type RF \
      --left data/reads_1.fq.gz --right data/reads_2.fq.gz \
      --max_memory 200G --CPU $SLURM_CPUS_PER_TASK --output trinity_out_dir
  ```
  [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- gotcha: compute node กำหนด `MaxMemPerCPU` 1900 MB [อ่านสดแล้ว / read live]; 128 × 1900 MB ≈ 237 GiB น้อยกว่า `--mem=250G` ที่หน้าขอ job อาจถูกปฏิเสธหรือถูกปรับ ฉบับฟรีที่ปลอดภัยกว่าคือ `-p memory-limited` (หรือบน `compute-limited` ลด `--mem` และ `--max_memory` ให้ต่ำกว่า ~230G) [ของเรา / ours]
  verify: `scontrol show partition compute-limited -o` · `scontrol show partition memory-limited -o`
- `-B $PWD:$PWD` bind โฟลเดอร์ปัจจุบันเข้า container ข้อมูลที่อยู่นอกโฟลเดอร์นี้ต้อง bind เพิ่ม (ดู [`containers.md`](containers.md)) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## InterProScan (p.1002373121)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1002373121 · แก้ล่าสุด / modified 2025-09-17 · อ่าน / read 2026-12-15

- module: `InterProScan/5.75-106.0` (เอกสาร https://interproscan-docs.readthedocs.io/en/v5/index.html) module ตั้ง `$INTERPRODB` ให้ชี้ไปที่ฐานข้อมูล lookup [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail InterProScan` · `module show InterProScan/5.75-106.0`
- ทั้งสองแบบใช้ `module load use-local-tmp` เพื่อตั้ง `$TMPDIR` บน NVMe ของ node; module นี้โหลดได้ **เฉพาะใน job** (บน frontend จะ error) [อ่านสดแล้ว / read live]
- แบบ standalone ไม่ใช้ Lookup Match Service: `-p compute` **[เสียเงิน / PAID]** `-N 1 -c 16 -t 1:00:00` แล้ว
  `interproscan.sh -i test_all_appl.fasta -o test-output -f tsv -dp -cpu $SLURM_CPUS_PER_TASK -T $TMPDIR` (`-dp` = ปิด lookup service) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- แบบมี Lookup Match Service (ตั้ง server ภายใน job เอง): `-c 16 -t 10:00:00`; แบ่ง core `DB_CPU=4` ให้ server, `SCAN_CPU=$((SLURM_CPUS_PER_TASK - DB_CPU))` ให้การสแกน; ขั้นตอน
  1. `cd $INTERPRODB`, `export OMP_NUM_THREADS=$DB_CPU`
  2. `java -Xmx12000m -jar server-5.75-106.0-jetty-console.war --headless --port 8880 --tmpDir $TMPDIR &` (server ใช้ 4 core, RAM 12 GB)
  3. `sleep 20` แล้วเช็คด้วย `curl http://localhost:8880/version`
  4. `cd $SLURM_SUBMIT_DIR`, `export OMP_NUM_THREADS=$SCAN_CPU`, `interproscan.sh -i <in>.fasta -o <out> -f tsv -cpu $SCAN_CPU -T $TMPDIR`
  [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- gotcha: port 8880 กำหนดไว้ส่วนกลาง ถ้า port ไม่ว่างให้ย้าย node; ถ้า server ขึ้นช้าให้เพิ่มเวลา `sleep`; หน้าคู่มือบอกว่าส่วนหัว script ("DO NOT edit if you not sure") อย่าแก้ถ้าไม่แน่ใจ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ฉบับฟรี: `-p compute-limited` ผ่าน `free-sbatch` (เพดาน 1 วัน) [ของเรา / ours]

---

## Climate and Weather (p.259883118)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259883118 · แก้ล่าสุด / modified 2023-02-19 · อ่าน / read 2026-12-15

หน้าสารบัญที่มีลิงก์เดียวคือ WRF (หัวข้อถัดไป) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## WRF (p.262144001)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/262144001 · แก้ล่าสุด / modified 2025-07-23 · อ่าน / read 2026-12-15

WRF (Weather Research and Forecasting) ของ NCAR, เว็บทางการ https://www2.mmm.ucar.edu/wrf/users/ หน้าระบุ "Updated: July 2025"

**module ที่มี (ตามหน้า)** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

| module | คืออะไร | สถานะในหน้า |
|---|---|---|
| `WRF/4.7.1-DMSM-cpeCray-25.03` | WRF มาตรฐาน | Default |
| `WRF/4.4.2-DMSM-cpeCray-23.03` | WRF มาตรฐาน | Hidden |
| `WRFchem/4.7.1-DM-cpeCray-25.03` | WRF-Chem + WRF-Chem tools | Default |
| `WRFchem/4.5.2-DM-cpeCray-23.03`, `WRFchem/4.5.1-DM-cpeIntel-23.09` | WRF-Chem | Hidden |
| `WPS/4.6-DM-cpeCray-25.03` | WRF pre-processing system | Default |
| `WPS/4.4-DM-cpeCray-23.03`, `WPS/4.5-DM-cpeIntel-23.09` | WPS | Hidden |

verify: `module -t avail WRF` · `module -t avail WRFchem` · `module -t avail WPS` · `module spider WRF` (module ที่ Hidden เห็นได้ด้วย `module --show_hidden avail WRF`)

- `DM` = MPI อย่างเดียว ให้ใช้ `--cpus-per-task=1` และ `export OMP_NUM_THREADS=1`; `DMSM` = MPI + OpenMP ตั้ง thread ต่อ rank ด้วย `--cpus-per-task=N` และ `OMP_NUM_THREADS=N` แนะนำ N = 2, 4 หรือ 8 [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- เครื่องมือที่มากับ module: WRF-Chem tools (`anthro_emis`, `epa_anthro_emis`, `exo_coldens`, `fire_emis`, `megan_bio_emiss`, `mozbc`, `mozbc_hybridcoord`, `prep_chem_sources_RADM_WRF_FIM_SIMPLE.exe`, `wesely`) และ `convert_emiss.exe`, `joinwrf_serial`, `diffwrf` / `diffwrfpar`; WPS utilities (`avg_tsfc.exe`, `calc_ecmwf_p.exe`, `g1print.exe`, `g2print.exe`, `height_ukmo.exe`, `int2nc.exe`, `mod_levs.exe`, `rd_intermediate.exe`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**1. input**
- ต้องมีข้อมูลอุตุนิยมวิทยาตามเวลา (global model output เช่น NCEP GFS / GDAS) ดาวน์โหลดเองก่อน (บน transfer node ถ้าใหญ่; compute node ไม่มี internet) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `namelist.wps` กำหนด domain และช่วงเวลา (แนะนำ WRF Domain Wizard หรือ GIS4WRF ของ QGIS); `namelist.input` สำหรับ WRF (บทที่ 5 ของ WRF user's guide) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ข้อมูล static (`geog`, `Global_emissions_v3`, EDGAR, `rangs`, `shapefile`) มีให้ที่ `/project/common/WPS_Static/` เช่นตั้ง `geo_data_path = '/project/common/WPS_Static/geog'` ใน `namelist.wps` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; โฟลเดอร์ `/project/common/WPS_Static` และ `/project/common/WRF` มีอยู่จริง [อ่านสดแล้ว / read live]
  verify: `ls /project/common/WPS_Static` · `ls /project/common/WRF`
- ตัวอย่างครบชุดสองชุด: `cp /project/common/WRF/Example1/* .` (WRF) หรือ `cp /project/common/WRF/Example2/* .` (WRF-Chem) แล้วทำตาม README ในนั้น (ไม่ต้องใช้โฟลเดอร์ `Data`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `ls /project/common/WRF/Example1 /project/common/WRF/Example2`

**2. คำสั่งช่วยของ module** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- WRF / WRFchem: `link_emreal` / `unlink_emreal` (link โฟลเดอร์ `WRF/test/em_real` ตอนรัน), `get_emreal` (copy ทั้งโฟลเดอร์ em_real), `copy_wrf` (copy ทั้ง WRF)
- WPS: `link_wps` / `unlink_wps`, `get_wps`, `link_vtable <NAME>` (link `Vtable.<NAME>`), `link_grib` ใช้ได้ตรง ๆ
- ทุกคำสั่งมี `--help` / `-h` หรือ `man <command>` หลังโหลด module

**3. job script (WPS + WRF)** ตามหน้า: `-p compute` **[เสียเงิน / PAID]**, `-N 1 --ntasks-per-node=32 --cpus-per-task=4`, `-t 5-00:00:00`, `-A <project>`:
```bash
module purge
module load WPS/4.6-DM-cpeCray-25.03
module load WRF/4.7.1-DMSM-cpeCray-25.03
export OMP_STACKSIZE="32M"
export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}
ulimit -s unlimited
link_grib /<path-to-met-data>/
link_vtable <Vtable-name>
link_wps
srun -n${SLURM_NTASKS} -c1 ./geogrid.exe
srun -N1 -n1 -c1 ./ungrib.exe
srun -n${SLURM_NTASKS} -c1 ./metgrid.exe
unlink_wps
link_emreal
srun -n${SLURM_NTASKS} -c1 ./real.exe
srun -n${SLURM_NTASKS} -c${SLURM_CPUS_PER_TASK} ./wrf.exe
unlink_emreal
```
ต้องมี `namelist.wps` และ `namelist.input` ในโฟลเดอร์ที่ submit; จะรัน WPS กับ WRF แยกกันก็ตัดส่วนที่ไม่ใช้ออก; submit ด้วย `sbatch submitWRF.sh` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

- ฉบับฟรี: `-p compute-limited` และ `-t` ไม่เกิน `1-00:00:00` ผ่าน `free-sbatch`; การจำลองที่ยาวกว่า 1 วันให้ตั้ง `restart = .true.` / `restart_interval` ใน `namelist.input` แล้วส่งต่อเป็นช่วง ๆ (หรือ `-p compute` **[เสียเงิน / PAID]** ตัวเต็ม 5 วันเมื่อผู้อนุมัติ OK) [ของเรา / ours]
  verify: `scontrol show partition compute-limited -o`
- gotcha (hybrid ค้างตอนเริ่ม): physics/dynamics บางตัวและ WRF-Chem ไม่รองรับ DM+SM ให้ใช้ `--cpus-per-task=1` + `OMP_NUM_THREADS=1`, เพิ่ม task เช่น `--ntasks-per-node=128` และระบุจำนวน task ต่อโปรแกรมเอง เช่น `srun -n16 ./real.exe`, `srun -n128 ./wrf.exe` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- gotcha (`-c1`): หน้าคู่มือบอกว่าตั้งแต่ Slurm อัปเกรดเป็น 24.05 (3 พ.ค. 2025) ค่า `--cpus-per-task` ใน `#SBATCH` ถูกส่งต่อให้ `srun` ด้วย จึงต้องใส่ `-c1` ในทุกขั้นที่เป็น MPI ล้วนใน hybrid job (และกลับกัน) ไม่งั้นเจอ `srun: error: Unable to create step for job xxxxxx: More processors requested than permitted` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  **[หน้าเก่า / OUTDATED]** เลข version: ตอนนี้ Slurm เป็น 25.05.4 แล้ว [อ่านสดแล้ว / read live]; พฤติกรรมเรื่อง `-c1` ยังควรถือไว้ [ของเรา / ours]
  verify: `sinfo --version`

**5. post-processing**
- NCL, NCO, CDO, Ncview, ecCodes, netcdf4-python, wrf-python, pyngl, pynio, cartopy อยู่ใน conda env `netcdf-py39` ของ `Mamba/23.11.0-0` (หน้าบอกว่าเดิมอยู่ใน Miniconda3) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; env `netcdf-py39` มีอยู่จริงทั้งใน `Mamba/23.11.0-0` และ `Miniforge3/25.3.0-3`, module Miniconda ไม่มีแล้ว [อ่านสดแล้ว / read live]
  verify: `module -t avail Mamba` · `module -t avail Miniforge3`
- วิธีใช้ NCL ตามหน้า:
  ```bash
  module load Mamba/23.11.0-0
  conda activate netcdf-py39
  export NCARG_ROOT=${CONDA_PREFIX}
  export NCARG_RANGS=/project/common/WPS_Static/rangs
  export NCARG_SHAPEFILE=/project/common/WPS_Static/shapefile   # ถ้าใช้
  ```
  แล้ว `ncl xxx` หรือ `python xxx` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `ls /project/common/WPS_Static/rangs /project/common/WPS_Static/shapefile`
- หน้าเสนอให้ใส่ `export PATH=${PATH}:/project/common/WRF/.extra/bin` ใน `~/.bashrc` เพื่อใช้ `ncdump`, `ncview`, `ncks`, `ncrcat`, `cdo` โดยไม่ต้องโหลด module [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; skill นี้ไม่แก้ `~/.bashrc` ของนักวิจัยเอง ให้ใส่บรรทัดนี้ใน job script แทน (คู่มือส่วน module เองก็เตือนเรื่อง path ใน `~/.bashrc`) [ของเรา / ours]
  verify: `ls /project/common/WRF/.extra/bin`
- หน้าขอให้ "abstain from doing heavy post-processing tasks" บน frontend [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; ตามนโยบาย frontend การรัน `ncl`, `python`, `cdo` บน frontend ไม่อยู่ในรายการที่อนุญาต ให้ทำใน job (`compute-limited`) หรือ `sinteract -A <project> -p compute-limited ...` [ของเรา / ours]

**6. หัวข้อขั้นสูง:** หน้าย่อย "Install your own" ห้าหน้า (หัวข้อถัดไป) และโฟลเดอร์ "(Archived, 2025) Install WRFs using cpeIntel-23.09" (Confluence folder id 904986626 ไม่ใช่หน้า) ซึ่งเก็บสูตรเก่าห้าหน้า ดูท้ายส่วน WRF [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## Install your own WRF (DM+SM) (p.905117697)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/905117697 · แก้ล่าสุด / modified 2025-08-05 · อ่าน / read 2026-12-15

สูตร build WRF แบบ MPI + OpenMP ด้วย Intel oneAPI ผ่าน Cray wrapper ("Updated: August 2025") [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

1. **module + ตัวแปร** (วางใน terminal ไม่ใส่ `~/.bashrc`):
   `module purge`; `cpeIntel/25.03`, `cray-hdf5-parallel/1.14.3.5`, `cray-netcdf-hdf5parallel/4.9.0.17`, `cray-parallel-netcdf/1.12.3.17`, `libpng/1.6.49-cpeIntel-25.03`, `JasPer/1.900.1-cpeIntel-25.03`, `flex/2.6.4`, `ADIOS2/2.10.2-cpeIntel-25.03` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
   verify: `module -t avail cpeIntel` · `module -t avail cray-hdf5-parallel` · `module -t avail cray-netcdf-hdf5parallel` · `module -t avail cray-parallel-netcdf` · `module -t avail libpng` · `module -t avail JasPer` · `module -t avail ADIOS2`
   ตัวแปร: `WRF_EM_CORE=1`, `WRF_NMM_CORE=0`, `WRF_DA_CORE=0`, `WRF_CHEM=0`, `NETCDF=NETCDFPAR=${CRAY_NETCDF_HDF5PARALLEL_PREFIX}`, `PNETCDF=${CRAY_PARALLEL_NETCDF_PREFIX}`, `HDF5=${CRAY_HDF5_PARALLEL_PREFIX}`, `JASPERINC/JASPERLIB=${EBROOTJASPER}/include|lib` (ถ้าต้องการ GRIB2), `ADIOS2=${EBROOTADIOS2}`, `WRFIO_NCD_LARGE_FILE_SUPPORT=1`, `PNETCDF_QUILT=1`; ข้อผิดพลาดที่พบบ่อยคือเว้นวรรครอบ `=` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
2. `export DIR=$(pwd)` ในโฟลเดอร์ที่จะติดตั้ง (ใช้ `/project/<project-dir>/<F>` ไม่ใช่ home ที่มี 100 GB) [ของเรา / ours]
3. source: `wget https://github.com/wrf-model/WRF/releases/download/v4.7.1/v4.7.1.tar.gz`, `tar xzf`, `mv WRFV4.7.1 WRF` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
4. (ไม่บังคับ) GRIB2 output: แก้ `$I_really_want_to_output_grib2_from_WRF` เป็น `"TRUE"` ใน `WRF/arch/Config.pl` (หรือ `Config_new.pl`) ต้องตั้ง `JASPERINC/JASPERLIB` แล้ว [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
5. configure: เปลี่ยน compiler ในส่วน "oneAPI LLVM" ของ `arch/configure.defaults` เป็น Cray wrapper
   ```bash
   sed -i 's/ifx/ftn/g' ${DIR}/WRF/arch/configure.defaults
   sed -i 's/mpif90 -f90=\$(SFC)/ftn/g' ${DIR}/WRF/arch/configure.defaults
   sed -i 's/icx/cc/g' ${DIR}/WRF/arch/configure.defaults
   sed -i 's/mpicc -cc=\$(SCC)/cc/g' ${DIR}/WRF/arch/configure.defaults
   ```
   แล้ว `cd ${DIR}/WRF; ./configure` เลือก **79** ("(dm+sm) INTEL (ftn/cc) : oneAPI LLVM") แล้ว **1** (basic nesting); WRF ก่อน 4.5.2 อาจต้องเติม `-Wno-implicit-function-declaration -Wno-implicit-int` ให้ `cc` ทุกตัว [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
6. compile: `./compile em_real 2>&1 | tee compile.wrf.log` ใช้เวลาราว 1 ชั่วโมง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
   - `./configure` ถามแบบ interactive ทำบน frontend ได้; แต่ `./compile` นาน 1 ชั่วโมง ให้ส่งเป็น job `compute-limited` (`-c 8`, โหลด module ชุดเดียวกัน แล้ว `./compile -j 8 em_real`) ผ่าน `free-sbatch` แทนการรันค้างบน frontend [ของเรา / ours]
7. job script ตัวอย่าง: `-p compute` **[เสียเงิน / PAID]** `--ntasks-per-node=32 --cpus-per-task=4 -t 5-00:00:00`, โหลด module ชุดเดียวกับตอน build (ไม่ต้อง `flex`), `OMP_STACKSIZE="32M"`, `OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}`, `ulimit -s unlimited`, `srun -n16 -c1 ./real.exe`, `srun -n${SLURM_NTASKS} -c${SLURM_CPUS_PER_TASK} ./wrf.exe` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
   - ฉบับฟรี: `-p compute-limited`, `-t` ≤ `1-00:00:00`, restart run ตามหัวข้อ WRF [ของเรา / ours]
   - gotcha `-c1` และ hybrid ค้าง: เหมือนหัวข้อ WRF (หน้าอ้าง Slurm 24.05 **[หน้าเก่า / OUTDATED]** ปัจจุบัน 25.05.4 [อ่านสดแล้ว / read live]; verify: `sinfo --version`)

## Install your own WPS (p.905216001)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/905216001 · แก้ล่าสุด / modified 2025-08-05 · อ่าน / read 2026-12-15

- ต้อง build WRF ก่อน (major version เดียวกันดีที่สุด) และตั้ง `export WRF_DIR=../WRF` ชี้ไปที่ WRF ของเรา [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- module: เหมือน WRF (DM+SM) แต่ไม่มี `flex` และ `ADIOS2` (`cpeIntel/25.03`, `cray-hdf5-parallel/1.14.3.5`, `cray-netcdf-hdf5parallel/4.9.0.17`, `cray-parallel-netcdf/1.12.3.17`, `libpng/1.6.49-cpeIntel-25.03`, `JasPer/1.900.1-cpeIntel-25.03`) ตัวแปร `NETCDF`, `NETCDFPAR`, `PNETCDF`, `HDF5`, `JASPERINC/LIB` เหมือนกัน [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail cpeIntel` · `module -t avail JasPer`
- source: `wget https://github.com/wrf-model/WPS/archive/refs/tags/v4.6.0.tar.gz`, `tar xzf v4.6.0.tar.gz`, `mv WPS-4.6.0 WPS` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- แก้ `ungrib/src/rd_grib2.F` บรรทัด ~77: `real :: glevel1, glevel2` → `integer :: glevel1, glevel2` (ปัญหา subsoil level, อ้าง WPS PR #275) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `./configure` เลือก **19** ("Linux x86_64, Intel oneAPI compilers (dmpar)") แล้วแก้ `configure.wps`: เติม `-L$(EBROOTLIBPNG)/lib` ระหว่าง `-ljasper` กับ `-lpng` ใน `COMPRESSION_LIBS`; `SFC = ftn`, `SCC = cc`, `DM_FC = ftn`, `DM_CC = cc`; ถ้า WRF build แบบ sm+dm ให้เติม `-qopenmp` ที่ `WRF_LIB` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `./compile 2>&1 | tee compile.wps.log` แล้วเช็ค: `ls ./*.exe` (geogrid, metgrid, ungrib), `ls ./util/*.exe` (avg_tsfc ... rd_intermediate), `ls ./util/*.ncl` (gfs, plotfmt, plotfmt_nc, plotgrids) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- job script: `-p compute` **[เสียเงิน / PAID]** `--ntasks-per-node=16 -t 5-00:00:00`, `OMP_NUM_THREADS=1`, `ulimit -s unlimited`, `srun -n16 ./geogrid.exe`, `srun -N1 -n1 ./ungrib.exe`, `srun -n16 ./metgrid.exe` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  ฉบับฟรี: `-p compute-limited`, `-t` ≤ `1-00:00:00` ผ่าน `free-sbatch` [ของเรา / ours]

## Install your own WRF-Chem (p.920813569)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/920813569 · แก้ล่าสุด / modified 2025-08-18 · อ่าน / read 2026-12-15

ต่างจาก WRF (DM+SM) ตรงนี้ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- module ชุดเดียวกับ WRF (DM+SM) รวม `flex/2.6.4` และ `ADIOS2/2.10.2-cpeIntel-25.03`; ตัวแปรเพิ่ม: `WRF_CHEM=1`, `WRF_KPP=1`, `FLEX=flex`, `FLEX_LIB_DIR=${EBROOTFLEX}/lib`, `YACC='/usr/bin/yacc -d'`
  verify: `module -t avail flex` · `module -t avail ADIOS2`
- source WRF 4.7.1 เหมือนกัน; ตัวเลือก chemistry บางตัวอาจไม่เข้ากับ WRF รุ่นล่าสุด อาจต้องใช้รุ่นเก่า (WRF 3.X ต้องเพิ่มโฟลเดอร์ `chem` เอง)
- configure: `sed` สี่บรรทัดเดียวกับ WRF (DM+SM) แล้ว `./configure` เลือก **78** ("(dmpar) INTEL (ftn/cc) : oneAPI LLVM") แล้ว **1**; จากนั้นแก้ `configure.wrf` เติม `-fp-speculation=safe` ไว้หน้า `FCBASEOPTS_NO_G`
- เฉพาะ 4.7.X ที่เปิด KPP: แก้บรรทัด 121 ของ `WRF/chem/KPP/compile_wkc` จาก `$WKC_HOME/util/wkc/tuv_kpp FIRST ../../inc/` เป็น `... FIRST ../../../../inc/` (อ้าง WRF issue 2273)
- เฉพาะบางรุ่น: 3.6.1 / 3.8.1 / 3.9.1.1 copy `share/landread.c.dist` ทับ `share/landread.c`; 3.6.1 / 3.8.1 ลบ `-ll` ใน `-lfl -ll -o kpp` ของ `chem/KPP/kpp/kpp-2.1/src/Makefile`; 3.6.1 เปลี่ยนโฟลเดอร์ KPP เป็นของรุ่นใหม่ ใช้ cpeGNU (configure 34 แล้ว 1) เปลี่ยน compiler เป็น `cc`/`ftn` และเติม `-fallow-argument-mismatch -fallow-invalid-boz`
- compile: `./compile em_real 2>&1 | tee compile.wrfchem.log` (~1 ชั่วโมง; ทำเป็น job `compute-limited` ตามหัวข้อ WRF (DM+SM) [ของเรา / ours])
- job script: `-p compute` **[เสียเงิน / PAID]** `--ntasks-per-node=128 -t 5-00:00:00`, `OMP_NUM_THREADS=1` (WRF-Chem ใช้ DM อย่างเดียว), `srun -n16 ./real.exe`, `srun ./wrf.exe`; ฉบับฟรี `-p compute-limited` `-t` ≤ 1 วัน + restart [ของเรา / ours]
- (ไม่บังคับ) `./compile emi_conv` ได้ `convert_emiss.exe`; บางรุ่น segfault ตอนรัน หน้าคู่มือแนะนำของ WRF 3.6.1 และ >4.5.X

## Install your own WRFDA (p.920813594)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/920813594 · แก้ล่าสุด / modified 2025-08-18 · อ่าน / read 2026-12-15

[จากคู่มือ ยังไม่ได้ลอง / guide, untried] ทั้งหัวข้อ เว้นแต่ระบุ
- module: เหมือน WPS (ไม่มี `flex`/`ADIOS2`) และ **`unset ADIOS2`** เพราะ ADIOS2 ยังเข้ากับ WRFDA 4dvar ได้ไม่ดี; ตัวแปร `WRF_EM_CORE=1`, `WRF_NMM_CORE=0`, `WRF_CHEM=0` และชุด NETCDF/HDF5/JASPER เหมือน WRF
  verify: `module -t avail cpeIntel` · `module -t avail cray-netcdf-hdf5parallel`
- source: หน้าเขียน "example for WRF 4.5.1" แต่คำสั่งจริงโหลด v4.7.1 (`wget .../v4.7.1/v4.7.1.tar.gz`, `mv WRFV4.7.1 WRF`) ให้ยึดคำสั่ง; `sed` สี่บรรทัดใน `arch/configure.defaults` เหมือน WRF (DM+SM)
- RTTOV (ไม่บังคับ, ทดสอบแล้วเฉพาะ 4d-var กับ RTTOV 12.1): ดาวน์โหลดจาก https://nwp-saf.eumetsat.int/site/software/rttov/ (ต้องลงทะเบียน) แตกไว้ที่ `${DIR}/RTTOV`; ใน `build/Makefile.local` ตั้ง `FFLAGS_HDF5 = -D_RTTOV_HDF`, `FFLAGS_NETCDF = -D_RTTOV_NETCDF` และให้ `LDFLAGS_*` ว่าง (Cray wrapper เติม flag ให้); สร้างไฟล์ arch `cray-ifx-lanta` (`FC=ftn`, `FC77=ftn`, `CC=cc`, `FFLAGS_ARCH=-fPIC -O2 -fp-model source -static-intel` ...); รัน `./rttov_compile.sh` ตอบ `cray-ifx-lanta`, ว่าง, `y`, `-j 2`, `y` (~10-15 นาที) แล้ว `export RTTOV=${DIR}/RTTOV`
  - gotcha: หน้าบอกให้สร้าง `./arch/cray-ifx-lanta` แต่บรรทัด vi เขียน `cray-ifort-lanta` ชื่อไฟล์ต้องตรงกับที่พิมพ์ตอบ `rttov_compile.sh` [ของเรา / ours]
- WRFPLUS (เฉพาะ 4dvar): `cp -r WRF WRFPLUS; cd WRFPLUS; ./configure wrfplus` เลือก **40** (INTEL (ftn/cc) : oneAPI LLVM) เติม `-fp-speculation=safe` หน้า `FCBASEOPTS_NO_G` ใน `configure.wrf`, `./compile wrfplus 2>&1 | tee compile.wrfplus.log` (~40 นาที), เช็ค `ls ./main/*.exe` มี `wrfplus.exe`, แล้ว `export WRFPLUS_DIR=$(pwd)` (หน้าพิมพ์ผิดเป็น `./confiugre`)
- WRFDA 4dvar: `cp -r WRF WRFDA; cd WRFDA; ./configure 4dvar` เลือก **40** (3dvar: `./configure wrfda` เลือก **50**), เติม `-fp-speculation=safe`; ถ้าใช้ RTTOV แก้ `./compile` ที่บรรทัด `setenv RTTOV_LIB` ลบ `-lhdf5_hl_fortran -lhdf5_hl_f90cstub -lhdf5_f90cstub -lhdf5_hl_cpp`; `./compile all_wrfvar 2>&1 | tee compile.wrfda.log` (~10 นาที)
- เช็คผล: `ls ./var/build/*.exe | wc -l` ต้องได้ 43, มี `./var/obsproc/src/obsproc.exe`, และ `ldd ./var/build/da_wrfvar.exe` ต้องไม่มี `libadios2_*`
- job template: `-p compute` **[เสียเงิน / PAID]** `--ntasks-per-node=128 -t 5-00:00:00`, `OMP_NUM_THREADS=1` (หน้าเว้นคำสั่งรันไว้เป็น `...`); ฉบับฟรี `-p compute-limited` `-t` ≤ 1 วัน [ของเรา / ours]

## Install your own WRF-Chem preprocessing tools (p.920977409)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/920977409 · แก้ล่าสุด / modified 2025-08-18 · อ่าน / read 2026-12-15

**I. WRF-Chem tools** (https://www2.acom.ucar.edu/wrf-chem/wrf-chem-tools-community) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- module: `cpeIntel/25.03`, `cray-hdf5-parallel`, `cray-netcdf-hdf5parallel` (ไม่ระบุ version ตอน build แต่ job ระบุ `1.14.3.5` / `4.9.0.17`); `NETCDF_DIR=${CRAY_NETCDF_HDF5PARALLEL_PREFIX}`, `LD_LIBRARY_PATH=${CRAY_LD_LIBRARY_PATH}:${LD_LIBRARY_PATH}`, `CC=cc`, `FC=ftn`, `FFLAGS='-O2 -fpe0 -ftrapuv -fp-speculation=safe '` (ทางเลือก GNU: `cpeGNU/23.03`, `FC='ftn -fallow-argument-mismatch '`, `FFLAGS='-O2 -ffree-line-length-none '`)
  verify: `module -t avail cpeIntel` · `module -t avail cpeGNU`
- source แจกจาก LANTA เอง: `tar xzf /project/common/WPS_Static/WRFprechem_Oct2023.tar.gz` แล้ว build ทีละเครื่องมือด้วย `csh`: `anthro/src` → `csh make_anthro`; `bio/src` → `csh make_util megan_bio_emiss`; `mozbc/src` → `csh make_mozbc`; `fire/src` → `csh make_fire_emis`; `oxygen/src` → `csh make_util wesely` และ `csh make_util exo_coldens`; แต่ละตัว `ln -s ./src/<tool> .`
  verify: `ls /project/common/WPS_Static/WRFprechem_Oct2023.tar.gz`
- gotcha: mozbc ทางการยังไม่รองรับ hybrid sigma-pressure coordinate ของ WRF V3.9 ขึ้นไป (มี workaround ในกลุ่ม mozbc แต่ให้ระวัง)
- job: `-p memory` **[เสียเงิน / PAID]** `--ntasks-per-node=1 -t 5-00:00:00` แล้วรัน `./megan_bio_emiss < megan_bio_emiss.inp > megan_bio_emiss.log` และแบบเดียวกันกับ `anthro_emis`, `fire_emis`, `wesely`, `exo_coldens` (`mozbc_hybridcoord` ถูก comment ไว้); ตัวอย่างเต็มที่ `/project/common/WRF/Example2/`
- ฉบับฟรี: `-p memory-limited` (2 วัน) หรือ `compute-limited` ถ้า RAM พอ ผ่าน `free-sbatch` [ของเรา / ours]

**II. Prep_Chem_Sources** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- dataset มาตรฐาน (`global_emissions_v3_24aug2015`) อยู่ที่ `/project/common/WPS_Static/Global_emissions_v3`; source: `cp /project/common/WPS_Static/prep_chem_sources_v1.5_24aug2015.tar.gz .` แล้ว `tar -xzf`
  verify: `ls /project/common/WPS_Static/Global_emissions_v3 /project/common/WPS_Static/prep_chem_sources_v1.5_24aug2015.tar.gz`
- module: `cpeGNU/25.03`, `cray-hdf5-parallel/1.14.3.5`, `cray-netcdf-hdf5parallel/4.9.0.17`
  verify: `module -t avail cpeGNU`
- แก้ `PREP-CHEM-SRC-1.5/bin/build/include.mk.gfortran.wrf`: `NETCDF=$(CRAY_NETCDF_HDF5PARALLEL_PREFIX)`, `HDF5=$(CRAY_HDF5_PARALLEL_PREFIX)`, สามตัวท้ายของ `HDF5_LIB` เป็น `-L$(EBROOTZLIB)/lib -lz -ldl`, เติม `-fallow-argument-mismatch` ที่ `F_OPTS`, เติม `-Wno-implicit-function-declaration` ที่ `C_OPTS`; แก้ `src/edgar_emissions.f90` ให้สตริงใน `setor` ยาวเท่ากันทุกตัว (เติมช่องว่าง)
- compile: `cd ./bin/build; make OPT=gfortran.wrf CHEM=RADM_WRF_FIM AER=SIMPLE` (เปลี่ยน CHEM/AER ได้); ทางเลือก Intel: `cpeIntel`, แก้ `include.mk.intel.wrf`, เปลี่ยน `ifort` เป็น `ifx`, comment `use chem1_list` ใน `src/convert_edgar_to_RELACS_REAC.f90`, `OPT=intel.wrf` (ThaiSC ชอบ GNU มากกว่าเพราะขั้นนี้)
- job: `-p memory` **[เสียเงิน / PAID]** `--ntasks-per-node=1`, `./prep_chem_sources_RADM_WRF_FIM_SIMPLE.exe < prep_chem_sources.inp`; ฉบับฟรี `-p memory-limited` ผ่าน `free-sbatch` [ของเรา / ours]

### หน้าใน archive: "(Archived, 2025) Install WRFs using cpeIntel-23.09"

ห้าหน้าต่อไปนี้อยู่ใต้ Confluence folder "(Archived, 2025) Install WRFs using cpeIntel-23.09" (folder id 904986626 เป็น folder ไม่ใช่หน้า) เป็นสูตรรุ่นเก่าที่ build ด้วย `cpeIntel/23.09` (`cray-hdf5-parallel/1.12.2.7`, `cray-netcdf-hdf5parallel/4.9.0.7`, `cray-parallel-netcdf/1.12.3.7`, `libpng/1.6.39-cpeIntel-23.09`, `JasPer/1.900.1-cpeIntel-23.09`, `ADIOS2/2.9.1-cpeIntel-23.09`) และ compiler ตระกูล "INTEL (ftn/icc): Cray XC" ThaiSC เองย้ายไปใช้สูตร `cpeIntel/25.03` แล้ว ให้ใช้หน้าปัจจุบันข้างบนแทน ทั้งห้าหน้าเป็น **[หน้าเก่า / OUTDATED]** [ของเรา / ours]
verify: `module -t avail cpeIntel` (ดูว่า 23.09 ยังมีอยู่หรือไม่ ก่อนตัดสินใจ rebuild ของเก่า)

## Install your own WRF-Chem preprocessing tools-- cpeIntel-23.09 (p.327876632)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/327876632 · แก้ล่าสุด / modified 2025-08-18 · อ่าน / read 2026-12-15

**[หน้าเก่า / OUTDATED]** (archive, "Updated: 18 October 2023") ใช้หน้า [Install your own WRF-Chem preprocessing tools (p.920977409)](#install-your-own-wrf-chem-preprocessing-tools-p920977409) แทน ต่างกันที่: `cpeIntel/23.09` + hdf5 `1.12.2.7` / netcdf `4.9.0.7`; Prep_Chem_Sources ใช้ `cpeGNU/23.03`, `cray-hdf5-parallel/1.12.2.3`, `cray-netcdf-hdf5parallel/4.9.0.3`, `zlib/1.2.13` และดาวน์โหลด source จาก ftp ของ NOAA แทนการ copy จาก `/project/common/WPS_Static` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; job ใช้ `-p memory` **[เสียเงิน / PAID]**

## Install your own WPS -- cpeIntel-23.09 (p.328007681)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/328007681 · แก้ล่าสุด / modified 2025-08-05 · อ่าน / read 2026-12-15

**[หน้าเก่า / OUTDATED]** (archive, "Updated: 18 October 2023") ใช้หน้า [Install your own WPS (p.905216001)](#install-your-own-wps-p905216001) แทน ต่างกันที่: WPS 4.5, `./configure` เลือก 39 ("Cray XC CLE/Linux x86_64, Intel compiler (dmpar)"), เติม `-Wno-implicit-function-declaration -Wno-implicit-int` ให้ `SCC`, ไม่มีขั้นแก้ `rd_grib2.F`, module ชุด 23.09 [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; job ใช้ `-p compute` **[เสียเงิน / PAID]**

## Install your own WRF-Chem -- cpeIntel-23.09 (p.328007707)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/328007707 · แก้ล่าสุด / modified 2025-08-18 · อ่าน / read 2026-12-15

**[หน้าเก่า / OUTDATED]** (archive, "Updated: 18 October 2023") ใช้หน้า [Install your own WRF-Chem (p.920813569)](#install-your-own-wrf-chem-p920813569) แทน ต่างกันที่: WRF 4.5.1, `./configure` เลือก 50 ("(dmpar) INTEL (ftn/icc): Cray XC"), แก้ `configure.wrf` เติม `-Wno-implicit-*` ให้ `DM_CC` และ `-fp-model precise -fp-speculation=safe` หน้า `FCBASEOPTS_NO_G`; มีกล่องพิเศษสำหรับ WRF-Chem > 4.6.1 (`module swap intel intel-oneapi`, ลบ `rm -f configure.wrf` ออกจาก `configure`, เลือก 78, แก้ compiler ใน `configure.wrf` เป็น `ftn`/`cc`); หน้าบอก GRIB2 IO "deprecated in WRF 4.6.X" [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; job ใช้ `-p compute` **[เสียเงิน / PAID]**

## Install your own WRFDA -- cpeIntel-23.09 (p.359759873)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/359759873 · แก้ล่าสุด / modified 2025-08-18 · อ่าน / read 2026-12-15

**[หน้าเก่า / OUTDATED]** (archive, "Updated: 12 January 2024") ใช้หน้า [Install your own WRFDA (p.920813594)](#install-your-own-wrfda-p920813594) แทน ต่างกันที่: WRF 4.5.1 (รองรับ RTTOV ถึง 12.1), ไฟล์ arch ของ RTTOV ชื่อ `cray-ifort-lanta`, configure WRFPLUS และ 4dvar เลือก 26 และเปลี่ยน `icc` เป็น `cc -Wno-implicit-function-declaration -Wno-implicit-int`, WRFPLUS compile ~1 ชั่วโมง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; job ใช้ `-p compute` **[เสียเงิน / PAID]**

## Install your own WRF (DM+SM) -- cpeIntel-23.09 (p.395673601)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/395673601 · แก้ล่าสุด / modified 2025-08-05 · อ่าน / read 2026-12-15

**[หน้าเก่า / OUTDATED]** (archive, "Updated: 03 May 2025") ใช้หน้า [Install your own WRF (DM+SM) (p.905117697)](#install-your-own-wrf-dmsm-p905117697) แทน ต่างกันที่: WRF 4.5.2, `./configure` เลือก 51 ("(dm+sm) INTEL (ftn/icc): Cray XC"), แก้ `configure.wrf`: `OMPCC = -qopenmp` (ลบ `-fpp -auto`), เปลี่ยน `icc` เป็น `cc` (+ `-Wno-implicit-*` ซึ่งตัดได้ตั้งแต่ WRF 4.5.2), `-fp-model precise` หน้า `FCBASEOPTS_NO_G` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; job ใช้ `-p compute` **[เสียเงิน / PAID]** และมีหมายเหตุ Slurm 24.05 เดียวกับหน้าปัจจุบัน (ปัจจุบัน 25.05.4 [อ่านสดแล้ว / read live]; verify: `sinfo --version`)

---

## How-to articles (PREP p.188907525)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/188907525 · แก้ล่าสุด / modified 2021-11-10 · อ่าน / read 2026-12-15

หน้ารวม (index) ของ space `PREP` แสดงบทความ 8 เรื่อง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- Howto Add Google Authenticator: ดู [`access-login.md`](access-login.md)
- วิธีการ download จาก Hugging face: ดู [`gpu-ai.md`](gpu-ai.md) และ SKILL.md §6d
- OpenTOPAS (Interactive, Cray), OpenTOPAS (Batch, Intel), Compile MPAS on LANTA, FindFungi, การติดตั้งโปรแกรม gridss, การติดตั้งโปรแกรม NCL ผ่านทาง Conda: หัวข้อถัดไปในไฟล์นี้

หน้าใน `PREP` อีกสามหน้าในบทนี้ (Install ROOT Cern, Running ANSYS on TARA, Running Jobs by SLURM Interactive (TARA)) ไม่ได้อยู่ในรายการนี้แต่อยู่ใน space เดียวกัน; หน้าใน `PREP` หลายหน้าเขียนสมัยเครื่อง TARA (เครื่องรุ่นก่อน LANTA) ให้ดูว่าหน้าพูดถึงเครื่องไหนก่อนทำตาม [ของเรา / ours]

## OpenTOPAS (Interactive, Cray) on LANTA (PREP p.581173249)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/581173249 · แก้ล่าสุด / modified 2025-06-12 · อ่าน / read 2026-12-15

ติดตั้ง OpenTOPAS (Monte Carlo บน Geant4) แบบมีกราฟิก X11 เพื่อใช้ผ่าน interactive session หน้าบอกเองว่าไม่แนะนำถ้า internet ไม่ดีหรือรันนาน บน HPC ให้ใช้แบบ batch (หัวข้อถัดไป) ขั้นตอนอิง https://opentopas.readthedocs.io/en/latest/getting-started/Debian.html ("Updated: 20 September 2024") [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

1. module (วางใน terminal ไม่ใส่ `~/.bashrc`): `expat/2.5.0`, `X11/20231019-cpeCray-23.03`, `libGLU/9.0.3-cpeCray-23.03`, `HarfBuzz/8.2.2-cpeCray-23.03`, `CMake/3.26.4`; `export CC=cc CXX=CC FC=ftn F77=ftn F90=ftn` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
   verify: `module -t avail X11` · `module -t avail libGLU` · `module -t avail HarfBuzz` · `module -t avail CMake` · `module -t avail expat`
2. Geant4 11.1.3: `wget https://gitlab.cern.ch/geant4/geant4/-/archive/v11.1.3/geant4-v11.1.3.tar.gz` ไว้ใน `$HOME/Applications/GEANT4`; `cmake ../geant4-v11.1.3 -DGEANT4_INSTALL_DATA=OFF -DGEANT4_BUILD_MULTITHREADED=ON -DCMAKE_INSTALL_PREFIX=../geant4-install -DGEANT4_USE_QT=OFF -DGEANT4_USE_OPENGL_X11=ON -DGEANT4_USE_RAYTRACER_X11=ON`, `make -j8 install`, แล้ว `ln -s lib64 lib` ใน `geant4-install` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
3. G4DATA: เพราะ transfer node ต่อ cern.ch ไม่ได้ (ณ ก.ย. 2024) ThaiSC โหลดไว้ให้ที่ `/project/common/G4DATA` ใช้ `cp -r /project/common/G4DATA .` ใน `$HOME/Applications/GEANT4/` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; โฟลเดอร์นี้มีอยู่จริง [อ่านสดแล้ว / read live]
   verify: `ls /project/common/G4DATA` · `du -sh /project/common/G4DATA` (G4DATA ใหญ่หลาย GB เช็คขนาดเทียบ home quota 100 GB ก่อน copy หรือชี้ `TOPAS_G4_DATA_DIR` ไปที่ `/project/common/G4DATA` ตรง ๆ แทนการ copy [ของเรา / ours])
4. OpenTOPAS: `git clone https://github.com/OpenTOPAS/OpenTOPAS.git` ใน `$HOME/Applications/TOPAS`; GDCM 2.6.8 จาก tarball ใน repo (`cmake ../gdcm-2.6.8 -DGDCM_BUILD_SHARED_LIBS=ON -DGDCM_BUILD_DOCBOOK_MANPAGES:BOOL=OFF -DCMAKE_INSTALL_PREFIX=../gdcm-install`, `make -j8 install`; ถ้ามี `$HOME/Applications/GDCM` อยู่แล้วให้เปลี่ยนชื่อก่อน); แล้ว `export Geant4_DIR=.../geant4-install GDCM_DIR=.../gdcm-install`, `cmake ../OpenTOPAS -DCMAKE_INSTALL_PREFIX=../OpenTOPAS-install`, `make -j8 install` (เติม `-DTOPAS_WITH_PTL_GEANT4:BOOL=ON` ถ้าไม่เอากราฟิก) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
   - build เหล่านี้ (`make -j8`) อยู่ในเกณฑ์ที่นโยบาย frontend รับได้ (compile, ไม่เกิน `-j8`) แต่ Geant4 ใช้เวลานาน ถ้าเกินครึ่งชั่วโมงให้ส่งเป็น job `compute-limited` แทน [ของเรา / ours]
5. wrapper script `topas` ใน `$HOME/Applications/shellScripts` ที่โหลด module ชุดเดียวกัน ตั้ง `TOPAS_G4_DATA_DIR`, `LD_LIBRARY_PATH` ไปที่ lib ของ OpenTOPAS และ Geant4 แล้วเรียก `.../OpenTOPAS-install/bin/topas $1`; หน้าให้เพิ่ม `export PATH=~/Applications/shellScripts:$PATH` ใน `~/.bashrc` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; skill นี้ไม่แก้ `~/.bashrc` ให้เอง ให้นักวิจัยตัดสินใจ หรือเรียก wrapper ด้วย path เต็ม [ของเรา / ours]
6. รัน: ตั้ง `b:Ts/UseQt = "False"` (ไม่มี Qt); ขอ session ด้วย `sinteract --X11 -p compute -c 16 -t 06:00:00` **[เสียเงิน / PAID]** แล้ว `topas $HOME/Applications/TOPAS/OpenTOPAS-install/examples/Basic/OneBox.txt` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
   - ฉบับฟรี (นักวิจัยพิมพ์เองในเทอร์มินัลของตัวเองเท่านั้น agent ไม่ใช้ `sinteract`: `slurm-jobs.md` หัวข้อ Interactive session): `sinteract -A <project> -p compute-limited -c 16 -t 01:00:00 -X`; guard `free-sbatch` ไม่ครอบ `sinteract` ต้องเช็ค billing weight ของ partition เองก่อน (SKILL.md "Before every command"), session คิดเวลาตลอดที่เปิดอยู่ ปิดด้วย `exit` ทันทีที่เสร็จ [ของเรา / ours]
   - `sinteract` ตัวปัจจุบัน (v0.10.0) จัดการ `-X` เอง (เติม `--x11`) และส่ง argument อื่นทั้งหมดต่อให้ `srun` [อ่านสดแล้ว / read live]; รูป `--X11` ที่หน้าเขียนจึงอาจถูกส่งต่อให้ `srun` ซึ่งไม่รู้จัก ให้ใช้ `-X` [ของเรา / ours]
     verify: `sinteract --help`
   - X11: MobaXterm รองรับเอง; Linux/macOS ใช้ `ssh -Y` (macOS ต้องมี XQuartz, Windows terminal อื่นต้องมี X server เช่น Xming); หน้าแนะนำแก้ `ForwardX11Trusted` ใน `/etc/ssh/ssh_config` บนเครื่องเรา [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; การแก้ config ssh บนเครื่องนักวิจัยเป็นการตัดสินใจของนักวิจัยเอง agent ไม่แก้ให้ [ของเรา / ours]
   - gotcha: "double free or corruption" เกิดได้เมื่อรันแบบ interactive โดยไม่มี X11 (ต้องมี `-X`) หรือรันใน job script โดยไม่ `export MALLOC_CHECK_=1` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## OpenTOPAS (Batch, Intel) on LANTA (PREP p.588021779)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/588021779 · แก้ล่าสุด / modified 2025-06-10 · อ่าน / read 2026-12-15

แบบที่ ThaiSC แนะนำบน HPC ("Updated: 20 September 2024") ขั้นตอนเหมือนแบบ interactive ยกเว้น [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- module ตอน build: `CMake/3.26.4`, `expat/2.5.0`, `cpeIntel/23.09` (ไม่มี X11)
  verify: `module -t avail cpeIntel` · `module -t avail CMake`
- Geant4 build ด้วย `-DGEANT4_USE_OPENGL_X11=OFF -DGEANT4_USE_RAYTRACER_X11=OFF`; OpenTOPAS ด้วย `-DTOPAS_WITH_PTL_GEANT4:BOOL=ON`; G4DATA จาก `/project/common/G4DATA` เหมือนกัน
- ปิด option กราฟิก `Gr/*/` ทั้งหมด (https://opentopas.readthedocs.io/en/latest/parameters/graphics.html) และ **ต้องตั้ง `b:Ts/PauseBeforeQuit = "False"`** ไม่งั้น job ค้างจนหมดเวลา "wasting your SHr"
- job script (`submitTOPAS.sh`): `-p compute` **[เสียเงิน / PAID]** `-N 1 --ntasks-per-node=1 --cpus-per-task=16 -t 120:00:00`; `module purge`, `expat/2.5.0`, `X11/20231019-cpeIntel-23.09`, `libGLU/9.0.3-cpeIntel-23.09`, `HarfBuzz/8.2.2-cpeIntel-23.09`; ตั้ง `TOPAS_G4_DATA_DIR` และ `LD_LIBRARY_PATH` (lib ของ OpenTOPAS และ Geant4); แล้ว `srun -c${SLURM_CPUS_PER_TASK} $HOME/Applications/TOPAS/OpenTOPAS-install/bin/topas ./BatchJobX.txt`; submit `sbatch submitTOPAS.sh`
  verify: `module -t avail X11` · `module -t avail libGLU`
- ฉบับฟรี: `-p compute-limited` และ `-t` ≤ `1-00:00:00` (หน้าใช้ 120 ชั่วโมง) ผ่าน `free-sbatch`; แบ่ง history เป็นหลาย job ถ้ายาวกว่านั้น; ใส่ `export MALLOC_CHECK_=1` ใน script ตาม gotcha ของหน้า interactive [ของเรา / ours]

## Compile MPAS on LANTA (PREP p.355532801)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/355532801 · แก้ล่าสุด / modified 2023-12-22 · อ่าน / read 2026-12-15

MPAS (Model for Prediction Across Scales) ("Updated: 22 December 2023") [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- module: `module purge`, `ParallelIO/2.6.2-cpeIntel-23.09`, `METIS/5.1.0-cpeIntel-23.09`; `export PIO=${EBROOTPARALLELIO}` (verify: `module show ParallelIO/2.6.2-cpeIntel-23.09`), `NETCDF=${CRAY_NETCDF_HDF5PARALLEL_PREFIX}`, `PNETCDF=${CRAY_PARALLEL_NETCDF_PREFIX}`, `OPENMP=true` (ไม่ใส่ `~/.bashrc`; ห้ามเว้นวรรครอบ `=`)
  verify: `module -t avail ParallelIO` · `module -t avail METIS`
  (toolchain `cpeIntel-23.09` เป็นชุดเดียวกับที่ ThaiSC ย้ายสูตร WRF ออกไปแล้ว ถ้าไม่มีแล้วต้องหา build ใหม่ [ของเรา / ours])
- source: `wget https://github.com/MPAS-Dev/MPAS-Model/archive/refs/tags/v8.0.1.tar.gz`, `tar xzf`, `mv MPAS-Model-8.0.1 MPAS` (รุ่นอื่นดูที่ releases)
- compile ทีละ core: `make -j4 intel-nersc CORE=init_atmosphere PRECISION=single AUTOCLEAN=true` แล้ว `CORE=atmosphere` ...; ต้อง `make clean CORE=XXX` ก่อน compile core ใหม่; `CORE=ocean` ได้เฉพาะ double, `CORE=seaice` เฉพาะ double และ `-j1`; อาจต้องแก้ `print xxx` เป็น `print(xxx)` ใน `src/core_ocean/BGC/makedep.py` และ `src/core_ocean/cvmix/makedep.py` ให้เข้ากับ Python 3
- job: `-p compute` **[เสียเงิน / PAID]** `--ntasks-per-node=64 --cpus-per-task=2 -t 5-00:00:00`; module ชุดเดียวกัน, `OMP_STACKSIZE="32M"`, `OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}`, `ulimit -s unlimited`, `srun -n${SLURM_NTASKS} -c${SLURM_CPUS_PER_TASK} ./init_atmosphere_model` แล้ว `./atmosphere_model`
- static data: `/project/common/MPAS_Static/` หรือ `/project/common/WPS_Static/geog` ใส่เป็น `config_geog_data_path` ใน `namelist.init_atmosphere` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; โฟลเดอร์บนสุด `/project/common/MPAS_Static` และ `/project/common/WPS_Static` มีอยู่จริง [อ่านสดแล้ว / read live]
  verify: `ls /project/common/MPAS_Static /project/common/WPS_Static/geog`
- ฉบับฟรี: `-p compute-limited`, `-t` ≤ `1-00:00:00` + restart ของ MPAS ผ่าน `free-sbatch` [ของเรา / ours]

## Install ROOT Cern (PREP p.192151617)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/192151617 · แก้ล่าสุด / modified 2021-12-16 · อ่าน / read 2026-12-15

**[หน้าเก่า / OUTDATED]** หน้าให้ติดตั้ง Miniconda เองจาก `repo.anaconda.com` (`Miniconda3-latest-Linux-x86_64.sh`) แล้ว `conda config --set channel_priority strict`, `conda create -c conda-forge --name rootenv root`, `conda activate rootenv`, `root`; ส่วนท้ายติดตั้ง `alibuild` ด้วย `pip install` ลง `PYTHONUSERBASE=$HOME/user_python` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ปัจจุบัน: ไม่ต้องติดตั้ง Miniconda เอง ใช้ `module load Miniforge3/25.3.0-3` (module Miniconda ไม่มีแล้ว); ใช้ได้เฉพาะ channel `conda-forge` / `bioconda` (`defaults`/`anaconda` เป็นของเสียเงินและทำให้เจอ `[Errno 101]`) [อ่านสดแล้ว / read live]
  verify: `module -t avail Miniforge3`
- รูปที่ใช้แทน: `module load Miniforge3/25.3.0-3`, `conda create -p /project/<project-dir>/<F>/envs/rootenv -c conda-forge root` (env ใหญ่ ทำบน transfer node ตามที่ ThaiSC แนะนำ), แล้วรัน `root` ใน job หรือ `sinteract -A <project> -p compute-limited ...` ไม่ใช่บน frontend [ของเรา / ours] (รายละเอียด conda ดู [`python.md`](python.md))

## FindFungi (PREP p.191725569)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/191725569 · แก้ล่าสุด / modified 2021-12-14 · อ่าน / read 2026-12-15

**[หน้าเก่า / OUTDATED]** หน้าเขียนสำหรับเครื่อง TARA ("การ run FindFungi บน TARA"): module ชุด `foss-2019b` (`R/3.6.2-fosscuda-2019b`, `Biopython/1.75-foss-2019b-Python-2.7.16`, `skewer/0.2.2-foss-2019b`, `Kraken/1.1-foss-2019b-Perl-5.30.0`), คำสั่ง `mu` (เปิด local module), `$PROJECTHOME`, account `projxxxx` ไม่ใช่ของ LANTA [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- สิ่งที่ยังใช้ได้เป็นแนวทาง: ใช้ฉบับ Slurm https://github.com/astrophys/FindFungi_adapted_for_slurm (ต้นฉบับ https://github.com/GiantSpaceRobot/FindFungi); ตั้ง path ใน `FindFungi-0.23.3.sh` (`ScriptPath`, `PreDir`, `KrakenDir` (Kraken DB 32 ชุด), `FungTaxDir`, `BLAST_DB_Dir` (BLAST DB 949 ชุด)); job หลักจะ `sbatch -W` job ย่อยเอง; หน้าแก้ script ให้จำกัด array ของ kraken เป็น `--array=1-32%2` (kraken หลายตัวบน node เดียวคอขวด), ให้ `sort` ไปที่ partition memory (`-c 1 --mem=64GB -p memory` **[เสียเงิน / PAID]**) และเพิ่ม `-t 24:00:00` ให้ blastn [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- บน LANTA: หาเครื่องมือจาก module หรือ bioconda ก่อน (`Kraken`, `skewer`, `BLAST+` [p.322338817](#blast-p322338817)); บรรทัด `sbatch` ของ kraken และ blastn ใน script ไม่มี `-p` จึงไปลง partition default `compute` **[เสียเงิน / PAID]** และไม่ผ่าน guard; job ย่อยที่ script `sbatch` เองต้องใส่ `-A <project>` และ partition ฟรี (`-p compute-limited` / `memory-limited`) เอง เพราะไม่ผ่าน `free-sbatch`; `limitedqueue` ให้รันพร้อมกันได้ 5 job ต่อ account [อ่านสดแล้ว / read live] ดังนั้น `%2` ยังพอดี; `-p memory` ในหน้า **[เสียเงิน / PAID]**; `-t 100:00:00` ของ job หลักเกินเพดาน 1 วันของ `compute-limited` [ของเรา / ours]
  verify: `module -t avail Kraken` · `sacctmgr show qos limitedqueue`

## การติดตั้งโปรแกรม NCL ผ่านทาง Conda (PREP p.188841985)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/188841985 · แก้ล่าสุด / modified 2021-11-10 · อ่าน / read 2026-12-15

**[หน้าเก่า / OUTDATED]** หน้าให้ติดตั้ง Miniconda เองจาก `repo.anaconda.com`, `conda update conda`, แล้ว `conda create -n ncl_stable -c conda-forge ncl`, `conda activate ncl_stable`, `ncl -V`; ทดลองรันด้วย `sinteract` เฉย ๆ **[เสียเงิน / PAID]** (เลือก account จากเมนู) แล้ว `ncl $NCARG_ROOT/lib/ncarg/nclex/nug/NUG_multi_timeseries.ncl` ได้ไฟล์ png แล้ว scp ออกมาดู [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `sinteract` ที่ไม่ใส่ `-p` ไปลง `compute-devel` **[เสียเงิน / PAID]**; ใส่ `-A <project>` ข้ามเมนูได้ [อ่านสดแล้ว / read live]; ฉบับฟรี `sinteract -A <project> -p compute-limited -c 1 -t 00:30:00` (เช็ค billing weight เองก่อน เพราะ guard ไม่ครอบ `sinteract`) [ของเรา / ours]
  verify: `sinteract --help` · `scontrol show partition compute-limited -o`
- ปัจจุบันไม่ต้องติดตั้งเอง: หน้า WRF บอกว่า NCL อยู่ใน env `netcdf-py39` (ดูหัวข้อ [WRF (p.262144001)](#wrf-p262144001) ข้อ post-processing รวม `NCARG_ROOT=${CONDA_PREFIX}`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; env `netcdf-py39` มีอยู่จริงใน `Mamba/23.11.0-0` และ `Miniforge3/25.3.0-3` [อ่านสดแล้ว / read live]; ถ้าจะสร้าง env เอง ใช้ `Miniforge3/25.3.0-3` + `conda-forge` เท่านั้น [ของเรา / ours]
  verify: `module -t avail Miniforge3`

## การติดตั้งโปรแกรม gridss (PREP p.190808065)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/190808065 · แก้ล่าสุด / modified 2021-12-13 · อ่าน / read 2026-12-15

**[หน้าเก่า / OUTDATED]** สูตรสมัย TARA: ติดตั้ง Miniconda เอง แล้ว `conda install -c bioconda gridss` (หรือ env ใหม่ที่เพิ่ม channel `defaults`, `bioconda`, `conda-forge` และติดตั้ง `bioconductor-structuralvariantannotation`); build Kraken 1.1 ด้วย EasyBuild (แก้ toolchain เป็น `foss 2019b`, `eb -Dr` ทดสอบ แล้ว `eb -r`); ติดตั้ง R package (`stringdist`, `BiocManager`, `BSgenome`, `StructuralVariantAnnotation`, `rtracklayer`) ลง `lib=` ของเราเอง; build `gridsstools` จาก git (`autoheader`, `autoconf`, `./configure && make`); module ชุด `foss/intel-2019b` และคำสั่ง `mu` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ปัจจุบัน: ห้ามใช้ channel `defaults` (เสียเงิน, ทำให้เจอ `[Errno 101]`), module Miniconda ไม่มีแล้ว [อ่านสดแล้ว / read live]. รูปที่ใช้แทน: `module load Miniforge3/25.3.0-3` แล้ว `conda create -p /project/<project-dir>/<F>/envs/gridss -c conda-forge -c bioconda gridss` [ของเรา / ours]
  verify: `module -t avail Miniforge3`
- module ชุด `foss-2019b` ของ TARA ไม่ได้อยู่บน LANTA ให้หาเทียบ: `BWA/0.7.17-cpeGNU-23.03` ([p.322568208](#bwa-p322568208)), SAMtools / HTSlib / R ด้วย `module -t avail`; EasyBuild บน frontend ต้อง `--parallel` น้อยกว่า 8 (ดู [`compilers-mpi.md`](compilers-mpi.md)); การติดตั้ง R package ทำบน frontend ได้ (ดาวน์โหลด/build package) แต่การวิเคราะห์ใน R ต้องอยู่ใน job [ของเรา / ours]
  verify: `module -t avail SAMtools` · `module -t avail R`

## Running ANSYS on TARA -- though RSM (PREP p.324173825)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/324173825 · แก้ล่าสุด / modified 2023-11-23 · อ่าน / read 2026-12-15

**TARA ไม่ใช่ LANTA**: หน้าสอนตั้ง ANSYS Remote Solve Manager (RSM) บน Windows ให้ส่งงาน Fluent / Mechanical ไปเครื่อง TARA (เครื่องรุ่นก่อน) ผ่าน PuTTY และ SSH key ไม่มีขั้นตอนไหนใช้กับ LANTA ได้ตรง ๆ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- หน้านี้บันทึกการ login ด้วย SSH key ซึ่งเป็นหน้าของ ThaiSC; การใช้ key เป็นการตัดสินใจของนักวิจัยเองผ่านหน้าของ ThaiSC; agent ไม่สร้าง ไม่ติดตั้ง และไม่ใช้ key เองโดยพลการ (SKILL.md §6g "SSH keys") [ของเรา / ours]

## Running Jobs by SLURM Interactive (TARA) (PREP p.390823950)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/390823950 · แก้ล่าสุด / modified 2024-02-22 · อ่าน / read 2026-12-15

**TARA ไม่ใช่ LANTA** (หน้าอยู่ใต้ "Deprecated"): `sinteract -p [partition] -N [nodes] --time=00:20:00 -A [project]` แล้ว `srun <program>`, ใช้ได้ 2 ชั่วโมง, ออกด้วย `exit` หรือ Ctrl+C (โปรแกรมที่รันอยู่จะหยุดทันที) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; สำหรับ LANTA ดู `sinteract` ใน [`slurm-jobs.md`](slurm-jobs.md) และ reference-official-guide.md §4.4 (ไม่ใส่ `-p` = `compute-devel` **[เสียเงิน / PAID]**, ใช้ `-p compute-limited` / `gpu-limited` เพื่อให้ฟรี) [ของเรา / ours]
