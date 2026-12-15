# นโยบาย การช่วยเหลือ ประกาศ และการอบรม (Policy, support, update notices and training)

ไฟล์นี้สรุปหน้าคู่มือทางการของ ThaiSC (Confluence space `LANTA`) ด้วยคำของเราเอง ไม่ใช่เอกสารทางการของ ThaiSC
อ่านหน้าทั้งหมดผ่าน REST API สาธารณะเมื่อ 2026-12-15 ความหมายของป้าย (tag) และคำว่า verify ดูที่ [`README.md`](README.md) ในโฟลเดอร์เดียวกัน

ป้ายที่ใช้: `[อ่านสดแล้ว / read live]` = ตรงกับที่อ่านจากเครื่องจริง 2026-12-15 · `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` =
หน้าคู่มือเขียนไว้ · `[ของเรา / ours]` = ข้อสรุปหรือนิสัยความปลอดภัยของเรา กฎการใช้งานฉบับที่ agent ต้องทำตามอยู่ที่ `../SKILL.md`
"LANTA's usage rules"

---

## Usage Policy (p.412450829)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/412450829 · แก้ล่าสุด / modified 2024-03-21 · อ่าน / read 2026-12-15

หน้าแม่ มีหน้าลูกหน้าเดียวคือ LANTA Frontend Usage Policy (ถัดไป) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## LANTA Frontend Usage Policy (p.412287012)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/412287012 · แก้ล่าสุด / modified 2024-03-29 · อ่าน / read 2026-12-15

version 1.0.1 ฉบับคำต่อคำย่ออยู่ที่ `../reference-official-guide.md` §1.5; กฎที่ agent ใช้คือ `../SKILL.md` usage rules 1-16

"Frontend" = เครื่องที่เข้าด้วย `lanta.nstda.or.th` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**บน frontend ทำได้เฉพาะงานต่อไปนี้** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. เตรียมและส่ง job เข้า Slurm
2. แก้ไฟล์ด้วย text editor เช่น vim, nano
3. ใช้ version control เช่น git
4. คอมไพล์โปรแกรม
5. build และดาวน์โหลด package ด้วย pip, EasyBuild, mamba
6. build และดาวน์โหลด image ด้วย Singularity/Apptainer
7. โอนไฟล์เล็กด้วย scp, rsync, sftp — **แต่ละครั้งต้องไม่เกิน 5 นาที** เกินนั้นใช้ `transfer.lanta.nstda.or.th`
8. จัดการไฟล์ด้วยคำสั่ง Linux ปกติ (cp, mv, ...)
9. pre/post-processing ด้วยโปรแกรมในรายการ permitted programs เท่านั้น (หน้าถัดไป)

**ห้ามเด็ดขาด** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. รันโปรแกรมอื่นนอกเหนือจากที่ระบุไว้
2. ตั้ง cron job (แม้แต่คำสั่งที่อนุญาต)
3. โอนไฟล์ใหญ่ที่ใช้เวลาเกิน 5 นาที
4. โอนไฟล์ใหญ่ผ่าน Git LFS

- คิดว่าโปรแกรมของตัวเองควรรันบน frontend ได้: ถาม `thaisc-support@nstda.or.th` ก่อน; ThaiSC สงวนสิทธิ์หยุดคำสั่งที่ผิดนโยบาย
  [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ไม่มีตัวเลขจำกัด CPU/RAM บน frontend ในหน้านี้ ตัวเลขเดียวคือ 5 นาที; EasyBuild ให้ใช้ `--parallel=N` ที่ N < 8
  (`../reference-official-guide.md` §2.8) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ผลต่อ agent: ไม่รัน Python, model, test suite, benchmark หรือประมวลผลข้อมูลบน login node ทุกอย่างเป็น job (`sbatch` ผ่าน
  `free-sbatch` ไป partition ฟรี); ไม่ทิ้ง process ค้าง (`nohup`, server, notebook) บน login node; ตัวเฝ้าคิวรันบนเครื่องนักวิจัย
  [ของเรา / ours]
- นโยบายอาจเปลี่ยน: หลังห่างไปนานให้อ่าน `cat /etc/motd` และหน้านี้ใหม่ [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/412287012

## LANTA Frontend usage policy: permitted programs (p.412123156)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/412123156 · แก้ล่าสุด / modified 2026-04-24 · อ่าน / read 2026-12-15

โปรแกรม pre/post-processing ที่อนุญาตบน login node [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- Nextflow — เป็นตัวจัดลำดับงาน (orchestrator) เท่านั้น ห้ามใช้วิเคราะห์จริง
- Atomic Simulation Environment — เฉพาะดูภาพด้วย `ase gui`
- Jmol
- `prefetch` ของ NCBI SRA Toolkit — **เฉพาะบน `transfer.lanta.nstda.or.th`** (เพิ่ม 16 เม.ย. 2026)
- ThaiSC ถอดโปรแกรมออกจากรายการได้โดยไม่แจ้งล่วงหน้า และหยุดโปรแกรมที่รันอยู่ได้ถ้ากระทบเสถียรภาพ
- รายการนี้เปลี่ยนได้ (แก้ล่าสุด เม.ย. 2026): อ่านหน้าใหม่ก่อนใช้โปรแกรมใดบน login node [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/412123156

## Change Logs (p.418054161)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/418054161 · แก้ล่าสุด / modified 2024-03-29 · อ่าน / read 2026-12-15

ประวัติของ Frontend Usage Policy: Version 1.0.1 (29 มี.ค. 2024) — เพิ่มนิยาม frontend; (1.e) เพิ่มตัวอย่าง package manager;
(1.f) เพิ่ม Apptainer; (1.g) แนะนำ transfer node สำหรับไฟล์ที่โอนนานเกิน 5 นาที [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- version ใหม่ของนโยบายจะขึ้นที่นี่ ถ้าเห็นเลขเกิน 1.0.1 ให้อ่านนโยบายใหม่ทั้งหน้า [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/418054161

## ThaiSC support service (p.394264577)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394264577 · แก้ล่าสุด / modified 2024-12-06 · อ่าน / read 2026-12-15

**เปิด ticket** = ส่งอีเมลไป `thaisc-support@nstda.or.th` ตาม template [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
```
Full Name:
Project ID:
Username:
Problem:
Details (Software, commands):
Job submission script:
Attachments: (Screenshot,log files)
```
- ที่อยู่ support ยืนยันจาก motd [อ่านสดแล้ว / read live]

**ในขอบเขต**: วิธีใช้ HPC, วิธีรัน application บน HPC (อาศัยความรู้ของผู้ใช้ว่ารันบน PC อย่างไร), แก้ error จากการตั้งค่าระบบ,
ตั้ง option ของ Slurm [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**นอกขอบเขต**: เตรียม input/ข้อมูล, หาวิธีรัน application, ข้อจำกัดหรือทฤษฎีของ application, แก้ dependency, แก้ความเข้ากันไม่ได้ของ
software/driver/toolchain (สองข้อหลังอาจช่วยเป็นกรณีไป) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ช่วยติดตั้งเฉพาะ software ที่อยู่ใน module system; อื่น ๆ นอกขอบเขต; คู่มือติดตั้ง: https://thaisc.atlassian.net/wiki/x/AQDdFg
- ช่วยนอกขอบเขตได้ตามดุลพินิจ: เวลาว่าง, นโยบายผู้บริหาร, ปัญหาที่ผู้ใช้หลายคนเจอ, ทักษะที่เป็นประโยชน์ต่อชุมชน
- ไม่รู้จะเริ่มตรงไหน: อีเมลเล่าสถานการณ์ได้เลย ระบบภายในจะส่งต่อให้คนที่เหมาะ

**แนวทางเขียน ticket** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ดู FAQ ก่อน (`faq-troubleshooting.md`)
- บอก username และ project; อธิบายปัญหา; ให้ข้อมูลพอให้ทำซ้ำได้: job script, log, screenshot, ชื่อและเวอร์ชัน software, `module list`,
  รายการ Python package, conda/mamba env, bash env — "We are unable to solve a problem with only information from error message(s)"
- ขอติดตั้ง software: แนบลิงก์เว็บทางการ / Git repo / คู่มือติดตั้ง
- ขอสิทธิ์ software มีลิขสิทธิ์ที่ติดตั้งไว้แล้ว: หน้า "การขอสิทธิ์การเข้าถึง software" (PI เป็นคนส่ง)
- เคสปิดแล้ว: **ส่งอีเมลใหม่** อย่าตอบกลับเมลเก่า (ระบบ ticket จะไม่เห็น)

**ระยะเวลาสูงสุดต่อประเภท** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

| ประเภท | สูงสุด |
|---|---|
| Reset password | 2 วันทำการ |
| สิทธิ์ software (PI ส่งเท่านั้น) | 3 วันทำการ |
| เพิ่ม SHr และพื้นที่ | 5 วันทำการ |
| ปัญหา software | 5 วันทำการ |
| ติดตั้ง software | 5 วันทำการ |

ปัญหาซับซ้อนอาจเกิน 5 วัน และไม่มีการแจ้งความคืบหน้า ถ้าอยากรู้กำหนดเวลาให้ถาม
- agent ร่างอีเมลให้ นักวิจัยเป็นคนส่ง; ห้ามใส่ password, รหัสจาก Authenticator หรือ secret key ใน ticket (`../SKILL.md` §8) [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394264577

## Update Notice (p.814153735)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/814153735 · แก้ล่าสุด / modified 2025-05-20 · อ่าน / read 2026-12-15

ดัชนีประกาศการเปลี่ยนแปลงหลัง maintenance ที่กระทบผู้ใช้ มีสองฉบับ: #1/2025 June 2025 และ #2/2026 Oct 2026 (ถัดไป)
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- อ่านหน้านี้หลังทุก maintenance ก่อน job แรก; ประกาศที่ใหม่กว่า #2/2026 แปลว่าข้อมูลในไฟล์นี้อาจเก่า [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/814153735

## #1/2025 June 2025 (p.814219273)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/814219273 · แก้ล่าสุด / modified 2025-06-17 · อ่าน / read 2026-12-15

มีผล 17 มิ.ย. 2025 18:30 (เวลากรุงเทพ) **หลายค่าในประกาศนี้ถูกแทนที่แล้วโดย #2/2026** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**การเปลี่ยนแปลงหลัก**
- Slurm 24.05.8 — **[หน้าเก่า / OUTDATED]** ตอนนี้ 25.05.4 [อ่านสดแล้ว / read live]
  verify: `sinfo --version`
- Cray PE 25.03 — **[หน้าเก่า / OUTDATED]** ตอนนี้ default `cpe/26.03` (cce 21.0.0, cray-mpich 9.1.0, PrgEnv-cray 8.7.0) [อ่านสดแล้ว / read live]
  verify: `module -t avail cpe`
- CUDA driver 565.57.01 — **[หน้าเก่า / OUTDATED]** ตอนนี้ 580.65.06 = CUDA 13.0 [อ่านสดแล้ว / read live]
  verify: inside a job: nvidia-smi

**Slurm: `--cpus-per-task` ส่งต่อให้ srun เองแล้ว** (เปลี่ยนตั้งแต่ 24.05) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ไม่ต้องใส่ `-c` ซ้ำใน `srun` ของงาน hybrid
- แต่ step ที่เป็น pure MPI ในงาน hybrid ต้องใส่ `srun -c1` (หรือ `--cpus-per-task=1`) ไม่งั้นเจอ
  `srun: error: Unable to create step for job XXXXXX: More processors requested than permitted`
- พฤติกรรมนี้น่าจะยังอยู่ใน Slurm 25.05 ที่ใช้ตอนนี้ (ประกาศ #2/2026 ไม่ได้ย้อนมัน) [ของเรา / ours]
  verify: `sinfo --version`; `man srun` (หัวข้อ `--cpus-per-task` / `SRUN_CPUS_PER_TASK`)

**VASP** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- module `VASP/6.3.2-NVHPC-gpu_vtst` เลิกใช้ → ใช้ `VASP/6.3.2-NV23.3-CUDA12.0_vtst`
  verify: `module -t avail VASP`
- VASP ที่ผู้ใช้คอมไพล์เองด้วย PrgEnv-intel/gnu ก่อน MA ผูกกับ libfabric 1.15.2.0 → error `OFI fi_getinfo() failed` ข้าม node;
  แก้ด้วย `module swap libfabric/1.22.0 libfabric/1.15.2.0`
- **[หน้าเก่า / OUTDATED]** `libfabric/1.22.0` ถูกถอดแล้ว default ตอนนี้คือ `libfabric/2.3.1` [อ่านสดแล้ว / read live]
- คำสั่ง swap ฉบับใหม่ใน #2/2026 คือ `module -q swap libfabric/2.3.1 libfabric/1.15.2.0` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail libfabric`
- VASP ที่คอมไพล์ด้วย PrgEnv-nvhpc: path ของ libfabric ฝังใน RPATH ต้องคอมไพล์ใหม่ด้วย PrgEnv-nvidia + cuda; module ที่หน้าแนะนำ:
  `module reset; module load PrgEnv-nvidia/8.6.0; module -q swap nvidia/24.11 nvidia/23.3; module load cuda/12.0;
  module load cray-fftw/3.3.10.10; module load cray-hdf5-parallel/1.14.3.5; module load craype-accel-nvidia80`
  และใส่ `-Mnorpath` ใน `CPP`/`FC`/`FCL` (`-acc -gpu=cc80,cuda12.0 -mp`) ของ `makefile.include`
  - เวอร์ชันเหล่านี้อาจเปลี่ยนหลัง CPE 26.03 ต้องเช็กก่อนใช้ [ของเรา / ours]
    verify: `module spider PrgEnv-nvidia/8.6.0`; `module -t avail nvidia cray-fftw cray-hdf5-parallel cuda`
- VASP ที่คอมไพล์ด้วย `nvidia/24.11` ล้มด้วย `M_init_nccl: Error in ncclCommInitRank` → ใช้ `nvidia/23.3` หรือ `LUSENCCL = .FALSE.` ใน
  INCAR หรือคอมไพล์ใหม่โดยไม่ใส่ `-DUSENCCL`
  verify: `module -t avail nvidia`

**Quantum ESPRESSO** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `QuantumESPRESSO/7.2-libxc-6.1.0-gpu`, `QuantumESPRESSO/7.3.1-libxc-6.2.2-gpu` เลิกใช้ → `QuantumESPRESSO/7.2-libxc-6.1.0-NV24.11-CUDA12.6`,
  `QuantumESPRESSO/7.3.1-libxc-6.2.2-NV24.11-CUDA12.6`
  verify: `module -t avail QuantumESPRESSO`
- QE ที่คอมไพล์เองก่อน MA: เหตุเดียวกับ VASP; module สำหรับคอมไพล์ GPU: `PrgEnv-nvidia/8.6.0`, `cuda/12.6`, `cray-fftw/3.3.10.10`,
  `cray-hdf5-parallel/1.14.3.5`, `craype-accel-nvidia80`; คอมไพล์ด้วย PrgEnv-nvhpc ต้องคอมไพล์ใหม่
  verify: `module -t avail cuda cray-fftw`

**WRF / WRF-Chem** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- WRF > 4.0 ที่คอมไพล์ด้วย Intel/GNU เจอ `HDF5 library version mismatched error` (header 1.14.3 กับ library 1.12.2) → ใส่ใน job script
  หลังโหลด module: `export LD_LIBRARY_PATH=${CRAY_LD_LIBRARY_PATH}:${LD_LIBRARY_PATH}`
  verify: `module -t avail cray-hdf5-parallel cray-netcdf`

**Issues ทั่วไป** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. libfabric/1.22.0 ใช้กับ cray-mpich/8.1.27 หรือเก่ากว่าไม่ได้ (error `OFI fi_getinfo() failed` ข้าม node); วินิจฉัยด้วย `module list`
   — **[หน้าเก่า / OUTDATED]** 1.22.0 ไม่มีแล้ว ดู #2/2026 [อ่านสดแล้ว / read live]
2. module `cudatoolkit` เปลี่ยนชื่อเป็น `cuda` (`ml cudatoolkit/23.3_11.8` → unknown module) — ยังเป็นจริง; cuda ที่มีตอนนี้:
   10.2 11.0 11.7 11.8 12.0 12.6 12.9 13.0 (default 13.0) และ `cuda-compat` 13.0, 13.3 [อ่านสดแล้ว / read live]
   verify: `module -t avail cuda`
3. `PrgEnv-nvhpc` เสีย (module `nvhpc` ถูกถอด) → ใช้ `PrgEnv-nvidia` + `cuda` [อ่านสดแล้ว / read live]
   verify: `module -t avail PrgEnv-nvidia`
4. PrgEnv-intel โหลดหลัง `cpe/23.09` หรือ `cpe-cuda/23.09` ไม่ได้ → โหลด `intel/2023.1.0` ก่อน หรือโหลด cpe ก่อน PrgEnv-intel
   verify: `module -t avail cpe intel`
5. MPI one-sided communication hang (bug ระหว่าง Slurm กับ CPE ตอนนั้นยังสอบสวน) → แจ้ง support พร้อม username, job ID, script, log
   ที่มี `module list` และ `export MPICH_OFI_NIC_VERBOSE=1 MPICH_OFI_VERBOSE=1 MPICH_ENV_DISPLAY=1 MPICH_VERSION_DISPLAY=1`
   ประกาศ #2/2026 ไม่พูดถึงเรื่องนี้ สถานะตอนนี้ไม่ทราบ [ของเรา / ours]
   verify: `module -t avail cray-mpich`
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/814219273

## #2/2026 Oct 2026 (p.1817706497)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1817706497 · แก้ล่าสุด / modified 2026-10-20 · อ่าน / read 2026-12-15

มีผล 16 ต.ค. 2026 19:30 (GMT+7) ประกาศล่าสุด ณ วันที่อ่าน ค่าหลักตรงกับเครื่องจริง

**การเปลี่ยนแปลงหลัก**
- Slurm 25.05.4 [อ่านสดแล้ว / read live]
  verify: `sinfo --version`
- Cray PE 26.03 (default `cpe/26.03`) [อ่านสดแล้ว / read live]
  verify: `module -t avail cpe`
- `libfabric/1.22.0` ถูกถอด; default ตอนนี้ `libfabric/2.3.1` [อ่านสดแล้ว / read live]
  verify: `module -t avail libfabric`
- มีปัญหากับ `intel/2025.1` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module -t avail intel`
- CUDA driver 580.65.06 (CUDA 13.0) [อ่านสดแล้ว / read live]
  verify: inside a job: nvidia-smi
- application ใน module กลางถูกตรวจและแก้แล้ว; ที่ต้องระวังคือ software ที่ผู้ใช้คอมไพล์เอง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**VASP ที่คอมไพล์เอง** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- **GNU 14.x**: `Fortran runtime error: Missing comma between descriptors` → (1) คอมไพล์ใหม่ เพิ่ม `-std=legacy` ใน `FFLAGS`
  ด้วย `PrgEnv-gnu/8.7.0`, `cray-fftw/3.3.10.11`, `cray-hdf5-parallel/1.14.3.9`; หรือ (2) ใส่
  `--export=ALL,LD_PRELOAD=/opt/cray/pe/gcc/12.2.0/snos/lib64/libgfortran.so` ใน `srun` (หน้าเตือนให้ระวัง)
  verify: `module -t avail PrgEnv-gnu cray-fftw cray-hdf5-parallel`; `ls /opt/cray/pe/gcc/12.2.0/snos/lib64/libgfortran.so`
- **Intel**: `cray-hdf5-parallel/1.14.3.5` ใช้กับ `PrgEnv-intel/8.X.X` + `intel/2025.1` ไม่ได้แล้ว; ไฟล์
  `libhdf5_fortran_parallel_intel.so.310` อาจหาเจอเองใน `/opt/cray/pe/lib64/`; ถ้าไม่เจอ
  `export LD_LIBRARY_PATH=/opt/cray/pe/hdf5-parallel/1.14.3.9/intel/2025.0/lib/:$LD_LIBRARY_PATH`; error `OFI fi_getinfo() failed`
  แก้ด้วย module ไม่ต้องคอมไพล์ใหม่: `module load PrgEnv-intel/8.6.0; module -q swap libfabric/2.3.1 libfabric/1.15.2.0; module unload cray-libsci`
  verify: `module -t avail PrgEnv-intel libfabric`; `ls /opt/cray/pe/hdf5-parallel/1.14.3.9/intel/2025.0/lib/`
- **NVIDIA** (PrgEnv-nvidia/8.X.X + cuda/12.X): `error while loading shared libraries: libcudart.so.13` เพราะ `libmpi_gtl_cuda.so.0` ถูกหาเจอจาก
  `/opt/cray/pe/lib64/` (ต้องการ CUDA 13) แทนของ `cray-mpich` → ใส่ใน job script ก่อนรัน:
  `export LD_LIBRARY_PATH=$CRAY_LD_LIBRARY_PATH:${LD_LIBRARY_PATH}`; ตรวจด้วย `ldd $(which vasp_std)`
- บทเรียนทั่วไป: binary ที่คอมไพล์เองกับ CUDA/MPI ของ Cray ให้ใส่บรรทัด `LD_LIBRARY_PATH=$CRAY_LD_LIBRARY_PATH:...` นี้ใน job ไว้ก่อน
  แล้วรันทดสอบสั้น ๆ บน partition ฟรี (`gpu-limited`/`compute-limited` ผ่าน `free-sbatch`) หลังทุก maintenance [ของเรา / ours]
- มีปัญหาหลัง MA แจ้ง `thaisc-support@nstda.or.th` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1817706497

## Training (p.677806082)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/677806082 · แก้ล่าสุด / modified 2026-02-16 · อ่าน / read 2026-12-15

workshop ทุกอันสอนเป็น**ภาษาไทย** กดชื่อดูรายละเอียด กดวันที่เพื่อจองที่; slide อยู่ที่ All training materials; ไม่แน่ใจว่าข้าม
Introduction ได้ไหม ให้ทำ quiz [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- มีวิดีโอ: Introduction to LANTA HPC https://www.youtube.com/watch?v=9BzwesLKceE , Using AI modules on LANTA https://youtu.be/2truYdkfHXI
- Bioinformatics, WRF, VASP + QE, Gaussian, Amber + GROMACS: เปิดตามคำขอ ("based on request")
- หน้าบอกว่า "No workshop until the end of May 2026" — ข้อความนี้เลยวันแล้ว เช็กหน้าสำหรับรอบใหม่ [ของเรา / ours]
- สนใจ workshop เฉพาะ: https://forms.gle/1u6x6BfW2nfB4VSz5 ; ยกเลิกการเข้าร่วม: แจ้ง `thaisc-support@nstda.or.th`
- นักวิจัยที่ไม่คุ้น Linux: แนะนำวิดีโอ Introduction และคอร์ส self-paced (ด้านล่าง) [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/677806082

## All training materials (p.700743723)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/700743723 · แก้ล่าสุด / modified 2026-03-17 · อ่าน / read 2026-12-15

ตาราง slide (แนบในหน้า) และวิดีโอของแต่ละ workshop พร้อมวันอัปเดต [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

| Workshop | slide อัปเดต | วิดีโอ |
|---|---|---|
| Introduction to LANTA HPC | 20 Feb 2026 | https://www.youtube.com/watch?v=9BzwesLKceE |
| Using AI modules on LANTA | 19 June 2025 | https://youtu.be/2truYdkfHXI |
| Running Bioinformatics workload on LANTA | 5 Feb 2025 | - |
| WRF jobs on LANTA HPC | 20 Feb 2026 | - |
| Using VASP on LANTA | 19 Mar 2025 | - |
| Using Quantum Espresso on LANTA | 7 Mar 2025 | - |
| Using Gaussian on LANTA | 18 Feb 2025 | - |
| Using Amber on LANTA | 5 Feb 2025 | - |
| Using GROMACS on LANTA | 11 June 2025 | - |

- Quiz ก่อนใช้ LANTA: https://forms.gle/F7ZgZnC9Cgw522ta6 ; คอร์ส self-paced: https://thaisc.atlassian.net/wiki/x/BICIUg
- slide ที่อัปเดตก่อน ต.ค. 2026 อาจใช้ module/driver เก่า (ก่อน CPE 26.03): เช็ก module ทุกตัวด้วย `module -t avail <name>` ก่อนคัดลอก [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/700743723

## Introduction to LANTA HPC (p.700481607)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/700481607 · แก้ล่าสุด / modified 2025-01-13 · อ่าน / read 2026-12-15

คอร์ส 2 ชม. ภาษาไทย: login node และ quota, library และ HPE Cray Programming Environment, เขียน job script, ส่งและจัดการ job;
ต้องรู้ Linux command line บ้างและ login LANTA ได้แล้ว ถ้ายังไม่ได้ ให้ผ่าน Login-to-LANTA และ Basic-Linux ก่อน
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: https://thaisc.atlassian.net/wiki/x/AoBmK

## Using AI modules on LANTA (p.701956097)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/701956097 · แก้ล่าสุด / modified 2025-01-13 · อ่าน / read 2026-12-15

คอร์ส 2 ชม. ภาษาไทย เน้นสาม module: Mamba (รวม Jupyter Notebook และฝึก model ตัวอย่าง), cray-python, Apptainer; ต้อง login ได้และรู้
Linux พื้นฐาน [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- module ที่มีตอนนี้: `Mamba/23.11.0-0`, `Miniforge3/25.3.0-3` (ใหม่กว่า), `cray-python` 3.9.13.1 3.10.10 3.11.7 3.12.12 (default 3.12.12),
  `Apptainer/1.1.6` [อ่านสดแล้ว / read live]; วิธีใช้ Python/ML ฉบับของ skill อยู่ที่ `../SKILL.md` §6d
  verify: `module -t avail Mamba Miniforge3 cray-python Apptainer`
- Jupyter บน LANTA = batch job + ssh tunnel จากเครื่องนักวิจัย (ตัวอย่างใน `/project/common/Miniforge3/Jupyter_GPU` ใช้ `-p gpu`
  **[เสียเงิน / PAID]** → เปลี่ยนเป็น `-p gpu-limited` ส่งผ่าน `free-sbatch`) [อ่านสดแล้ว / read live]
  verify: `ls /project/common/Miniforge3`
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/701956097

## Using Gaussian on LANTA (p.701956113)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/701956113 · แก้ล่าสุด / modified 2025-01-13 · อ่าน / read 2026-12-15

workshop 2 ชม. ภาษาไทย สำหรับคนที่ใช้ Gaussian เป็นแล้ว: module Gaussian บน LANTA, job script ผ่าน Slurm (CPU, GPU), best practice;
**ต้องได้สิทธิ์ใช้ module Gaussian ก่อน** (software มีลิขสิทธิ์ ขอผ่าน "Access restricted software", PI ส่งคำขอ) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `module -t avail Gaussian`

## Using Quantum Espresso on LANTA (p.701956127)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/701956127 · แก้ล่าสุด / modified 2025-01-14 · อ่าน / read 2026-12-15

workshop 1 ชม. ภาษาไทย สำหรับคนที่ใช้ QE เป็นแล้ว: module QE, job script (CPU, GPU), best practice [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ชื่อ module GPU เปลี่ยนในประกาศ #1/2025 (ดูด้านบน) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `module -t avail QuantumESPRESSO`

## Using GROMACS on LANTA (p.702021636)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/702021636 · แก้ล่าสุด / modified 2025-01-14 · อ่าน / read 2026-12-15

workshop 1 ชม. ภาษาไทย สำหรับคนที่ใช้ GROMACS เป็นแล้ว: module GROMACS, job script (CPU, GPU), best practice [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `module -t avail GROMACS`

## Running Bioinformatics workload on LANTA (p.702054401)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/702054401 · แก้ล่าสุด / modified 2025-01-13 · อ่าน / read 2026-12-15

คอร์ส 2 ชม. ภาษาไทย: จัดการ software bioinformatics (module, Mamba, Apptainer, คอมไพล์เอง), เขียน job script, เลือกทรัพยากร, แก้ปัญหาที่พบบ่อย;
ไม่ลงลึก Apptainer และการคอมไพล์; ต้องใช้ Linux คล่อง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- conda channel ใช้ได้แค่ `conda-forge`, `bioconda` (`faq-troubleshooting.md`) [อ่านสดแล้ว / read live]
- Nextflow บน login node ได้แค่เป็น orchestrator; `prefetch` ได้แค่บน transfer node (permitted programs) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/702054401

## WRF jobs on LANTA HPC (p.702054414)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/702054414 · แก้ล่าสุด / modified 2025-01-13 · อ่าน / read 2026-12-15

คอร์ส 3 ชม. ภาษาไทย สำหรับคนที่รัน WRF บนเครื่องตัวเองแล้ว: วาง workflow บน LANTA, module WRF ที่ติดตั้งไว้, WRF ที่ติดตั้งเอง, job script
สำหรับ WPS / WRF / WRF-Chem, รัน `wrf.exe` ให้คุ้ม, การสื่อสารแบบขนาน, แก้ runtime error; ไม่สอนตั้ง domain หรือเลือก scheme
(คนใหม่ดู WRF tutorial บน YouTube) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ข้อมูล static อยู่ใน `/project/common/WPS_Static` [อ่านสดแล้ว / read live]; WRF ที่คอมไพล์เองดูประกาศ #1/2025 (HDF5 mismatch)
  verify: `ls /project/common/WRF /project/common/WPS_Static`

## Using VASP on LANTA (p.702054428)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/702054428 · แก้ล่าสุด / modified 2025-01-14 · อ่าน / read 2026-12-15

workshop 1 ชม. ภาษาไทย สำหรับคนที่ใช้ VASP เป็นแล้ว: module VASP, รันแบบ MPI, MPI+OpenMP, GPU, การตั้ง parallelization, best practice;
**ต้องได้สิทธิ์ module VASP ก่อน** (Access restricted software) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- VASP ที่คอมไพล์เองเจอปัญหาหลังทั้งสอง maintenance: ดู #1/2025 และ #2/2026 ด้านบน [ของเรา / ours]
verify: `module -t avail VASP`

## Using Amber on LANTA (p.702054441)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/702054441 · แก้ล่าสุด / modified 2025-01-14 · อ่าน / read 2026-12-15

workshop 1 ชม. ภาษาไทย สำหรับคนที่ใช้ Amber เป็นแล้ว: module Amber, job script (CPU, GPU, interactive, high throughput), best practice;
**ต้องได้สิทธิ์ module Amber ก่อน** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- interactive job ด้วย `sinteract` ที่ไม่ใส่ `-p` ไปลง `compute-devel` **[เสียเงิน / PAID]** [อ่านสดแล้ว / read live]
- แบบฟรี (นักวิจัยพิมพ์เองในเทอร์มินัลของตัวเอง agent ใช้ `sbatch` ผ่าน `free-sbatch` แทน): `sinteract -A <project> -p gpu-limited -c 16 -G 1 -t 00:30:00` หลังเช็ก billing (`../SKILL.md` rule 3) [ของเรา / ours]
  verify: `scontrol show partition gpu-limited -o`
verify: `module -t avail Amber`

## Online self-paced course (p.1384677380)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1384677380 · แก้ล่าสุด / modified 2026-07-26 · อ่าน / read 2026-12-15

คอร์สออนไลน์เรียนเองภาษาไทย [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- Basic Linux Command-Line Interface for Using HPC — https://www.nstda.or.th/r/zjicm
- Getting Started with HPC — https://www.nstda.or.th/r/x9PJj
- Data Analysis and Artificial Intelligence on HPC — https://www.nstda.or.th/r/EWYIC
- DFT simulation with Quantum ESPRESSO: Beginner's Guide — https://www.nstda.or.th/r/Jbe3Z
- MD simulation with GROMACS: Beginner's Guide — https://www.nstda.or.th/r/vSOlQ
- นักวิจัยที่ไม่ใช่สาย Linux: เริ่มสองคอร์สแรก [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1384677380

## Technical/Research blog (p.578715659)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/578715659 · แก้ล่าสุด / modified 2024-09-12 · อ่าน / read 2026-12-15

ดัชนี มีบทความเดียว: "การตั้งค่า NCCL Parameters สำหรับการเชื่อมต่อแบบ Multinode" (p.522715140: `NCCL_SOCKET_IFNAME=hsn`,
`NCCL_SOCKET_NTHREADS` x `NCCL_NSOCKS_PERTHREAD` <= 64; ตัวอย่างในนั้นโหลด `cudatoolkit` ซึ่งเปลี่ยนชื่อเป็น `cuda` แล้ว)
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/522715140

## ทักษะพื้นฐานสำคัญ (p.508592137)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/508592137 · แก้ล่าสุด / modified 2024-07-16 · อ่าน / read 2026-12-15

หน้าแม่ "ทักษะพื้นฐานที่สำคัญสำหรับการใช้งาน HPC ให้เกิดประสิทธิภาพ" ใต้มันคือ: การใช้งานโปรแกรม Apptainer, การใช้งานคำสั่ง pip และ conda
บน LANTA, การ Login เข้าระบบ LANTA โดยใช้โปรแกรม Visual Studio Code (`access-login.md`), การดาวน์โหลด Model จาก Hugging Face
[จากคู่มือ ยังไม่ได้ลอง / guide, untried] เนื้อหาย่อของหน้าลูกอยู่ใน `../reference-official-guide.md` §2-§3 และ `../SKILL.md` §6d [ของเรา / ours]
