# Compiler, MPI และการติดตั้ง software เอง (Compilers, MPI and software installation)

ไฟล์นี้ย่อเนื้อหาจากหน้าคู่มือทางการของ ThaiSC (ไม่ใช่เอกสารทางการ) อ่านเมื่อ 2026-12-15 ความหมายของป้าย `[...]` ดูที่ [`README.md`](README.md) ในโฟลเดอร์เดียวกัน

หน้าที่อยู่ในบทนี้: Software installation guideline (Cray PE, compiler wrapper, build tools, job script, srun), Local module & EasyBuild, ตัวอย่าง MiniWeather, หน้าสรุป flag ของ Intel C/C++ และ Intel Fortran, หน้า Compiler and Toolchain (ว่าง) พื้นฐานคำสั่ง module อยู่ใน [`modules-software.md`](modules-software.md)

**ก่อนอ่านต่อ: สิ่งที่หน้าคู่มือในบทนี้เขียนไว้แต่เก่าแล้ว** (สรุปรวม รายละเอียดอยู่ในแต่ละหัวข้อ)

| หน้าเขียน | ตอนนี้ (2026-12-15) | ป้าย |
|---|---|---|
| CPE ล่าสุด 25.03, ชุด login มี `xpmem` | `cpe/26.03` เป็น default (cce 21.0.0, cray-mpich 9.1.0, PrgEnv-cray 8.7.0) ไม่มี `xpmem` | [อ่านสดแล้ว / read live] |
| มี `PrgEnv-nvhpc` | ยังเห็นใน `module avail` (8.3.3, 8.4.0) แต่ใช้ไม่ได้ตั้งแต่อัปเดต 2025 ให้ใช้ `PrgEnv-nvidia` | [อ่านสดแล้ว / read live] (module มีอยู่) + [จากคู่มือ ยังไม่ได้ลอง / guide, untried] (เสีย, Update Notice #1/2025) |
| มี module `cudatoolkit` | เปลี่ยนชื่อเป็น `cuda` (Update Notice #1/2025) | [จากคู่มือ ยังไม่ได้ลอง / guide, untried] |
| `libfabric (2)` | `libfabric/1.22.0` ถูกลบ (Update Notice #2/2026); default ตอน login คือ `libfabric/2.3.1` | [จากคู่มือ ยังไม่ได้ลอง / guide, untried] + [อ่านสดแล้ว / read live] |
| CUDA 10.2 ถึง 12.6, driver 565.57.01 (CUDA ≤ 12.7) | `cuda` 10.2 11.0 11.7 11.8 12.0 12.6 12.9 13.0 (default 13.0), driver 580.65.06 = CUDA 13.0, `cuda-compat/13.0`, `13.3` | [อ่านสดแล้ว / read live] |
| Slurm 24.05 | Slurm 25.05.4 | [อ่านสดแล้ว / read live] |
| EasyBuild ต้องใช้ 4.7.0 | มี 4.7.0, 4.9.4, 5.2.0; `module load EasyBuild` เฉย ๆ ได้ 5.2.0 | [อ่านสดแล้ว / read live] |
| `intel/2025.1` ใช้ได้ปกติ | มีปัญหาที่รู้แล้ว (Update Notice #2/2026) ดูหัวข้อ Software installation guideline | [จากคู่มือ ยังไม่ได้ลอง / guide, untried] |
| ทดสอบบน `compute-devel` / `gpu-devel` "at most two nodes" | ทั้งสอง partition **[เสียเงิน / PAID]**; `compute-devel` มี 5 node ไม่จำกัด node ต่อ job | [อ่านสดแล้ว / read live] |

verify: `module -t avail cpe` · `module -t avail PrgEnv-nvhpc` · `module -t avail cuda` · `module -t avail libfabric` · `module -t avail EasyBuild` · `sinfo --version` · `scontrol show partition compute-devel -o`

---

## Compiler and Toolchain (p.259850324)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259850324 · แก้ล่าสุด / modified 2023-02-19 · อ่าน / read 2026-12-15

หน้าว่าง (parent ใต้ Application software) ไม่มีเนื้อหา เนื้อหาจริงเรื่อง compiler และ toolchain อยู่ในหน้า Software installation guideline และหน้า Intel สองหน้าด้านล่าง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

---

## Software installation guideline (p.383582209)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/383582209 · แก้ล่าสุด / modified 2025-06-19 · อ่าน / read 2026-12-15

หน้าหลักเรื่องการเตรียม environment, build และรัน software ที่ติดตั้งเอง ฉบับย่อภาษาอังกฤษพร้อมบรรทัด `> Live check` อยู่ที่ [`../reference-official-guide.md`](../reference-official-guide.md) §2.7 ด้านล่างเป็นสิ่งที่ agent ต้องใช้จริง

### 1. เลือกทางเตรียม environment

มีสามทาง เลือกทางเดียวต่อ software อย่าผสม: (1) ติดตั้งเอง (หน้านี้) (2) conda env (3) container (Apptainer) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
หน้านี้ชี้ไปที่ "Mamba / Miniconda3" สำหรับ conda: **[หน้าเก่า / OUTDATED]** module `Miniconda` ไม่มีแล้ว ใช้ `Miniforge3/25.3.0-3` (หรือ `Mamba/23.11.0-0`) และ channel ได้แค่ `conda-forge` / `bioconda` [อ่านสดแล้ว / read live] รายละเอียดที่ `../SKILL.md` §5, §6d
verify: `module -t avail Miniforge3` · `module -t avail Mamba`

### 1.1 HPE Cray Programming Environment (CPE / PrgEnv)

LANTA เป็น HPE Cray EX; ใช้ Cray PE เป็นหลักเพราะเข้ากับเครือข่าย Slingshot ชุด compiler เลือกผ่าน `PrgEnv-*` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:

| Module | Compiler | หมายเหตุจากหน้า |
|---|---|---|
| `PrgEnv-cray` | Cray CCE | โหลดให้ตอน login |
| `PrgEnv-gnu` | GCC | |
| `PrgEnv-intel` | Intel oneAPI + MKL (`${MKLROOT}` ถูกตั้งให้) | ใช้ Intel Classic อย่างเดียว: `module swap intel intel-classic` |
| `PrgEnv-nvidia` | NVIDIA HPC SDK (`${NVIDIA_PATH}`) | "No CUDA" ต้องโหลด `cuda` เพิ่ม |
| `PrgEnv-aocc` | AMD AOCC (`${AOCC_PATH}`) | ไม่มี AOCL |

PrgEnv ที่มีจริง: aocc/cray/gnu/intel/nvidia แต่ละตัวมี 8.3.3, 8.4.0, 8.6.0, 8.7.0 [อ่านสดแล้ว / read live]
verify: `module -t avail PrgEnv-gnu` · `module -t avail PrgEnv-nvidia`

- เปลี่ยนชุด: `module swap PrgEnv-cray PrgEnv-<x>`; ล้างหมด: `module purge`; กลับ default: `module reset` (หรือ `module restore`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  บรรทัดแรกของ job ใช้ตัวไหน: กฎเดียวอยู่ที่ [`modules-software.md`](modules-software.md) (`module purge` แล้วโหลดครบทั้งชุดรวม toolchain; `module reset` เฉพาะโปรแกรมที่ build ด้วยชุดตอน login โดยไม่โหลด toolchain) [ของเรา / ours]
- เช็ค compiler ที่อยู่ข้างใต้: `cc --version`, `CC --version`, `ftn --version` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- **`PrgEnv-nvhpc` [หน้าเก่า / OUTDATED]**: ตารางในหน้า (ป้าย [06/2025]) ยังมี `PrgEnv-nvhpc` ตั้งแต่ Update Notice #1/2025 มันใช้ไม่ได้ ให้ใช้ `PrgEnv-nvidia` แทน (module ยังโผล่ใน `module avail` อย่าหลงโหลด) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- **`cudatoolkit` [หน้าเก่า / OUTDATED]**: ตารางมี `cudatoolkit (2)` ใต้ `/opt/cray/modulefiles` ถูกเปลี่ยนชื่อเป็น `cuda` แล้ว script เก่าที่ `module load cudatoolkit` ต้องแก้ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- **`libfabric` [หน้าเก่า / OUTDATED]**: `libfabric/1.22.0` ถูกลบใน Update Notice #2/2026 job ที่โหลดชื่อนี้จะล้ม ใช้ตัวที่ `module -t avail libfabric` แสดง (default ตอน login `libfabric/2.3.1`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] + [อ่านสดแล้ว / read live]
  verify: `module -t avail libfabric`
- **ชุด default ตอน login [หน้าเก่า / OUTDATED]**: หน้าเขียน "PrgEnv-cray, CCE, perftools-base, xpmem, craype-x86-milan" ตอนนี้ 9 ตัว ไม่มี xpmem (ดู [`modules-software.md`](modules-software.md)) [อ่านสดแล้ว / read live]

### GPU (CUDA)

- โหลด `cuda/<version>` เพิ่มเพื่อใช้ GPU หน้าบอกว่ามี 10.2, 11.0, 11.7, 11.8, 12.0, 12.6 และ driver 565.57.01 (CUDA ≤ 12.7) **[หน้าเก่า / OUTDATED]**: ตอนนี้มี `cuda/` 10.2 11.0 11.7 11.8 12.0 12.6 12.9 13.0 (default 13.0), driver บน GPU node 580.65.06 = CUDA 13.0, และ `cuda-compat/13.0`, `cuda-compat/13.3` (ทำให้โปรแกรมที่ build กับ CUDA ถึง 13.3 รันได้) [อ่านสดแล้ว / read live]
  verify: `module -t avail cuda` · `module -t avail cuda-compat` · verify: inside a job: `nvidia-smi`
- CUDA 12 ใช้คู่กับ `cray-mpich/8.1.27` ขึ้นไปเท่านั้น (ตอนนี้ default `cray-mpich/9.1.0` ผ่านเงื่อนไขนี้) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] + [อ่านสดแล้ว / read live]
  verify: `module -t avail cray-mpich`
- compile `.cu` แบบ cross-compile อาจต้องใช้ `nvcc -ccbin cc`; flag OpenACC / OpenMP offload ของแต่ละ compiler ต้องใส่เอง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- **`PrgEnv-nvidia` + `cuda/12.X` หลังอัปเดต 2026**: Update Notice #2/2026 รายงานว่าโปรแกรมที่ build แบบนี้ล้มตอนรันด้วย `error while loading shared libraries: libcudart.so.13` เพราะ `libmpi_gtl_cuda.so.0` ไปหยิบจาก `/opt/cray/pe/lib64/` (ตัวที่ต้องการ CUDA 13) ทางแก้: ใน job script หลังบรรทัด module ใส่ `export LD_LIBRARY_PATH=$CRAY_LD_LIBRARY_PATH:${LD_LIBRARY_PATH}` ซึ่งเป็นบรรทัดเดียวกับที่หน้านี้แนะนำให้ใช้ "pin" CPE version (หัวข้อ CPE version ด้านล่าง) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1817706497

### Build target (craype-targets)

| Module | Target | หมายเหตุ |
|---|---|---|
| `craype-x86-milan` | AMD EPYC Milan (CPU ทุก node) | โหลดให้ตอน login |
| `craype-accel-nvidia80` | NVIDIA A100 (sm_80) | โหลด **หลัง** module `cuda` (11.0 ขึ้นไป) |

[จากคู่มือ ยังไม่ได้ลอง / guide, untried] มี `craype-x86-milan-x` ด้วย (หน้าไม่ได้พูดถึง) [อ่านสดแล้ว / read live]
verify: `module -t avail craype-x86-milan` · `module -t avail craype-accel-nvidia80`

- โหลด target แล้ว wrapper `cc`/`CC`/`ftn` จะเติม `-march`, `-mtune`, `-hcpu`, `-haccel`, `-tp`, `-gpu` ให้เอง ดูได้ด้วย `cc --version -craype-verbose` อย่าใส่ flag เครื่องเอง (`-march=...`, `-xHost`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ถ้าไม่ได้โหลด `craype-x86-milan` จะเห็นคำเตือน `No supported cpu target is set, CRAY_CPU_TARGET=x86-64 will be used.` (ได้โค้ดที่ไม่ optimize สำหรับ Milan) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

### Cray-optimized libraries (cray-*)

library `cray-*` ใช้ได้หลังโหลด PrgEnv และบางตัวต้องโหลด dependency ก่อน เช่น NetCDF ต้องมี HDF5 ก่อน ตัวอย่างในหน้า (PrgEnv-intel + NetCDF) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:

```bash
module purge
module load craype-x86-milan
module load PrgEnv-intel
module load cray-hdf5-parallel
module load cray-netcdf-hdf5parallel
module list
```

หมายเหตุ [ของเรา / ours]: ตัวอย่างนี้ไม่ระบุ version จึงได้ตัวล่าสุด ใน job จริงให้ใส่ version ทุกตัว; และ Update Notice #2/2026 บอกว่า `cray-hdf5-parallel/1.14.3.5` ใช้กับ `PrgEnv-intel/8.X.X` + `intel/2025.1` ไม่ได้แล้ว (ดู "intel/2025.1" ด้านล่าง)
verify: `module spider cray-netcdf-hdf5parallel` · `module spider cray-hdf5-parallel`

### CPE version และ CPE toolchain

- เพื่อให้ผลเหมือนเดิมหลังอัปเดตระบบ ให้ pin CPE ด้วย `cpe/<version>` หรือ `cpe-cuda/<version>` ไม่งั้นได้ตัวล่าสุด และเพื่อ pin ตอนรันจริงให้ใส่หลังโหลด `cray-*` ครบ: `export LD_LIBRARY_PATH=${CRAY_LD_LIBRARY_PATH}:${LD_LIBRARY_PATH}` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `cpe` มี 22.12, 23.03, 23.09, 25.03, 26.03 (default 26.03); `cpe-cuda` มีแค่ 22.12, 23.03, 23.09 [อ่านสดแล้ว / read live]
  verify: `module -t avail cpe` · `module -t avail cpe-cuda`
- CPE toolchain = ชุด `craype-x86-milan` + `PrgEnv-<compiler>` + `cpe/<version>` รวมเป็น module เดียว ใช้กับ EasyBuild และ module ของ ThaiSC ส่วนใหญ่ build ด้วยชุดนี้ ตารางในหน้า (มิ.ย. 2025) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:

| Toolchain | ข้างใน (ตามหน้า) |
|---|---|
| `cpeGNU/23.03` | GCC 11.2.0 + cray-mpich/8.1.25 |
| `cpeCray/23.03` | CCE 15.0.1 + cray-mpich/8.1.25 |
| `cpeIntel/23.03` | เลิกใช้และซ่อนแล้ว จะถูกลบ |
| `cpeIntel/23.09` | Intel 2023.1.0 + cray-mpich/8.1.27 |
| `cpeGNU/25.03` | GCC 14.2 + cray-mpich/8.1.32 |
| `cpeCray/25.03` | CCE 19.0.0 + cray-mpich/8.1.32 |
| `cpeIntel/25.03` | Intel 2025.1 + cray-mpich/8.1.32 |

  ที่เห็นจริง: `cpeCray` 23.03/25.03, `cpeGNU` 23.03/25.03, `cpeIntel` 23.09/25.03 (23.03 ซ่อน) **ยังไม่มี toolchain 26.03** ทั้งที่ default CPE เป็น 26.03 แล้ว อย่าเขียน `cpeCray/26.03` [อ่านสดแล้ว / read live] ส่วนประกอบข้างในแต่ละ toolchain ยังไม่ได้เช็คสด [ของเรา / ours]
  verify: `module -t avail cpeCray` · `module -t avail cpeGNU` · `module -t avail cpeIntel` · `module show cpeGNU/25.03`
- **`intel/2025.1` (ใน `cpeIntel/25.03`) [หน้าเก่า / OUTDATED]**: Update Notice #2/2026 ระบุปัญหา: `cray-hdf5-parallel/1.14.3.5` ใช้กับ `PrgEnv-intel/8.X.X` + `intel/2025.1` ไม่ได้แล้ว (โปรแกรมเก่าอาจหา library เองได้จาก `/opt/cray/pe/lib64/`, ถ้าไม่ได้ให้เติม path ของ hdf5-parallel 1.14.3.9 ใน `LD_LIBRARY_PATH`); และโปรแกรม MPI ที่ build ด้วย Intel อาจล้มตอน `MPI_Init` ด้วย `OFI fi_getinfo() failed` ทางแก้ในหน้านั้น: `module load PrgEnv-intel/8.6.0`, `module -q swap libfabric/2.3.1 libfabric/1.15.2.0`, `module unload cray-libsci` ตัวอย่างในหน้าเป็น VASP แต่กลไกเดียวกันกับโปรแกรม Intel+MPI อื่น [จากคู่มือ ยังไม่ได้ลอง / guide, untried] (ข้อสรุปว่าใช้กับโปรแกรมอื่นด้วยเป็นของเรา [ของเรา / ours])
  verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1817706497 · `module -t avail libfabric` · `module -t avail intel`

### ThaiSC modules

- module ของ ThaiSC อยู่ path เดียว ไม่มี hierarchy; `module overview` ดูสรุป, `module help <name>` / `module spider <name>` ดูรายละเอียด หน้ามีรายการ `module overview` ยาว (ADIOS2 ถึง zstd รวม GROMACS, OpenFOAM, WRF, VASP, Gaussian, QuantumESPRESSO, PETSc, Boost, CMake, Miniforge3, Mamba, Apptainer, nccl, aws-ofi-nccl ...) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] รายการนั้นเป็นภาพ ณ มิ.ย. 2025 ให้ถามเครื่องเสมอ [ของเรา / ours]
  verify: `module overview`
- ตัวอย่างดูว่า module ตั้ง path อะไร: `module purge; module load Boost/1.81.0-cpeGNU-23.03; echo ${CPATH}; echo ${LIBRARY_PATH}; echo ${LD_LIBRARY_PATH}; echo ${EBROOTBOOST}` (`EBROOT<NAME>` คือที่ติดตั้งของ module EasyBuild) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module spider Boost/1.81.0-cpeGNU-23.03`

### 2.1 Compiler wrapper (cc, CC, ftn)

| Wrapper | ภาษา | ใช้แทน |
|---|---|---|
| `cc` | C | `mpicc`, `mpiicx` |
| `CC` | C++ | `mpic++`, `mpiicpx` |
| `ftn` | Fortran | `mpif90`, `mpiifx` |

[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- wrapper มีหลังโหลด `PrgEnv-*` หรือ CPE toolchain และส่ง include / library / `-l` ของ `cray-*` ที่โหลดอยู่ให้ compiler เอง ไม่ต้องใส่ `-I`, `-L`, `-lnetcdf` เอง ควรใช้ wrapper เสมอเมื่อ build โปรแกรม MPI กับ `cray-mpich` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `-craype-verbose` แสดงคำสั่งจริงที่รัน; `<wrapper> --cray-print-opts=all` แสดงสิ่งที่จะเติม; คู่มือ: `man cc`, `cc --help` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- library ของ ThaiSC (EasyBuild) เติม path ไว้ใน `CPATH`, `LIBRARY_PATH`, `LD_LIBRARY_PATH` แต่ `-l<lib>` ต้องใส่เอง (build tool มักทำให้) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- โปรแกรม serial: `module swap craype-network-ofi craype-network-none` เพื่อไม่ต้องพึ่ง libfabric ตอนรัน [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ตัวอย่าง HelloWorld (MPI + OpenMP) ในหน้า: `module reset`, `cc -craype-verbose -o hello.exe HelloWorld.c -fopenmp` (C), `CC ... HelloWorld.cpp -fopenmp` (C++), `ftn -craype-verbose -o hello.exe HelloWorld.f90 -h omp` (Fortran กับ CCE; ใน Fortran ถ้าพิมพ์เองให้ใช้ `!$omp` ไม่ใช่ `!\$omp`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- หน้ารันตัวอย่างด้วย `srun -p compute-devel -N1 -n4 -c2 hello.exe` จาก frontend **[เสียเงิน / PAID]** (`compute-devel` คิด SHr) ทางฟรี [ของเรา / ours]: เขียนเป็น batch script แล้วส่งผ่าน guard `free-sbatch` บน `compute-limited`:

```bash
#!/bin/bash
#SBATCH -A <project>
#SBATCH -p compute-limited      # ฟรี (billing weight 0) ส่งผ่าน free-sbatch
#SBATCH -N 1
#SBATCH --ntasks=4
#SBATCH -c 2
#SBATCH -t 00:05:00
#SBATCH -J hello
module reset
export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}
srun ./hello.exe
```

  `compute-limited` ทำงานได้ครั้งละ 5 job ต่อ account (QoS `limitedqueue`) นานสุด 1 วัน สูงสุด 4 node [อ่านสดแล้ว / read live]
  verify: `scontrol show partition compute-limited -o` · `scontrol show partition compute-devel -o`

**ตัวอย่าง MPI 4 node (ฟรี)** [ของเรา / ours] ต่อจาก HelloWorld ข้างบน ใช้กับโปรแกรม MPI ที่ build ด้วย wrapper `cc` / `CC` / `ftn`
บน `compute-limited` (ฟรี สูงสุด 4 node ต่องาน นานสุด 1 วัน [อ่านสดแล้ว / read live]) ส่งผ่าน `free-sbatch` เท่านั้น ยังไม่ได้รันบน LANTA:

```bash
#!/bin/bash
#SBATCH -A <project>
#SBATCH -p compute-limited      # ฟรี (billing weight 0) ส่งผ่าน free-sbatch
#SBATCH -N 4                    # 4 node x 128 core = 512 MPI rank
#SBATCH --ntasks-per-node=128
#SBATCH -c 1
#SBATCH -t 00:30:00             # เริ่มสั้น ๆ ก่อน ทั้งงานจบไม่เกิน 1-00:00:00
#SBATCH -J mpi-4n
#SBATCH -o /project/<project-dir>/<F>/runs/%x-%j.out
module reset                    # build ด้วยชุดตอน login (wrapper cc/CC/ftn ไม่ได้โหลด toolchain): reset (กฎใน modules-software.md)
                                # ถ้า build ด้วย toolchain เช่น cpeGNU/23.09: ใช้ module purge แล้ว module load toolchain นั้นแทน
module load <module>/<version>  # ชุดเดียวกับตอน build ทีละบรรทัด
export OMP_NUM_THREADS=1
srun ./my_mpi_program           # srun เท่านั้น ห้าม mpirun / mpiexec; script รันบน node แรก srun พาไปทุก node
```

- แบบผสม MPI + OpenMP: `--ntasks-per-node=32`, `-c 4`, `export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}` (ผลคูณต้องไม่เกิน 128 ต่อ node)
- ตั้งแต่ Update Notice #1/2025 `--cpus-per-task` ของงานถูกส่งต่อให้ `srun` (p.814219273) ถ้าขึ้น `More processors requested than permitted`
  ให้ใส่ `-c` ให้ `srun` ตรง ๆ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ก่อนส่ง เช็กเพดาน node ของ partition: `scontrol show partition compute-limited -o | grep -o 'MaxNodes=[^ ]*'` แล้วลอง `-N 1` ก่อนหนึ่งงานสั้น ๆ
  งาน 4 node นับเป็นหนึ่งงานใน 5 งานพร้อมกันของ `compute-limited` [ของเรา / ours]
  verify: `scontrol show partition compute-limited -o`

### 2.2 Build tools (make, CMake, Autotools)

- ตั้ง compiler ให้ build tool ใช้ wrapper ก่อน configure: `export CC=cc CXX=CC FC=ftn F77=ftn F90=ftn` แล้วดู option ด้วย `./configure --help` หรือ `cmake -LA <source-dir>` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ต้องกำหนดที่ติดตั้งเสมอ (`--prefix=` หรือ `-DCMAKE_INSTALL_PREFIX=`) เพราะ default `/usr`, `/usr/local` เป็นของ admin ที่แนะนำคือใต้ project เช่น `/project/<project-dir>/<F>/<software>` สมาชิกโครงการอ่านและรันได้ แต่แก้ไม่ได้ [จากคู่มือ ยังไม่ได้ลอง / guide, untried] (ใต้ project ไม่ใช่ home เพราะ home จำกัด 100G และ 600,000 inode [อ่านสดแล้ว / read live]) verify: `myquota`
- ถ้า CMake cache ไม่สะอาดให้บังคับ: `cmake -DCMAKE_C_COMPILER=cc -DCMAKE_CXX_COMPILER=CC -DCMAKE_Fortran_COMPILER=ftn -DCMAKE_INSTALL_PREFIX=<install> ... <source-dir>` แล้วอ่าน output ของ configure ว่าเจอ compiler ถูกตัว [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- จากนั้น `make` (หรือ `make -j <n>`) และ `make install` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] บน frontend ใช้ไม่เกิน `-j8` (ตามเหตุผลของกติกา EasyBuild `--parallel` < 8) งาน build ใหญ่ส่งเป็น job บน `compute-limited` [ของเรา / ours] (กติกาเต็มที่ `../SKILL.md` "LANTA's usage rules" ข้อ 2)
- CMake อาจต้องโหลดตัวใหม่กว่า system: มี `CMake/3.22.1`, `3.26.4`, `3.31.8` [อ่านสดแล้ว / read live]
  verify: `module -t avail CMake`
- ตัวอย่าง libjpeg-turbo 3.0.2 ในหน้า: `module purge; module load cpeCray/23.03; module load NASM/2.16.01; module load CMake/3.26.4`, ดาวน์โหลด tarball ด้วย `wget`, `mkdir build; cd build`, ตั้ง `CC=cc ...`, `cmake -DCMAKE_INSTALL_PREFIX=<parent>/cpeCray-23.03 -G"Unix Makefiles" -DWITH_JPEG8=1 ..`, `make`, `make install`, แล้ว `ln -s ./lib64 ./lib` (แนะนำ) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] การดาวน์โหลดบน frontend ต้องเสร็จใน 5 นาที ไม่งั้นใช้ transfer node [ของเรา / ours] (กฎข้อ 7 ใน `../SKILL.md`)
  verify: `module spider NASM/2.16.01` · `module spider cpeCray/23.03`

### 3. การรัน software (job script)

- software หลักทุกตัวต้องรันบน compute / gpu / memory node ผ่าน `sbatch <job-script>` เท่านั้น `bash job.sh` หรือ `./job.sh` จะรันบน login node (ผิดกติกา) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- Template ของหน้า (5 ส่วน) ใช้ `#SBATCH -p gpu` กับ `-t 5-00:00:00` **[เสียเงิน / PAID]** และ account ตัวอย่าง (ใช้ `-A <project>` แทน) ฉบับฟรี [ของเรา / ours] (partition ฟรียาวสุด 1 วัน):

```bash
#!/bin/bash
#SBATCH -A <project>
#SBATCH -p gpu-limited          # ฟรี ส่งผ่าน free-sbatch; gpu (เสียเงิน) ต้องได้ OK ก่อน
#SBATCH -N 1
#SBATCH --gpus-per-node=4
#SBATCH --ntasks-per-node=4
#SBATCH --cpus-per-gpu=16
#SBATCH -t 1-00:00:00           # ไม่เกิน 1 วันบน -limited; เริ่มให้สั้นที่สุด
#SBATCH -J <JobName>
# 1) module
module purge
module load <name>/<version>    # ชุดเดียวกับตอน build
# 2) path ของ software ที่ติดตั้งเอง
export PATH=<install>/bin:${PATH}
export LD_LIBRARY_PATH=<install>/lib:<install>/lib64:${LD_LIBRARY_PATH}
# export PYTHONPATH=<install>/lib/python3.X/site-packages:${PYTHONPATH}
# 3) ตัวแปร runtime (ถ้าจำเป็น)
# export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}
# 4) รัน
srun <software> <args>
```

  verify: `scontrol show partition gpu-limited -o` · `scontrol show partition gpu -o`
- ข้อความสำคัญในหน้า [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
  - ขอหลาย node: script รันบน node แรกเท่านั้น มีแค่ `srun` ที่กระจายไป node อื่น
  - โหลด module ทุกตัวที่ใช้ตอน build ใน job (ตัวที่ใช้เฉพาะตอน build เช่น CMake, Autotools, binutils ไม่ต้อง) version และ toolchain เดียวกัน
  - อย่าใส่ search path ไว้ใน `~/.bashrc`; ถ้า software มี script init ให้ `source` ใน job แทน
  - error ที่พบบ่อย: `command not found` = `PATH` ผิด; `error while loading shared libraries: libXXX.so` = ขาด module หรือ `LD_LIBRARY_PATH` ผิด; `ModuleNotFoundError` = `PYTHONPATH` ผิด
  - เช็คเบื้องต้นบน frontend ใน `bash` ย่อย: `module purge`, `module load ...`, `export PATH=...`, แล้ว `<exe> --help`, `<exe> --version`, `which <exe>`, `ldd $(which <exe>)`, `exit` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ทำได้แค่คำสั่งสั้น ๆ พวกนี้ ห้ามรันงานคำนวณจริงบน frontend [ของเรา / ours]
- ตัวแปร runtime ที่หน้ายกตัวอย่าง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
  - temp dir: `module load use-local-tmp` (ทดลอง; ตั้ง `${TMPDIR}` ใน job และลบเมื่อจบ job) หรือแบบเก่า `export XXX_TMPDIR=/scratch/<project-dir>/${SLURM_JOBID}` (`use-local-tmp/1.0` โหลดได้เฉพาะใน job ตั้ง `TMPDIR=/nvme_mount/tmp/$SLURM_JOB_USER/$SLURM_JOBID`, ขนาด 787 GB บน GPU node [อ่านสดแล้ว / read live])
  - OpenMP: `OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}`, `OMP_STACKSIZE="32M"`, `OMP_DISPLAY_AFFINITY=true`; ถ้า build ด้วย CCE: `CRAY_OMP_CHECK_AFFINITY=TRUE`
  - MPICH: `MPICH_GPU_SUPPORT_ENABLED=1` (เมื่อต้องการ CUDA-aware MPI), `MPICH_ENV_DISPLAY=1`, `MPICH_RANK_REORDER_DISPLAY=1`, `MPICH_OFI_NIC_VERBOSE=1`, `MPICH_OFI_VERBOSE=1`
  - `ulimit -s unlimited` เมื่อเจอ segfault / stack overflow
- **ใช้ `srun` เปิด MPI process เท่านั้น ห้าม `mpirun`, `mpiexec`, `aprun`** เทียบ option [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:

| | จำนวน process | CPU ต่อ process | process ต่อ node |
|---|---|---|---|
| `srun` | `-n`, `--ntasks` | `-c`, `--cpus-per-task` | `--ntasks-per-node` |
| `mpirun` / `mpiexec` | `-n`, `-np` | `--map-by socket:PE=N` | `--map-by ppr:N:node` |
| `aprun` | `-n` | `-d` | `-N` |

  ถ้าใส่ option ไว้ใน `#SBATCH` แล้ว `srun <exe>` เฉย ๆ ก็พอ โปรแกรมที่ใช้แค่ thread (ไม่ใช่ MPI) รันได้โดยไม่มี srun แต่ต้อง `-N 1` ใช้ทรัพยากรไม่เกินที่ขอ ตัวอย่างการผูก CPU/GPU อยู่ที่ `/project/common/General/check_cpu_binding/` และ `check_gpu_binding/` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] (ทั้งสองมีอยู่จริง [อ่านสดแล้ว / read live]) verify: `ls /project/common/General/`
- **`-c` ส่งต่อให้ srun**: หน้าเขียนว่าหลัง Slurm 24.05 (3 พ.ค. 2025) `--cpus-per-task` ใน `#SBATCH` ถูกส่งต่อให้ `srun` อัตโนมัติ **[หน้าเก่า / OUTDATED]** ตอนนี้ Slurm 25.05.4 [อ่านสดแล้ว / read live]; ผลตาม Update Notice #1/2025: step ที่เป็น MPI ล้วนใน job ที่ขอ `-c` มากกว่า 1 ต้องใส่ `srun -c 1 ...` เอง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `sinfo --version`
- GPU option [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
  - `--gpus-per-node` / `--gpus` แค่ขอ GPU ไม่ผูกกับ task ทุก task บน node เห็น GPU ชุดเดียวกัน (เลขเริ่ม 0) ถ้า software แบ่ง GPU เองไม่ได้ ใช้ `SLURM_LOCALID` ตั้ง `CUDA_VISIBLE_DEVICES` ต่อ task หรือ `torch.cuda.set_device`
  - `--gpus-per-task` / `--ntasks-per-gpu` ผูก GPU กับ task (แต่ละ task เห็นเลข 0 แต่เป็นคนละใบ) HPE เตือนว่าอาจทำ MPI ภายใน node ช้าลงกับ Cray MPICH
  - หน้าใช้ `salloc -p gpu-devel ...` กับ `srun nvidia-smi -L` เพื่อสาธิต **[เสียเงิน / PAID]** ทางฟรี [ของเรา / ours]: ใส่ `srun nvidia-smi -L` หลายแบบใน batch script บน `gpu-limited` `-t 00:05:00` ผ่าน `free-sbatch` แล้วอ่าน output file
  - ใน job ที่ขอ 1 GPU `nvidia-smi` แสดงทั้ง 4 ใบของ node แต่ torch เห็นเฉพาะใบของตัวเอง (`CUDA_VISIBLE_DEVICES`) GPU คือ A100-SXM4-40GB [อ่านสดแล้ว / read live] verify: inside a job: `nvidia-smi`
- ส่ง job: `sbatch job.sh`, `sbatch -J <name> job.sh`, `sbatch -D <case-dir> job.sh` (software ที่ต้องรันใน case directory) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] สำหรับ partition ฟรีให้ส่งผ่าน `free-sbatch` แทน `sbatch` ตรง ๆ [ของเรา / ours] (`../SKILL.md` "Before every sbatch")
- หน้าแนะนำให้ทดสอบ script บน `compute-devel` / `gpu-devel` ("up to 2 hours and at most two nodes") **[เสียเงิน / PAID]** และ **[หน้าเก่า / OUTDATED]**: `compute-devel` มี 5 node ไม่จำกัด node ต่อ job; `gpu-devel` มี 2 node ทั้งสองคิด SHr ทางฟรีคือ job สั้น ๆ บน `compute-limited` / `gpu-limited` [อ่านสดแล้ว / read live]
  verify: `scontrol show partition gpu-devel -o` · `sinfo -s`
- หน้า sub-page ที่หน้านี้ชี้ไป: MiniWeather, WRF (DM+SM), WRF-Chem, WPS, WRFDA (WRF ดู [`apps-bio-climate.md`](apps-bio-climate.md))

---

## Local module & EasyBuild (p.383582317)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/383582317 · แก้ล่าสุด / modified 2026-01-14 · อ่าน / read 2026-12-15

ใช้ทำ module ของตัวเอง (local module) และติดตั้ง software ที่มี dependency เยอะด้วย EasyBuild (เนื้อหาในหน้าประทับ "Updated: May 2024") ฉบับย่ออังกฤษ: [`../reference-official-guide.md`](../reference-official-guide.md) §2.8

### ขั้น 0: สร้างคำสั่ง `localmod` (ครั้งเดียว)

หน้าให้เพิ่ม function นี้ต่อท้าย `~/.bashrc` (ผ่าน heredoc; ถ้าก๊อปไปวางเองให้ลบ `\` หน้า `$`) แล้ว `source $HOME/.bashrc` หรือ login ใหม่ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:

```bash
function localmod(){
  export EASYBUILD_PREFIX=<LOCALMOD_DIR>        # เช่น $HOME/localmod หรือ /project/<project-dir>/localmod
  module use ${EASYBUILD_PREFIX}/modules/all
  export EASYBUILD_OPTARCH=x86-milan             # ต้องเป็น x86-milan ให้ตรงกับเครื่อง
  echo "*** Import modules at ${EASYBUILD_PREFIX} on LANTA ***"
}
```

- `module use` เพิ่ม path เข้า `MODULEPATH`; `EASYBUILD_PREFIX` เป็นที่ติดตั้งของ EasyBuild [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- แชร์ให้สมาชิก: ตั้ง `LOCALMOD_DIR` ใต้ project; คนสร้างเท่านั้นติดตั้งเพิ่มได้ คนอื่นใช้ได้ด้วย `module use /project/<project-dir>/localmod/modules/all` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- หมายเหตุ [ของเรา / ours]: นี่เป็นข้อยกเว้นเดียวที่คู่มือให้แก้ `~/.bashrc` (นิยาม function เฉย ๆ ไม่ได้โหลด module) ก่อนแก้ `~/.bashrc` ของนักวิจัยให้บอกและสำรองไฟล์ (`cp ~/.bashrc ~/.bashrc.bak-<date>`); ถ้าไม่อยากแตะ `.bashrc` ให้ใส่สองบรรทัด `export EASYBUILD_PREFIX=...` / `module use .../modules/all` ตรง ๆ ใน job script แทนได้ผลเหมือนกัน; ไฟล์ใต้ `/project/...` ที่จะแชร์ อาจเจอปัญหา group quota ดู `chmod g+s` ใน `../SKILL.md` §4

### ขั้น 1: เตรียม environment

```bash
module purge          # หลัง login ใหม่หรือใน bash ใหม่
localmod
module load EasyBuild/4.7.0
eb --show-config      # installpath ต้องเป็นที่ที่เราเขียนได้
```

หน้าเขียนว่า "Only EasyBuild/4.7.0 recognizes the CPE toolchains (cpeXXX) at the moment." [จากคู่มือ ยังไม่ได้ลอง / guide, untried] **[หน้าเก่า / OUTDATED]** บางส่วน: ตอนนี้มี EasyBuild 4.7.0, 4.9.4, 5.2.0 และ default คือ 5.2.0 ดังนั้น `module load EasyBuild` เฉย ๆ ไม่ได้ 4.7.0 แล้ว [อ่านสดแล้ว / read live] ว่า 4.9.4 / 5.2.0 รู้จัก `cpeXXX` หรือยัง ยังไม่ได้เช็ค ให้โหลด `EasyBuild/4.7.0` ระบุ version ตามหน้าไปก่อน [ของเรา / ours]
verify: `module -t avail EasyBuild`

### ขั้น 2: หา EasyConfig (.eb)

- ดาวน์โหลด `.eb` ล่าสุดจาก easybuild-easyconfigs (GitHub) หรือ repo อื่น (LUMI-EasyBuild-contrib, eth-cscs production, ubelix; ชื่อ software อาจต่างกัน) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- เปลี่ยนชื่อเป็น `<software>-<version>-<cpe-toolchain>-<toolchain-version>.eb` เช่น `giflib-5.2.1-GCCcore-13.2.0.eb` → `giflib-5.2.1-cpeCray-23.03.eb` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- เลือก toolchain ให้ตรง compiler เดิมจะปัญหาน้อย: GCCcore, GCC, foss, gmpich, gompi → `cpeGNU`; intel, iccifort, iimpi, impich, iompi → `cpeIntel` version ที่มี: `module spider cpeGNU` ฯลฯ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: `module spider cpeGNU` · `module spider cpeCray` · `module spider cpeIntel`

### ขั้น 3: แก้ .eb

- `toolchain = {'name': 'cpeCray', 'version': '23.03'}` ให้ตรงกับชื่อไฟล์ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `dependencies` / `builddependencies`: เช็คว่า ThaiSC มีแล้วไหมด้วย `module spider <dep>` (เช่น `module spider binutils`) แล้วเขียน `('<name>', '<version>')` (ใช้ toolchain เดียวกัน ไม่มี suffix แนะนำแบบนี้) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  - module ที่ชื่อไม่มี cpeXXX: `('binutils', '2.40', '', SYSTEM)`, `('Mako', '1.2.4', '-cray-python-3.10.10', SYSTEM)`
  - `cray-*`: `('cray-<name>/<version>', EXTERNAL_MODULE)` ใช้ version default ของ toolchain นั้น และเรียงตามลำดับชั้น (hdf5 ก่อน netcdf) ตารางในหน้า: กับ `cpe-cuda/23.03` / `23.09`: `cray-hdf5-parallel` 1.12.2.3 / 1.12.2.7, `cray-netcdf-hdf5parallel` 4.9.0.3 / 4.9.0.7, `cray-parallel-netcdf` 1.12.3.3 / 1.12.3.7, `cray-python` 3.9.13.1 / 3.10.10, `cray-R` 4.2.1.1 / 4.2.1.2
  verify: `module spider cray-hdf5-parallel` · `module spider cray-python`
- เพิ่ม option ตอน configure/build/install: `preconfigopts`, `configopts`, `prebuildopts`, `buildopts`, `preinstallopts`, `installopts` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ตัวอย่าง `.eb` ของ nano และ feh อยู่ที่ `/project/common/EasyBuild` (ตอนนี้มี `CERN`, `emacs`, `feh`, `nano`) [อ่านสดแล้ว / read live]
  verify: `ls /project/common/EasyBuild`

### ขั้น 4: ติดตั้ง

```bash
eb -D --robot-paths=$(pwd) <file>.eb       # dry run: เช็ค dependency ไม่ติดตั้งอะไร
eb -r --robot-paths=$(pwd) --parallel=1 --trace --tmpdir=$(pwd) <file>.eb
```

[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `ERROR: Missing dependencies: xxx/yyy-zzz` = ขาด `.eb` ของ dependency นั้น ทำขั้น 2 กับ 3 ซ้ำแล้ววางไว้โฟลเดอร์เดียวกัน; คำเตือน `Failed to determine toolchain hierarchy` ข้ามได้ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `-r` ติดตั้ง dependency ก่อน (หรือ `-r $(pwd)`); `--trace --tmpdir=$(pwd)` เก็บ log; ดูเพิ่ม `eb --help`, `eb -a` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- **`--parallel=N` ต้อง N < 8** เพราะ default 128 core กิน frontend แล้ว admin จะ kill process ของเรา บาง software build แบบขนานไม่ได้ จึงแนะนำ `--parallel=1` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ถ้า build นานมาก ให้ทำ `eb` ใน job บน `compute-limited` แทน (ใน job ใช้ `--parallel` ได้ตามจำนวน core ที่ขอ) [ของเรา / ours]

### ขั้น 5: job script ที่ใช้ local module

เช็คว่ามี module แล้ว: `module --ignore-cache avail` (หลัง `localmod`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] Template ในหน้าใช้ `#SBATCH -p compute` และ `-t 5-00:00:00` **[เสียเงิน / PAID]** กับ account ตัวอย่าง (ใช้ `-A <project>` แทน) ฉบับฟรี [ของเรา / ours]:

```bash
#!/bin/bash
#SBATCH -A <project>
#SBATCH -p compute-limited      # ฟรี ส่งผ่าน free-sbatch; compute (เสียเงิน) ต้องได้ OK
#SBATCH -N 1
#SBATCH --ntasks-per-node=128
#SBATCH --cpus-per-task=1
#SBATCH -t 1-00:00:00           # สูงสุดของ -limited
#SBATCH -J MyJob
source $HOME/.bashrc
localmod
module purge
module load <your-local-module>
export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}
srun -c${SLURM_CPUS_PER_TASK} <software-command>
```

ข้อสังเกต [ของเรา / ours]: ใน template `module purge` อยู่หลัง `localmod` ซึ่งปกติ `purge` ไม่ลบ path ที่ `module use` เพิ่ม แต่ถ้าโหลดไม่เจอให้เรียก `localmod` อีกครั้งหลัง `purge`
verify: `scontrol show partition compute-limited -o`

---

## MiniWeather (p.383582361)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/383582361 · แก้ล่าสุด / modified 2025-06-18 · อ่าน / read 2026-12-15

ตัวอย่าง build และรัน mini-app สภาพอากาศ (miniWeather, C++, MPI + OpenMP / OpenMP offload) ทั้ง CPU และ GPU ด้วย Cray PE ใช้เป็นแบบฝึก build บน LANTA ได้ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

ดาวน์โหลด (บน frontend; `git clone` เป็นงานที่อนุญาต) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:

```bash
git clone https://github.com/mrnorman/miniWeather.git
cp -r miniWeather/c collision
cd collision
```

### CPU

```bash
module purge
module load cpeCray/25.03
module load cray-parallel-netcdf
export CXX="CC -craype-verbose"
cmake . -DOPENMP_FLAGS="-fopenmp" \
        -DNX=2000 -DNZ=1000 -DSIM_TIME=1000 -DOUT_FREQ=50 -DDATA_SPEC=DATA_SPEC_COLLISION
make
```

[จากคู่มือ ยังไม่ได้ลอง / guide, untried] `cpeCray/25.03` ยังมีอยู่ [อ่านสดแล้ว / read live] (default CPE ของระบบเป็น 26.03 แต่ toolchain นี้ pin ไว้ที่ 25.03 ซึ่งดีแล้ว [ของเรา / ours])
verify: `module -t avail cpeCray` · `module spider cray-parallel-netcdf`

Job ในหน้า: `#SBATCH -p compute`, `-N 2`, `--ntasks-per-node=128`, `-t 02:00:00`, account ตัวอย่าง, แล้ว module ชุดเดียวกัน, `export PATH=<collision-dir>:${PATH}`, `srun mpi` **[เสียเงิน / PAID]** (2 node x 2 ชม.) ฉบับฟรี: เปลี่ยนเป็น `-p compute-limited` (2 node อยู่ในเพดาน 4 node) `-A <project>` และส่งผ่าน `free-sbatch` [ของเรา / ours]
verify: `scontrol show partition compute-limited -o`

### GPU (OpenMP offload บน A100)

```bash
module purge
module load cpeCray/25.03
module load cray-parallel-netcdf
module load cuda/12.6
module load craype-accel-nvidia80     # หลัง cuda เสมอ
export CXX="CC -craype-verbose"
cmake . -DOPENMP_FLAGS="-fopenmp" -DOPENMP45_FLAGS="-fopenmp" \
        -DNX=400 -DNZ=200 -DSIM_TIME=1000 -DOUT_FREQ=100 -DDATA_SPEC=DATA_SPEC_INJECTION
make
```

[จากคู่มือ ยังไม่ได้ลอง / guide, untried] `cuda/12.6` ยังมี (default ตอนนี้ 13.0; driver 580.65.06 รัน 12.6 ได้) [อ่านสดแล้ว / read live]
verify: `module -t avail cuda`

Job ในหน้า: `#SBATCH -p gpu`, `-N 1`, `--gpus-per-node=1`, `--ntasks-per-gpu=1`, `--cpus-per-gpu=16`, `-t 02:00:00`, account ตัวอย่าง, module ชุดเดียวกัน, `srun openmp45` **[เสียเงิน / PAID]** ฉบับฟรี: `-p gpu-limited`, `-A <project>`, ผ่าน `free-sbatch` [ของเรา / ours]
verify: `scontrol show partition gpu-limited -o`

### Post-processing (ดูผลด้วย ncview)

หน้าใช้ `module purge; module load Mamba/23.11.0-0; conda activate netcdf-py39; ncview ./output.nc; conda deactivate` และต้อง login แบบเปิด X11 forwarding (`echo ${DISPLAY}` ต้องไม่ว่าง) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] env `netcdf-py39` มีใน `Mamba/23.11.0-0` (และ `Miniforge3/25.3.0-3`) [อ่านสดแล้ว / read live]
- ncview เป็นโปรแกรม GUI ไม่อยู่ในรายการที่ Frontend Usage Policy อนุญาต [ของเรา / ours] ให้นักวิจัยเปิดเองในเทอร์มินัลของตัวเอง (agent ไม่ใช้ `sinteract`: `slurm-jobs.md` หัวข้อ Interactive session) ใน interactive job ที่มี X11 แทน: `sinteract -A <project> -p compute-limited --X11 -c 1 -t 00:30:00` (หน้า PREP ใช้ `sinteract --X11 -p compute ...` ซึ่ง **[เสียเงิน / PAID]**; `sinteract` ที่ไม่ระบุ `-p` ไปลง `compute-devel` ซึ่งก็เสียเงิน) ก่อนเปิดให้เช็ค billing weight ตามที่ guard เช็ค หรือคัดลอก `output.nc` กลับมาดูบนเครื่องตัวเอง [ของเรา / ours]
  verify: `sinteract --help` · `scontrol show partition compute-limited -o`

---

## Intel® oneAPI DPC++/C++ compiler (p.542900225)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/542900225 · แก้ล่าสุด / modified 2024-08-13 · อ่าน / read 2026-12-15

สรุป flag ของ Intel `icx` / `icpx` ที่ใช้บ่อย เขียนจาก Intel oneAPI 2023.1 (`cpeIntel/23.09`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ตอนนี้มี `cpeIntel/25.03` (Intel 2025.1) ด้วย ซึ่งมีปัญหาที่รู้แล้วตาม Update Notice #2/2026 (ดูหัวข้อ CPE toolchain ด้านบน) ถ้าใช้ 25.03 ให้เช็คด้วย `cc --version` หลังโหลด [ของเรา / ours]
verify: `module -t avail cpeIntel` · `module -t avail intel`

- wrapper: `cc` → `icx` (C), `CC` → `icpx` (C++) หลังโหลด `PrgEnv-intel` หรือ `cpeIntel` สอง compiler รับ option ชุดเดียวกัน [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- flag ที่หน้ารวมไว้ (ย่อ) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
  - compile/link: `-c`, `-D<name>[=v]`, `-I<dir>`, `-L<dir>`, `-l<name>` (ไว้หลัง object), `-o`, `-S`, `-shared` (+ `-fPIC`), `-static`, `-std=` (c++2b, c++20, c++17, c++14, c++11, c18, c11, c99), `-fuse-ld=<linker>`, `-H`
  - debug/warning: `-g[N]`, `-debug=<kw>`, `-v`, `-dryrun`, `-fsyntax-only`, `-w[N]`, `-Wall`, `-Werror`, `-Werror-all`, `-Wno-...` เพื่อปิด (เช่น `-Wno-implicit-function-declaration`, `-Wno-implicit-int`)
  - optimize: `-O[N]`, `-Os`, `-fast` / `-Ofast` (= `-ipo -O3 -static -fp-model fast`), `-ipo` / `-flto`, `-fp-model=fast|precise|strict` (default fast), `-fp-speculation=fast|safe|strict`, `-ffp-contract=`, `-finline`, `-unroll=N`, `-no-vec`, `-qopt-report=N`, `-qopt-dynamic-align`, `-fvec-remainder-loops`, `-fno-exceptions`, `-fpack-struct`
  - อื่น ๆ: `-fPIC`, `-fPIE` + `-pie`, `-pthread`
- **ห้ามใส่ flag ของเครื่องเอง** (`-march=core-avx2`, `-mtune=...`, `-mavx2`, `-xHost`) ให้โหลด `craype-x86-milan` แล้วใช้ `cc`/`CC` เติมให้ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- OpenMP: `-qopenmp` หรือ `-fiopenmp` (เท่ากัน), `-qopenmp-link=static`; `-fopenmp` ใช้ได้แต่ไม่แนะนำ; **Intel compiler ทำ OpenMP offload ไป NVIDIA GPU ไม่ได้** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- SYCL บน A100 (target เดียวที่รองรับบน LANTA) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
  - โหลด `SYCL/2023.1.0-cpeIntel-23.09-CUDA-12.0` **หลัง** module intel (มีอยู่จริง [อ่านสดแล้ว / read live])
  - compile: `-DSYCL_EXT_ONEAPI_BACKEND_CUDA -fsycl -fsycl-targets=nvptx64-nvidia-cuda -Xsycl-target-backend --cuda-gpu-arch=sm_80`
  - link: `-fsycl -fsycl-targets=nvptx64-nvidia-cuda -Xsycl-target-backend --cuda-gpu-arch=sm_80 -lcudart`
  - CUDA-aware MPI: ใน job `export MPICH_GPU_SUPPORT_ENABLED=1`
  verify: `module spider SYCL/2023.1.0-cpeIntel-23.09-CUDA-12.0`
- oneMKL: `-qmkl` (parallel), `-qmkl-ilp64`; path ใน `MKLROOT`; **`module unload cray-libsci`** ไม่งั้นอาจลิงก์ libsci แทน; ใช้ Intel oneMKL Link Line Advisor ช่วยเขียนบรรทัด link [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ย้ายจาก Intel Classic (`icc`) มา oneAPI (`icx`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
  - เป็น LLVM/clang จึงฟ้อง error ที่ icc ไม่ฟ้อง โดยเฉพาะ implicit function / int (ผิด C99) ปิดได้ด้วย `-Wno-implicit-function-declaration` / `-Wno-implicit-int` แต่ควรแก้โค้ด
  - ไม่รองรับบาง flag เช่น `-diag-dump`, `-fp-model consistent` (ใช้ `-fp-model=precise -fimf-arch-consistency=true -no-fma` แทน); pragma ของ Intel บางตัวไม่รองรับ (`-Wno-unknown-pragmas` ปิดคำเตือน)
  - macro และรูปแบบ version string ต่างไป build system บางตัวอาจมองเป็น clang ต้องแก้เป็นราย software; IPO/PGO เป็นแบบ LLVM; ไม่มี Cilk Plus
- อ้างอิง: Intel DPC++/C++ developer guide 2023.1 (alphabetical option list) และ porting guide ICC → ICX ตามลิงก์ในหน้า [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

---

## Intel® Fortran Compiler (p.542998529)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/542998529 · แก้ล่าสุด / modified 2024-08-13 · อ่าน / read 2026-12-15

สรุป flag ของ Intel Fortran เขียนจาก Intel Fortran 2023.1 (`cpeIntel/23.09`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

- wrapper `ftn` → `ifort` (classic); เปลี่ยนเป็น `ifx` (LLVM) ด้วย `module swap intel intel-oneapi` หลังโหลด `cpeIntel` หรือ `PrgEnv-intel` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ใน `cpeIntel/25.03` (Intel 2025.1) `ifort` อาจไม่ใช่ตัว default แล้ว (Intel เลิก ifort ในรุ่น 2025) ให้เช็คด้วย `ftn --version` หลังโหลด อย่าเดา [ของเรา / ours]
  verify: `module -t avail intel-oneapi` · `module -t avail intel-classic`
- flag ที่หน้ารวมไว้ (ย่อ) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
  - compile/link: `-c`, `-cxxlib`, `-fpp` (preprocessor, ใช้กับ `-D`), `-I`, `-L`, `-l`, `-module <path>` (ที่วาง `.mod`), `-o`, `-S`, `-shared`, `-static`, `-stand f90|f95|f03|f08|f18` (หน้าเขียน `f09`; ชื่อใน Intel คือ f08 [ของเรา / ours]) (หรือ `-std95` ฯลฯ), `-fuse-ld=`
  - รูปแบบภาษา: `-fixed` / `-free`, `-extend-source 72|80|132`, `-real-size 32|64|128` (default 32), `-double-size 64|128`, `-convert big_endian|little_endian` (ไฟล์ unformatted), `-coarray`, `-init=<type,kw>` (เช่นตั้งค่าเริ่มเป็น NaN หรือศูนย์), `-traceback`, `-no-wrap-margin`, `-parallel` (ifort เท่านั้น)
  - debug/warning: `-g[N]`, `-debug=`, `-warn <kw>`, `-syntax-only`, `-dryrun`, `-diag-dump` (ifort), `-Winline` (ifort)
  - optimize: `-O[N]`, `-Os`, `-fast` / `-Ofast` (= `-O3 -no-prec-div -static -fp-model fast=2`), `-ipo`, `-fp-model=fast=2` (ifort) / `fast` (ifx) / `precise` / `strict`, `-fp-speculation`, `-fprotect-parens`, `-fltconsistency`, `-finline`, `-finline-limit=N`, `-unroll=N`, `-no-vec`, `-no-simd`, `-qopt-report=N`, `-qopt-report-file=`, `-qopt-dynamic-align`; เฉพาะ ifort: `-ip`, `-mp1`, `-no-prec-div`, `-no-prec-sqrt`, `-fast-transcendentals`, `-qopt-prefetch`, `-unroll-aggressive`
  - อื่น ๆ: `-fPIC`, `-fPIE` + `-pie`, `-pthread`, `-ftz` (subnormal เป็นศูนย์), `-heap-arrays [size]` (ย้าย array ชั่วคราวไป heap: ทางเลือกของ `ulimit -s unlimited` เมื่อ stack ล้น [ของเรา / ours])
- ห้ามใส่ `-march` / `-xHost` เอง ใช้ `craype-x86-milan` + `ftn` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- OpenMP: `-qopenmp` (ทั้งสอง), `-fiopenmp` (ifx เท่านั้น), `-qopenmp-link=static`; `-fopenmp` เลิกใช้แล้ว; ไม่รองรับ OpenMP offload ไป NVIDIA [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- oneMKL: `-qmkl`, `-qmkl-ilp64`, `MKLROOT`, `module unload cray-libsci` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ย้ายจาก IFORT มา IFX [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
  - ifx ไม่รองรับ `-diag-dump`, `-fast-transcendentals`, `-ip`, `-mp1`, `-no-prec-div`, `-no-prec-sqrt`, `-parallel`, `-qopt-prefetch`, `-Winline` ฯลฯ
  - พฤติกรรม floating-point ต่างกัน: ใช้ `-assume nan_compares` เพื่อให้เหมือน ifort; ดู `-fp-model` และ `-fimf-*` ใน porting guide ของ Intel
  - ifx ถือว่า integer ไม่ overflow; ใส่ `-fno-strict-overflow` เพื่อได้พฤติกรรมแบบ ifort
  - macro และ version string ต่างไป build system บางตัวอาจไม่รู้จัก ifx; pragma บางตัวยังไม่มี
  - ifx ลิงก์ object ของ DPC++ (SYCL) ได้: `ifx -fsycl host.f90 device.o -lstdc++ -lsycl`
- อ้างอิง: Intel Fortran developer guide 2023.1 และ porting guide ifort → ifx ตามลิงก์ในหน้า [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
