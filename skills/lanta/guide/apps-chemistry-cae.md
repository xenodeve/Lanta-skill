# โปรแกรมเคมีและงานวิศวกรรม CAE บน LANTA (Chemistry and CAE applications)

ไฟล์นี้ย่อหน้าคู่มือทางการของ ThaiSC กลุ่ม Application software > Chemistry และ Computer-Aided Engineering (CAE) ด้วยคำของเราเอง
(ไม่ใช่เอกสารทางการ) อ่านหน้าคู่มือเมื่อ 2026-12-15 ความหมายของป้าย `[...]` ดูที่ `README.md` ในโฟลเดอร์เดียวกัน

## ก่อนใช้ตัวอย่างในไฟล์นี้ (อ่านครั้งเดียว ใช้กับทุกโปรแกรม)

- ตัวอย่างในหน้าคู่มือเกือบทุกหน้าใช้ `-p compute`, `-p gpu`, `-p memory` หรือ `-p compute-devel` ซึ่ง **[เสียเงิน / PAID]**
  ให้เปลี่ยนเป็น `compute-limited`, `gpu-limited`, `memory-limited` แล้วส่งผ่าน guard `free-sbatch` เท่านั้น
  (`free-sbatch <who> '<purpose>' submit.sh`) งานที่ต้องใช้ partition เสียเงินจริง ๆ ต้องมีคนอนุมัติก่อน (SKILL.md กฎข้อ 3) [ของเรา / ours]
  verify: `scontrol show partition compute-limited -o | grep -o 'TRESBillingWeights=[^ ]*'`
- partition ฟรีตัดงานที่ **1 วัน** (`compute-limited`, `gpu-limited`) และ 2 วัน (`memory-limited`) ใช้ได้สูงสุด 4 node ต่องาน
  (`memory-limited` 2 node) และ `compute-limited`/`memory-limited` รันพร้อมกันได้ 5 งานต่อบัญชี [อ่านสดแล้ว / read live]
  verify: `scontrol show partition gpu-limited -o`
  ตัวอย่างในคู่มือหลายหน้าตั้ง `-t 5-00:00:00` ซึ่งเกิน partition ฟรี ต้องลดเหลือไม่เกิน `1-00:00:00` แล้วให้โปรแกรมเขียน
  checkpoint และต่องานเป็นสาย (SKILL.md §6e) [ของเรา / ours]
- บัญชีตัวอย่าง `ltXXXXXX`, `lt999999`, `ltxxxxxx` → `-A <project>`; path scratch แบบ `/scratch/ltXXXXXX-YYYYYY` →
  `/scratch/<project-dir>` [ของเรา / ours] verify: `myquota`
- node: compute 128 core, RAM 1900 MB ต่อ core เป็นค่าเริ่มต้น; GPU node 64 core, A100-SXM4 **40 GB** 4 ใบ, DefMemPerCPU 7600 MB;
  memory node 128 core, 32000 MB ต่อ core [อ่านสดแล้ว / read live] verify: `scontrol show partition gpu -o`, `inside a job: nvidia-smi`
- โมดูลของโปรแกรมพวกนี้ส่วนใหญ่สร้างด้วย toolchain รุ่นเก่า (`cpeGNU-23.09`, `cpeCray-23.03`, `cpeIntel-23.09`, `cpeGNU-25.03`)
  ส่วนเครื่องตอนนี้ใช้ Cray PE `cpe/26.03` เป็นค่าเริ่มต้น [อ่านสดแล้ว / read live] Update Notice #2/2026 บอกว่า ThaiSC ตรวจโปรแกรม
  ที่ติดตั้งส่วนกลางหลังอัปเดตแล้ว [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ก่อนใช้ ให้เช็กชื่อโมดูลจริงทุกครั้งด้วย
  `module -t avail <name>` แล้วลองงานเล็ก ๆ บน partition ฟรีก่อน [ของเรา / ours]
- คำสั่ง `vi submit.sh` ในคู่มือคือการเขียนไฟล์ script เท่านั้น การคำนวณทั้งหมด (`gmx`, `g16`, `pw.x`, `blockMesh` ฯลฯ) ต้องอยู่ใน job
  ห้ามรันบน frontend (Frontend Usage Policy, SKILL.md "LANTA's usage rules") [ของเรา / ours]
- `/project/common/` มีโฟลเดอร์ Amber, AutoDock-vina, Gaussian, GROMACS, OpenFOAM, ParaView, QuantumEspresso, VASP (ไม่มี FDS)
  [อ่านสดแล้ว / read live] verify: `ls /project/common`
  ไฟล์ใน `/project/common` อ่านอย่างเดียว ให้ `cp -r` ไปไว้ในโฟลเดอร์ของตัวเองก่อนรัน [ของเรา / ours]
- โปรแกรมที่ต้องขอสิทธิ์ (licence): **VASP, Gaussian, Amber** ต้องให้ PI ของโครงการยื่นหลักฐานและรายชื่อ HPC username ไปที่
  `thaisc-support@nstda.or.th` (หน้า "การขอสิทธิ์การเข้าถึง software" p.307986433) สมาชิกยื่นแทน PI ไม่ได้ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/307986433
  เช็กว่าตัวเองอยู่ในกลุ่มที่ได้สิทธิ์แล้วหรือยังด้วย `id -nG` [ของเรา / ours] verify: `id -nG`

## Chemistry (p.259850317)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259850317 · แก้ล่าสุด / modified 2023-02-19 · อ่าน / read 2026-12-15

หน้าสารบัญเปล่า ใต้หน้านี้มี GROMACS, VASP, Gaussian, Amber, Quantum Espresso, AutoDock-vina (ทุกตัวอยู่ในไฟล์นี้) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## GROMACS (p.259817627)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259817627 · แก้ล่าสุด / modified 2026-11-01 · อ่าน / read 2026-12-15

โปรแกรม molecular dynamics, open source ไม่ต้องขอสิทธิ์ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**โมดูล** (หน้าเขียนว่า "updated: Sep 2025") [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

| เวอร์ชัน | โมดูล | node เดียว / GPU | หลาย node (MPI) |
|---|---|---|---|
| 2022.5 | `GROMACS/2022.5-GNU-11.2-CUDA-11.7` | `gmx mdrun` | `gmx_mpi mdrun` |
| 2023.2 | `GROMACS/2023.2-cpeGNU-23.09-CUDA-12.0` | `gmx mdrun` | `gmx_mpi mdrun` (a) |
| 2023.5 | `GROMACS/2023.5-cpeGNU-23.09-CUDA-12.0` | `gmx mdrun` | `gmx_mpi mdrun` (a) |
| 2024.6 | `GROMACS/2024.6-cpeGNU-25.03-CUDA-12.6` | `gmx mdrun` | `gmx_mpi mdrun` (a) |
| 2025.3 | `GROMACS/2025.3-cpeGNU-25.03-CUDA-12.6` | `gmx mdrun` | `gmx_mpi mdrun` (a) |

verify: `module -t avail GROMACS` · `module spider GROMACS/2025.3-cpeGNU-25.03-CUDA-12.6`

(a) ตัว MPI ไม่มี PME GPU decomposition มีผลเฉพาะระบบใหญ่มาก (เกิน ~10 ล้านอะตอม) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
ตัวอย่างในหน้าใช้ 2022.5 ทุก script งานใหม่ควรเลือกเวอร์ชันใหม่ที่มีจริงใน `module -t avail` [ของเรา / ours]

**Input:** ไฟล์ `.tpr` (สร้างด้วย `gmx grompp`) ตัวอย่าง benchmark ดูได้ที่ https://www.mpinat.mpg.de/grubmueller/bench ;
บนเครื่องมี `/project/common/GROMACS` [อ่านสดแล้ว / read live] (หน้าคู่มือไม่ได้พูดถึง ข้างในมีอะไรยังไม่ได้ดู) verify: `ls /project/common/GROMACS`

**รูปแบบ job ที่หน้าให้ไว้** (ทุกตัวใช้ `module restore` แล้ว `module load GROMACS/...`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

1. compute 1 node: `-p compute` **[เสียเงิน / PAID]**, `-N 1 -c 128`, `export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK`,
   `gmx mdrun -deffnm input` ; ครึ่ง node `-c 64`, เสี้ยว node `-c 32`
2. compute หลาย node: `-p compute` **[เสียเงิน / PAID]**, `-N 4 --ntasks-per-node=64 -c 2`,
   `srun -c $SLURM_CPUS_PER_TASK gmx_mpi mdrun -deffnm input -ntomp $SLURM_CPUS_PER_TASK` (ปรับแค่ `-N`)
3. GPU 1 ใบ: `-p gpu` **[เสียเงิน / PAID]**, `-N 1 --ntasks-per-node=1 -c 16 --gpus-per-task=1`, `gmx mdrun -deffnm input -update gpu`
4. GPU หลายใบใน node เดียว: `-p gpu` **[เสียเงิน / PAID]**, `--ntasks-per-node=4 -c 16 --gpus-per-task=1`,
   `export GMX_ENABLE_DIRECT_GPU_COMM=true`,
   `gmx mdrun -deffnm input -update gpu -nb gpu -bonded gpu -pme gpu -ntmpi 8 -ntomp 8 -npme 1`
   (`-ntmpi` x `-ntomp` = จำนวน core ทั้งหมด = `--ntasks-per-node` x `-c`, ที่นี่ 64)
- ตัวแปรเก่า `GMX_GPU_DD_COMMS`, `GMX_GPU_PME_PP_COMMS` ถูกเอาออกตั้งแต่ GROMACS 2022/2023 ใช้ `GMX_ENABLE_DIRECT_GPU_COMM` แทน
- ปรับความเร็วได้ด้วย `-ntmpi` (= จำนวน task ทั้งหมดของ Slurm) และ `-ntomp` (= `-c`)
- ทุก script ในหน้าตั้ง `-t 5-00:00:00` (สูงสุดของ partition เสียเงิน) และ `-A lt999999`

**แบบฟรีที่เราแนะนำ** (GPU 1 ใบ) [ของเรา / ours]

```bash
#!/bin/bash
#SBATCH -p gpu-limited                   # ฟรี (ต้นฉบับ -p gpu = PAID)
#SBATCH -N 1 --ntasks-per-node=1 -c 16
#SBATCH --gpus-per-task=1
#SBATCH -t 23:30:00                      # partition ฟรีตัดที่ 1 วัน
#SBATCH -A <project>
#SBATCH -J GROMACS
module restore
module load GROMACS/<version>            # เลือกจาก module -t avail GROMACS
export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK
gmx mdrun -deffnm input -update gpu -maxh 23 -cpi input.cpt
```

ส่งด้วย `free-sbatch <who> '<purpose>' submit.sh` (ไม่ใช่ `sbatch` ตรง ๆ) ; `-maxh` ให้ GROMACS เขียน checkpoint และหยุดเองก่อนเวลา
`-cpi` ใช้ต่อจาก checkpoint ในงานถัดไป (ตัวเลือกมาตรฐานของ GROMACS ไม่ได้มาจากหน้าคู่มือ) verify: inside a job: `gmx mdrun -h`
แบบ CPU ใช้ `-p compute-limited`; แบบหลาย node ใช้ได้ไม่เกิน 4 node บน partition ฟรี [ของเรา / ours]

## VASP (p.260440082)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/260440082 · แก้ล่าสุด / modified 2026-12-01 · อ่าน / read 2026-12-15

DFT / ab initio MD **ต้องมี licence** จาก VASP Software GmbH เท่านั้น [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**สิทธิ์ (licence)** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- PI ยื่นหลักฐาน licence (ภาพหน้า VASP portal ที่มีรายชื่อผู้มีสิทธิ์ หรือ email ที่ลงทะเบียนใน portal) พร้อมรายชื่อ HPC username
  ที่ชื่อ-นามสกุลตรงกับ email นั้น ไปที่ `thaisc-support@nstda.or.th` (p.307986433)
- กลุ่ม Unix `vasp` ใช้ได้ 6.3.2 และ 6.4.3; ต้องอยู่ทั้ง `vasp` และ `vasp65` ถึงจะใช้ 6.5.1 ได้ (licence ต้องครอบคลุม VASP 6.5 ขึ้นไป)
- verify: `id -nG` (ต้องเห็น `vasp` / `vasp65`)

**โมดูล** (ทุกตัวรวม VTST code แล้ว ดูเวอร์ชัน VTST ด้วย `module show <module>`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

| เวอร์ชัน | CPU | GPU |
|---|---|---|
| 6.3.2 | `VASP/6.3.2-GNU-cpu_vtst`, `VASP/6.3.2-Intel-cpu_vtst` | `VASP/6.3.2-NV23.3-CUDA12.0_vtst` |
| 6.4.3 | `VASP/6.4.3-GNU-cpu_vtst`, `VASP/6.4.3-Intel-cpu_vtst` | `VASP/6.4.3-NV23.3-CUDA12.0_vtst` (ไม่มี OpenMP) |
| 6.5.1 | `VASP/6.5.1-GNU-cpu_vtst`, `VASP/6.5.1-Intel-cpu_vtst` | หน้าเขียน `6.5.1-NV23.3-CUDA12.0_vtst` (ไม่มี `VASP/` นำหน้า น่าจะพิมพ์ตก) |

verify: `module -t avail VASP` · `module spider VASP/6.5.1-GNU-cpu_vtst`
- โมดูลที่มี "cpu" ใช้บน CPU node, ที่มี "CUDA" ใช้บน GPU node; GNU กับ Intel เร็วต่างกันเล็กน้อยแล้วแต่งาน [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ชื่อ GPU ของ 6.5.1 ให้เช็กชื่อจริงก่อน (`module -t avail VASP`) [ของเรา / ours]

**Input:** INCAR/POSCAR/KPOINTS/POTCAR ตามปกติ + script ตัวอย่างอยู่ที่ `/project/common/VASP/Example_1`
[จากคู่มือ ยังไม่ได้ลอง / guide, untried] (`/project/common/VASP` มีอยู่จริง [อ่านสดแล้ว / read live]) verify: `ls /project/common/VASP/Example_1`

**รูปแบบ job ที่หน้าให้ไว้** (ใช้ `#!/bin/bash -l`, `module load VASP/...`, `ulimit -s unlimited`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. Pure MPI: `-p compute` **[เสียเงิน / PAID]**, `-N 1 --ntasks-per-node=64 -t 2:00:00`, `export OMP_NUM_THREADS=1`, `srun vasp_std`
2. MPI + OpenMP: `-p compute` **[เสียเงิน / PAID]**, `--ntasks-per-node=16 --cpus-per-task=4`, `export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}`,
   `export OMP_STACKSIZE=512m`, `srun -c ${SLURM_CPUS_PER_TASK} vasp_std`
   (จำนวน rank x thread ต้องไม่เกิน 128 core ต่อ node; core มากไม่ได้แปลว่าเร็วเสมอ ให้ลองหาจุดที่ดีที่สุด)
3. GPU: `-p gpu` **[เสียเงิน / PAID]**, `--ntasks-per-node=4 --gpus-per-node=4 --cpus-per-task=16`, โมดูล `...NV23.3-CUDA12.0_vtst`,
   `srun -c ${SLURM_CPUS_PER_TASK} vasp_std` ; จำนวน rank ต้องไม่เกินจำนวน GPU (ไม่เกิน 4 ต่อ node), GPU node มี 64 core
- `vasp_gam`, `vasp_ncl` ใช้แทน `vasp_std` ได้ตามชนิดงาน (เป็นชื่อมาตรฐานของ VASP หน้าคู่มือแสดงแค่ `vasp_std`) [ของเรา / ours]

**แบบฟรี:** เปลี่ยน `-p compute` → `-p compute-limited`, `-p gpu` → `-p gpu-limited`, `-A ltXXXXXX` → `-A <project>`,
`-t` ไม่เกิน 1 วัน แล้วส่งผ่าน `free-sbatch` [ของเรา / ours]

**Update Notice #2/2026 (p.1817706497, มีผล 16 ต.ค. 2026): VASP ที่คอมไพล์เอง** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
โมดูล VASP ส่วนกลางถูกตรวจและแก้แล้ว ข้อนี้สำหรับคนที่ build VASP เอง หลังอัปเดต Cray PE เป็น 26.03:
- **GNU 14.x**: error `Fortran runtime error: Missing comma between descriptors` → คอมไพล์ใหม่โดยเติม `-std=legacy` ใน `FFLAGS`
  ของ `makefile.include` แนะนำโมดูล `PrgEnv-gnu/8.7.0`, `cray-fftw/3.3.10.11`, `cray-hdf5-parallel/1.14.3.9`;
  หรือ (ระวัง) `srun --export=ALL,LD_PRELOAD=/opt/cray/pe/gcc/12.2.0/snos/lib64/libgfortran.so vasp_std`
  verify: `module spider PrgEnv-gnu/8.7.0` · `module spider cray-hdf5-parallel/1.14.3.9` · `ls /opt/cray/pe/gcc/12.2.0/snos/lib64/libgfortran.so`
- **Intel (`intel/2025.1`)**: `cray-hdf5-parallel/1.14.3.5` ไม่มีแล้วกับ `PrgEnv-intel` + `intel/2025.1`; ถ้าหา
  `libhdf5_fortran_parallel_intel.so.310` ไม่เจอ ให้ `export LD_LIBRARY_PATH=/opt/cray/pe/hdf5-parallel/1.14.3.9/intel/2025.0/lib/:$LD_LIBRARY_PATH`;
  error `OFI fi_getinfo() failed ... No data available` ตอน `MPI_Init` → ไม่ต้องคอมไพล์ใหม่ แค่
  `module load PrgEnv-intel/8.6.0; module -q swap libfabric/2.3.1 libfabric/1.15.2.0; module unload cray-libsci`
  verify: `module -t avail libfabric` · `ls /opt/cray/pe/hdf5-parallel/1.14.3.9/intel/2025.0/lib/`
- **NVIDIA (`PrgEnv-nvidia` + `cuda/12.X`)**: error `libcudart.so.13: cannot open shared object file` → ใส่
  `export LD_LIBRARY_PATH=$CRAY_LD_LIBRARY_PATH:${LD_LIBRARY_PATH}` ใน job ก่อนรัน VASP (ดูต้นเหตุได้ด้วย `ldd $(which vasp_std)`)
- `libfabric/1.22.0` ถูกเอาออกแล้ว (Update Notice #2/2026, p.1817706497) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; ค่าเริ่มต้นตอน login คือ `libfabric/2.3.1` [อ่านสดแล้ว / read live] verify: `module -t avail libfabric`
- เจอปัญหาหลังปิดปรับปรุงให้แจ้ง `thaisc-support@nstda.or.th`

## Gaussian (p.260472893)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/260472893 · แก้ล่าสุด / modified 2026-12-01 · อ่าน / read 2026-12-15

Gaussian 16 (electronic structure) **ต้องขอสิทธิ์**: PI (มหาวิทยาลัย/หน่วยงานรัฐ) แจ้งขอสิทธิ์พร้อมยืนยันว่าไม่ได้เป็นคู่แข่งของ
Gaussian Inc. และแจ้งรายชื่อสมาชิก + HPC username ที่ต้องการเปิดสิทธิ์ ไปที่ `thaisc-support@nstda.or.th` (p.307986433)
[จากคู่มือ ยังไม่ได้ลอง / guide, untried] หน้าคู่มือไม่ได้บอกชื่อกลุ่ม Unix ของ Gaussian; ถ้า `module -t avail Gaussian` ไม่เห็นโมดูล
หรือโหลดแล้วรัน `g16` ไม่ได้ ให้ดู `id -nG` แล้วถามผู้ดูแลโครงการเรื่องสิทธิ์ [ของเรา / ours] verify: `id -nG`

**โมดูล:** มีแค่ 16.C.02: `Gaussian/16.C.02-AVX2` ใช้ทั้ง CPU และ GPU node (ช่อง GPU ในตารางของหน้าว่าง แต่ข้อความบอกว่าโมดูลเดียวใช้ได้ทั้งสองแบบ)
**ใช้ได้แค่ node เดียวต่องาน** (ไม่รองรับการแบ่งข้าม node) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `module -t avail Gaussian` · `module spider Gaussian/16.C.02-AVX2`
บนเครื่องมี `/project/common/Gaussian` [อ่านสดแล้ว / read live] (หน้าไม่ได้พูดถึง) verify: `ls /project/common/Gaussian`

**Input (`.gjf` / `.com`)** ส่วน Link 0 ต่างกันระหว่าง CPU กับ GPU [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- CPU: `%Chk=react`, `%Mem = 10GB`, `%Nproc = 64` ; ใช้ `%CPU = 0-63` แทน `%Nproc` ได้แต่ต้องใส่ `#SBATCH --exclusive`
- GPU: เพิ่ม `%CPU = 0-63` และ `%GPUCPU=0-3=0-3` (GPU id 0-3 คุมด้วย core 0-3 ตามลำดับ)
- `%Mem` ต้องน้อยกว่าหน่วยความจำที่ job ได้ = core x หน่วยความจำต่อ core; หน้าคู่มือบอก compute 1,900 MB/core (64 core ≈ 118.75 GB),
  memory 32,000 MB/core, gpu 124,000 MB ต่อ GPU
- ค่าบนเครื่องตอนนี้: DefMemPerCPU compute 1900 MB, memory 32000 MB, gpu 7600 MB ต่อ core (งาน `gpu-limited` `-c 16` ได้ ReqMem 124000M)
  [อ่านสดแล้ว / read live] verify: `scontrol show partition gpu-limited -o | grep -o 'DefMemPerCPU=[^ ]*'`
- ทรัพยากรใน script กับใน input ต้องตรงกัน (`--cpus-per-task` = `%Nproc`, จำนวน GPU = `%GPUCPU`)

**รูปแบบ job ที่หน้าให้ไว้** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- CPU: `-p compute` **[เสียเงิน / PAID]**, `-N 1 --cpus-per-task=64 -t 2:00:00`, `module load Gaussian/16.C.02-AVX2`,
  สร้าง scratch `mkdir -p /scratch/<project-dir>/$USER/$SLURM_JOB_ID`, `export GAUSS_SCRDIR=<ที่เดียวกัน>`,
  `g16 < $FILENAME.gjf > $WORKDIR/$FILENAME.log` (`WORKDIR=$SLURM_SUBMIT_DIR`) ; compute node มี 128 core
- GPU: `-p gpu` **[เสียเงิน / PAID]**, `-N 1 --gpus-per-node=4 --cpus-per-task=64 --exclusive` (GPU node มี 64 core, 4 GPU = สูงสุด)

**แบบฟรีที่เราแนะนำ** (CPU) [ของเรา / ours]

```bash
#!/bin/bash -l
#SBATCH -p compute-limited               # ฟรี (ต้นฉบับ -p compute = PAID)
#SBATCH -N 1 --cpus-per-task=64
#SBATCH -t 12:00:00                      # ไม่เกิน 1 วัน
#SBATCH -A <project>
#SBATCH -J react
module load Gaussian/16.C.02-AVX2
FILENAME=react
WORKDIR=$SLURM_SUBMIT_DIR
export GAUSS_SCRDIR=/scratch/<project-dir>/$USER/$SLURM_JOB_ID
mkdir -p $GAUSS_SCRDIR
g16 < $FILENAME.gjf > $WORKDIR/$FILENAME.log
```

แบบ GPU: `-p gpu-limited --gpus-per-node=4 --cpus-per-task=64 --exclusive` ส่งผ่าน `free-sbatch` [ของเรา / ours]
- ไฟล์ scratch ของ Gaussian ใหญ่ ลบ `$GAUSS_SCRDIR` เมื่องานจบ (ดูให้แน่ใจก่อนว่าไม่ต้องใช้ `.chk` ในนั้น) [ของเรา / ours]
- งานที่ยาวกว่า 1 วันบน partition ฟรี ให้ต่อจาก `.chk` (`%Chk` + `Geom=Check Guess=Read` หรือ `opt=restart`) เป็นงานถัดไป
  (ความรู้ทั่วไปของ Gaussian ไม่ได้มาจากหน้าคู่มือ) [ของเรา / ours]

## Amber (p.267780119)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/267780119 · แก้ล่าสุด / modified 2026-12-01 · อ่าน / read 2026-12-15

ชุด MD สำหรับชีวโมเลกุล: AmberTools22 (ฟรี) + Amber22 (`pmemd`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
**ต้องขอสิทธิ์** (p.307986433): PI มหาวิทยาลัย/หน่วยงานรัฐขอผ่าน email ใต้ domain ของหน่วยงาน, เอกชนยื่นเอกสารว่าเป็น non-profit,
พร้อมรายชื่อสมาชิก + HPC username ไปที่ `thaisc-support@nstda.or.th` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] verify: `id -nG`

**โมดูล:** `Amber/2022-cpeGNU-CUDA-11.7` (ใช้ได้ทั้ง CPU และ GPU) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `module -t avail Amber` · `module spider Amber/2022-cpeGNU-CUDA-11.7`

**Input:** ไฟล์ `mdin`, `prmtop`, `inpcrd` (ดู https://ambermd.org/tutorials/) ตัวอย่างที่ `/project/common/Amber/Example/`
[จากคู่มือ ยังไม่ได้ลอง / guide, untried] verify: `ls /project/common/Amber/Example/`

**รูปแบบ job ที่หน้าให้ไว้** (`module purge; module load Amber/...; cd $SLURM_SUBMIT_DIR`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- CPU: `-p compute` **[เสียเงิน / PAID]**, `-N 1 --ntasks-per-node=128 --time=24:00:00`,
  `srun pmemd.MPI -O -i mdin -o mdout -p prmtop -c inpcrd`
- GPU 1 ใบ: `-p gpu` **[เสียเงิน / PAID]**, `--ntasks-per-node=1 -G 1`, `srun pmemd.cuda -O -i mdin -o mdout -p prmtop -c inpcrd`
- GPU หลายใบ: `--ntasks-per-node=2 -G 2`, `srun pmemd.cuda.MPI ...` ; จำนวน task ต้องเท่าจำนวน GPU; หน้าบอกว่ารันหลาย GPU
  ไม่ได้เร็วขึ้นมากกว่า GPU เดียว (https://ambermd.org/GPUSupport.php) ใช้ GPU เดียวไว้ก่อน
- หน้าเขียน "2 hours 24:00:00" เป็นคำพิมพ์ผิด ค่าที่ตั้งจริงคือ 24 ชั่วโมง [ของเรา / ours]

**แบบฟรี:** `-p gpu-limited -N 1 --ntasks-per-node=1 -G 1 -c 16 -t 23:00:00 -A <project>` + `srun pmemd.cuda ...` ผ่าน `free-sbatch`;
CPU ใช้ `-p compute-limited` [ของเรา / ours]
- MD ยาวเกิน 1 วัน: แบ่งเป็นหลายช่วง ใช้ restart file ของช่วงก่อน (`-c` ของรอบถัดไป = `-r` ของรอบก่อน) ต่องานเป็นสาย [ของเรา / ours]

## Quantum Espresso (p.293109761)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/293109761 · แก้ล่าสุด / modified 2026-12-01 · อ่าน / read 2026-12-15

DFT แบบ plane wave + pseudopotential, open source ไม่ต้องขอสิทธิ์ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**โมดูล** (ลิงก์ libxc ทุกตัว; หน้าเขียน "updated : 18 June 2025") [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

| เวอร์ชัน | CPU | GPU |
|---|---|---|
| 7.2 | `QuantumESPRESSO/7.2-libxc-6.1.0-cpu` | `QuantumESPRESSO/7.2-libxc-6.1.0-NV24.11-CUDA12.6` |
| 7.3.1 | `QuantumESPRESSO/7.3.1-libxc-6.2.2-cpu` | `QuantumESPRESSO/7.3.1-libxc-6.2.2-NV24.11-CUDA12.6` |

verify: `module -t avail QuantumESPRESSO` · `module spider QuantumESPRESSO/7.3.1-libxc-6.2.2-cpu`
ชื่อโมดูลสะกด `QuantumESPRESSO` (ตัวใหญ่) ส่วนโฟลเดอร์ตัวอย่างชื่อ `QuantumEspresso` (ข้อความในหน้าก็เขียนปนกัน) [ของเรา / ours]

**Input:** ไฟล์ input ของ `pw.x` + pseudopotential; ตัวอย่างที่ `/project/common/QuantumEspresso` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `ls /project/common/QuantumEspresso`

**รูปแบบ job ที่หน้าให้ไว้** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ทั้งสองแบบ: `module reset; module load QuantumESPRESSO/...`, `export ESPRESSO_TMPDIR=/scratch/<project-dir>/$USER/${SLURM_JOB_ID}`
  + `mkdir -p $ESPRESSO_TMPDIR`, `export ESPRESSO_PSEUDO=./`, `export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}`, `ulimit -s unlimited`,
  `srun -c ${SLURM_CPUS_PER_TASK} pw.x -inp ausurf.in > ausurf.out`
- CPU: `-p compute` **[เสียเงิน / PAID]**, `--nodes=1 --ntasks-per-node=64 --cpus-per-task=1 -t 2:00:00`
- GPU: `-p gpu` **[เสียเงิน / PAID]**, `--ntasks-per-node=1 --gpus-per-node=1 --cpus-per-task=4`; จำนวน rank ต้องเท่าจำนวน GPU
- rank x thread ไม่เกิน 128 (compute) / 64 (GPU node)
- `ESPRESSO_TMPDIR` กินพื้นที่มาก ตรวจและลบไฟล์ที่ไม่ใช้เป็นประจำ

**แบบฟรี:** `-p compute-limited` หรือ `-p gpu-limited`, `-A <project>`, `-t` ไม่เกิน 1 วัน, ส่งผ่าน `free-sbatch` [ของเรา / ours]

## AutoDock-vina (p.307527681)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/307527681 · แก้ล่าสุด / modified 2023-07-17 · อ่าน / read 2026-12-15

โปรแกรม docking แบบ open source ใช้ CPU [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**โมดูล:** `AutoDock-vina/1.2.5` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] verify: `module -t avail AutoDock-vina`
script ในหน้าโหลด `module load AutoDock-vina` โดยไม่ระบุเวอร์ชัน ให้ระบุ `/1.2.5` (หรือเวอร์ชันที่เห็นจริง) เพื่อให้ผลซ้ำได้ [ของเรา / ours]

**Input:** receptor/ligand `.pdbqt` + config กล่องค้นหา (ดู https://autodock-vina.readthedocs.io) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
บนเครื่องมี `/project/common/AutoDock-vina` [อ่านสดแล้ว / read live] (หน้าไม่ได้พูดถึง) verify: `ls /project/common/AutoDock-vina`

**job ที่หน้าให้ไว้:** `-p compute` **[เสียเงิน / PAID]**, `-N 1 --cpus-per-task=16 -t 2:00:00`, `module purge; module load AutoDock-vina`,
`vina --cpu $SLURM_CPUS_PER_TASK --receptor 1iep_receptor.pdbqt --ligand 1iep_ligand.pdbqt --config 1iep_receptor_vina_box.txt --exhaustiveness=32 --out 1iep_ligand_vina_out.pdbqt`
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**แบบฟรี:** `-p compute-limited -A <project>` ผ่าน `free-sbatch` [ของเรา / ours]
- คัดกรองหลาย ligand: ใช้ job array (`MaxArraySize` 1001 [อ่านสดแล้ว / read live]) หรือหลาย `vina` ในงานเดียว แทนการยิงงานเล็กทีละงาน
  เพราะ `compute-limited` รันพร้อมกันได้แค่ 5 งานต่อบัญชี [ของเรา / ours] verify: `scontrol show config | grep -i MaxArraySize`

## Computer-Aided Engineering (CAE) (p.259883140)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259883140 · แก้ล่าสุด / modified 2023-02-19 · อ่าน / read 2026-12-15

หน้าสารบัญเปล่า ใต้หน้านี้มี OpenFOAM, FDS, ParaView (อยู่ในไฟล์นี้ทั้งหมด) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## FDS (p.298221621)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/298221621 · แก้ล่าสุด / modified 2026-10-26 · อ่าน / read 2026-12-15

Fire Dynamics Simulator (LES ของควันและความร้อนจากไฟ) ของ NIST, open source [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**โมดูล** (MPI + OpenMP ทั้งคู่): `FDS/6.11.1-cpeIntel-23.09`, `FDS/6.8.0-cpeIntel-23.09` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `module -t avail FDS`
- script ในหน้าโหลด `FDS/6.8.0-cpeIntel-23.03` ซึ่งไม่ตรงกับตาราง (`-23.09`) ให้ใช้ชื่อที่ `module -t avail FDS` แสดงจริง [ของเรา / ours]
- โมดูลนี้ใช้ toolchain Intel; Update Notice #2/2026 บอกว่ามีปัญหากับ `intel/2025.1` แต่ตรวจโปรแกรมส่วนกลางแล้ว
  [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ถ้าเจอ `OFI fi_getinfo() failed` ดูวิธีสลับ libfabric ในหัวข้อ VASP ด้านบน [ของเรา / ours]
- ไม่มี `/project/common/FDS` [อ่านสดแล้ว / read live]; ไฟล์ input `.fds` ต้องเตรียมเอง (https://fdstutorial.com/, https://pages.nist.gov/fds-smv/)

**job ที่หน้าให้ไว้ (`submitFDS.sh`):** `-p compute` **[เสียเงิน / PAID]**, `-N 1 --ntasks-per-node=32 --cpus-per-task=2 -t 5-00:00:00`,
`module purge; module load FDS/...`, `export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}`, `ulimit -s unlimited`, `srun fds ${INPUT_FILE} 2>&1`;
`ntasks-per-node` x `cpus-per-task` ต้องไม่เกิน 128; log อยู่ใน `slurm-<jobid>.out` (`tail slurm-<jobid>.out`)
[จากคู่มือ ยังไม่ได้ลอง / guide, untried] จำนวน MPI process ของ FDS ปกติเท่ากับจำนวน `&MESH` ใน input (ความรู้ทั่วไปของ FDS) [ของเรา / ours]

**แบบฟรี:** `-p compute-limited`, `-t` ไม่เกิน `1-00:00:00`, `-A <project>`, ส่งผ่าน `free-sbatch`; งานยาวกว่านั้นใช้ restart ของ FDS
(`RESTART=.TRUE.` + `DT_RESTART` ใน `&MISC`/`&DUMP`) ต่องานเป็นสาย [ของเรา / ours]

## OpenFOAM (p.312442881)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/312442881 · แก้ล่าสุด / modified 2026-10-26 · อ่าน / read 2026-12-15

CFD open source (GPL v3) ไม่ต้องขอสิทธิ์ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**โมดูล** (MPI อย่างเดียว) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

| โมดูล | ที่มา | หมายเหตุ |
|---|---|---|
| `OpenFOAM/v2512-cpeCray-23.03` | openfoam.com | มีเครื่องมือมากกว่า |
| `OpenFOAM/v2212-cpeCray-23.03` | openfoam.com | มีเครื่องมือมากกว่า (ตัวที่ script ตัวอย่างใช้) |
| `OpenFOAM/10-cpeCray-23.03` | openfoam.org | เร็วกว่านิดหน่อย |

นอกจากนี้มี `Gmsh/4.12.2-cpeCray-23.03-NoGUI` (สร้าง mesh) และ `ParaView/5.12.1-cpeCray-23.03-NoGUI` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `module -t avail OpenFOAM` · `module -t avail Gmsh` · `module -t avail ParaView`
บนเครื่องมี `/project/common/OpenFOAM` [อ่านสดแล้ว / read live] (หน้าไม่ได้พูดถึง) verify: `ls /project/common/OpenFOAM`

**Case directory:** หลัง `module load OpenFOAM/...` ตัวอย่างอยู่ใน `$FOAM_TUTORIALS` ก๊อปมาไว้ที่ตัวเองก่อน `cp -r $FOAM_TUTORIALS .`
[จากคู่มือ ยังไม่ได้ลอง / guide, untried] (การ `module load` + `cp` บน frontend ทำได้ แต่ `blockMesh`/solver ต้องอยู่ใน job [ของเรา / ours])

**job สองแบบที่หน้าให้ไว้** (`-p compute` **[เสียเงิน / PAID]**, `--nodes=1 --ntasks-per-node=32 -t 5-00:00:00`, `module purge`,
`module load OpenFOAM/v2212-cpeCray-23.03`, `ulimit -s unlimited`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- จำนวน task ทั้งหมด (node x ntasks-per-node) ต้อง ≥ จำนวน subdomain ใน `system/decomposeParDict` ; `ntasks-per-node` ≤ 128
- แบบ I (RunFunctions): `source $WM_PROJECT_DIR/bin/tools/RunFunctions` แล้ว `runApplication surfaceFeatureExtract`,
  `runApplication blockMesh`, `runApplication snappyHexMesh -overwrite`, `runApplication decomposePar`, `runParallel renumberMesh -overwrite`,
  `runParallel checkMesh`, `runParallel $(getApplication)`, `runApplication reconstructPar` (ได้ log แยกทีละขั้น; แนะนำให้มี renumberMesh และ checkMesh)
- แบบ II (คำสั่งตรง): `cp -r ./0.orig ./0`; ขั้นที่รันขนานไม่ได้ใช้ `srun -N1 -n1 <cmd> 2>&1` (surfaceFeatureExtract, blockMesh,
  snappyHexMesh -overwrite, decomposePar -copyZero, reconstructPar); ขั้นขนานใช้ `srun <cmd> -parallel` (renumberMesh -overwrite, checkMesh, `xxxFoam`)
- คู่มือของแต่ละคำสั่ง: `<command> -help` หรือ `-help-full`; log หลักอยู่ใน `slurm-<jobid>.out`

**แบบฟรี:** `-p compute-limited`, `-t` ไม่เกิน 1 วัน, `-A <project>`, ส่งผ่าน `free-sbatch`; ตั้ง `writeInterval` ใน `controlDict`
ให้มีผลลัพธ์ระหว่างทาง แล้วรันต่อจากเวลาล่าสุดในงานถัดไป (`startFrom latestTime`) [ของเรา / ours]

**ข้อควรรู้** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- Out of memory (`slurmstepd: error: Detected ... oom-kill event(s)`): เพิ่ม RAM ต่อ process ด้วย `--cpus-per-task`
  (`--ntasks-per-node=64 --cpus-per-task=2` = 3,800 MiB ต่อ process; `--ntasks-per-node=32 --cpus-per-task=4` = 7,600 MiB);
  ถ้าต้องการเกิน 7,600 MiB ใช้ memory node (`-p memory` **[เสียเงิน / PAID]** → `-p memory-limited`, ฟรี, 2 วัน, 2 node [อ่านสดแล้ว / read live])
  โดยไม่ระบุ `--cpus-per-task` ได้ 32,000 MiB ต่อ process
  verify: `scontrol show partition memory-limited -o`
- floating-point exception trapping ปิดไว้เป็นค่าเริ่มต้น เปิดด้วย `export FOAM_SIGFPE=true`
- คอมไพล์ solver/library เอง: ใช้ `FOAM_USER_APPBIN` / `FOAM_USER_LIBBIN` แทน `FOAM_APPBIN`, `FOAM_SITE_APPBIN`, `FOAM_LIBBIN`,
  `FOAM_SITE_LIBBIN` ไม่งั้นจะ permission denied; v2212 ตั้ง path เองได้ด้วย `$WM_PROJECT_DIR/bin/tools/change-userdir.sh`
- ดูผลด้วย ParaView: ต้องมีไฟล์ว่าง `.foam` (เช่น `touch case.foam`) ใน case directory; เลือก Label Size **32 bit** และ Scalar Size
  **64 bit** สำหรับ case ที่รันบน LANTA (เลือกผิดจะได้จอดำ); เปิด case ใหญ่แล้วขึ้น "Not responding" ให้ดู progress bar ก่อนกดอะไร

## ParaView (p.569442305)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/569442305 · แก้ล่าสุด / modified 2026-02-13 · อ่าน / read 2026-12-15

โปรแกรม visualization สำหรับข้อมูลใหญ่ ใช้ได้สองแบบ: (I) client-server ให้ GUI บนเครื่องผู้ใช้ต่อกับ `pvserver` ที่รันเป็น job บน LANTA
(II) `pvbatch` รัน Python script แบบไม่มี GUI [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**โมดูล:** `ParaView/5.12.1-cpeCray-23.03-NoGUI` มี `pvserver`, `pvbatch`, `pvpython`; render ด้วย CPU (OSMesa), MPI + OpenMP
[จากคู่มือ ยังไม่ได้ลอง / guide, untried] verify: `module -t avail ParaView` · `module spider ParaView/5.12.1-cpeCray-23.03-NoGUI`
ตัวอย่าง pvbatch อยู่ที่ `/project/common/ParaView/PVBatch/` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] verify: `ls /project/common/ParaView/PVBatch/`

### I. Remote visualization (`pvserver` + GUI บนเครื่องผู้ใช้)

**สิ่งที่ผู้ใช้ต้องมีบนเครื่องตัวเอง:** ParaView **เวอร์ชันเดียวกับ server** (5.12.1) จาก https://www.paraview.org/download/ ;
Windows ต้องมี PuTTY (`plink.exe`) ด้วย; ไฟล์ตั้งค่า `.pvsc` ดาวน์โหลดจากหน้าคู่มือ (มีแบบ Linux/macOS ใช้ xterm + ssh และแบบ Windows
ใช้ plink) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/569442305

**ขั้นที่ 1: ส่ง job `pvserver`** หน้าใช้ `-p compute-devel` **[เสียเงิน / PAID]** `-N 1 --ntasks-per-node=16 --cpus-per-task=8 -t 02:00:00`
[จากคู่มือ ยังไม่ได้ลอง / guide, untried] โครง script:
1. บรรทัดแรกหลัง `#SBATCH` เรียก `/lustrefs/disk/utils/extras/bin/mymonitor --catch 'Client connected.' --missing --check-once --verbose`:
   ถ้า 10 นาทีแรก (ค่าเริ่มต้น) ไม่มี client ต่อเข้ามา มันจะ `scancel` งานเอง (กันงานค้างกินเวลา)
   verify: `ls -l /lustrefs/disk/utils/extras/bin/mymonitor`
2. `module purge; module load ParaView/5.12.1-cpeCray-23.03-NoGUI`
3. สุ่ม `PV_TOKEN=$(shuf -n 1 -i 1-9999)` (Connect ID) และ `PV_PORT=$(shuf -n 1 -i 10000-49151)` แล้วพิมพ์ username,
   `${SLURMD_NODENAME}` (head node), Connect ID, port ลง output ของ job
4. `export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}` แล้ว
   `srun -n${SLURM_NTASKS} -c${SLURM_CPUS_PER_TASK} --unbuffered pvserver --mpi --force-offscreen-rendering --hostname=${SLURMD_NODENAME} --connect-id=${PV_TOKEN} --server-port=${PV_PORT} 2>&1`

แบบฟรี: เปลี่ยนเป็น `#SBATCH -p compute-limited` และ `-A <project>` แล้วส่งผ่าน `free-sbatch` (ยังได้ 2 ชั่วโมงตามที่ตั้ง) [ของเรา / ours]

**ขั้นที่ 2: อ่าน output** `cat slurm-<jobid>.out` จะเห็น head node, Connect ID (4 หลัก), Server port (5 หลัก) และต้องรอจนขึ้น
`Waiting for client...` / `Connection URL: cs://<node>:<port>` ก่อน (อาจใช้ 2-3 นาที); คำเตือน `omp_set_nested` และ `CRAYBLAS` ไม่ต้องสนใจ
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**ขั้นที่ 3: ต่อจาก GUI บนเครื่องผู้ใช้** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. เปิด ParaView 5.12.1 กดไอคอน Connect; ครั้งแรกกด "Load Servers" เลือกไฟล์ `.pvsc` ที่ดาวน์โหลดมา
2. เลือก LANTA กด "Connect" แล้วกรอก head node, Connect ID, port จากขั้นที่ 2 กด OK
3. จะมีหน้าต่างให้พิมพ์รหัสผ่าน SSH และรหัสจาก Authenticator (Windows กด Enter อีกครั้งหลังกรอก) ข้อความ "Not Responding" ไม่ต้องสนใจ
4. ต่อสำเร็จเมื่อชื่อ pipeline ด้านซ้ายเปลี่ยนเป็น LANTA; หน้าต่างสถานะจะแสดงเวลาที่เหลือของ job
5. เลิกใช้: กด Disconnect หน้าต่างสถานะปิดเองภายใน 10 วินาที (Windows กดปุ่มใดก็ได้) แล้วเช็กว่า job จบแล้วจริงด้วย `myqueue`

- ขั้นที่ 3 เป็นสิ่งที่**ผู้ใช้ทำเองบนเครื่องตัวเอง** (GUI + พิมพ์รหัสผ่านและรหัสจาก Authenticator เอง) agent ทำแทนไม่ได้และไม่ควรทำ;
  agent ช่วยเตรียม script, ส่ง job, อ่าน output บอกค่า node/ID/port ให้ และ `scancel` เมื่อเลิกใช้ [ของเรา / ours]
- `.pvsc` ใช้การ login ด้วยรหัสผ่าน + รหัสจาก Authenticator ตามปกติ ไม่ต้องใช้ SSH key; ถ้าผู้ใช้อยากใช้ key นั่นเป็นทางเลือกของผู้ใช้เอง
  ผ่านหน้าของ ThaiSC agent ไม่สร้าง ไม่ติดตั้ง ไม่ใช้ key เอง (SKILL.md §6g) [ของเรา / ours]
- ในสคริปต์ `myqueue` เป็นแค่ alias ของ login shell ใช้ `squeue -u $USER` แทน [อ่านสดแล้ว / read live] verify: `squeue -u $USER`
- job `pvserver` ที่ต่อแล้วแต่ไม่ได้ใช้ยังกินเวลา node; บน partition เสียเงินมันคิด SHr ตลอดเวลาที่เปิด ปิดทันทีที่เลิกใช้ [ของเรา / ours]
- เปิดไฟล์ใหญ่แล้วขึ้น "Not responding" ให้รอดู progress bar 2-5 นาที; เปิดได้แต่ไม่เห็นอะไรให้ปรับขนาด scale และกล้อง;
  แนะนำให้เลือกชนิดไฟล์เองก่อนเปิด [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

### II. `pvbatch` (Python ไม่มี GUI)

[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. สร้าง script ต้นแบบจาก GUI: Tools → Start Trace ทำงานตามปกติจน render ภาพ แล้ว Tools → Stop Trace บันทึก script
   (ทำบน ParaView เครื่องผู้ใช้กับข้อมูลชุดเล็กได้) แล้วแก้ให้ render หลายภาพในรอบเดียว; ตัวอย่างก่อน/หลังแก้อยู่ที่ `/project/common/ParaView/PVBatch/`
2. job (`submitPVBatch.sh`): หน้าใช้ `-p compute-devel` **[เสียเงิน / PAID]** `-N 1 --ntasks-per-node=4 --cpus-per-task=2 -t 02:00:00`,
   `module purge; module load ParaView/5.12.1-cpeCray-23.03-NoGUI`, `export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}`,
   `srun -n${SLURM_NTASKS} -c${SLURM_CPUS_PER_TASK} --unbuffered pvbatch --mpi --force-offscreen-rendering <your-python-script>`
3. เจอ oom-kill: เพิ่ม `--cpus-per-task`, `--ntasks-per-node` หรือใช้ memory partition; render ภาพมากให้ขยาย `-t`

แบบฟรี: `-p compute-limited -A <project>` ผ่าน `free-sbatch`; memory partition → `memory-limited` [ของเรา / ours]
ห้ามรัน `pvbatch`/`pvpython` กับข้อมูลจริงบน frontend [ของเรา / ours]

อ่านเพิ่ม: https://docs.paraview.org/en/latest/ (UsersGuide, visualizingLargeModels, parallelDataVisualization, pvbatch tutorials)
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
