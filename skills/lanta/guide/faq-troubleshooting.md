# คำถามที่พบบ่อยและการแก้ปัญหา (FAQ and troubleshooting)

ไฟล์นี้สรุปหน้า FAQ ทางการของ ThaiSC (Confluence space `LANTA`) ด้วยคำของเราเอง ไม่ใช่เอกสารทางการของ ThaiSC
อ่านหน้าทั้งหมดผ่าน REST API สาธารณะเมื่อ 2026-12-15 ความหมายของป้าย (tag) และคำว่า verify ดูที่ [`README.md`](README.md) ในโฟลเดอร์เดียวกัน

ป้ายที่ใช้: `[อ่านสดแล้ว / read live]` = ตรงกับที่อ่านจากเครื่องจริง 2026-12-15 · `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` =
หน้าคู่มือเขียนไว้ · `[ของเรา / ours]` = ข้อสรุปหรือนิสัยความปลอดภัยของเรา

ตาราง error ฉบับย่อ (ข้อความ → ความหมาย → วิธีแก้) อยู่ที่ `../SKILL.md` §6f ดูที่นั่นก่อน แล้วค่อยมาที่นี่สำหรับรายละเอียด
แต่ละหัวข้อด้านล่างเรียงเป็น อาการ → สาเหตุ → วิธีแก้

---

## FAQ (p.394395649)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394395649 · แก้ล่าสุด / modified 2024-02-28 · อ่าน / read 2026-12-15

ดัชนี มีสี่หน้า: Miniforge3 `[Errno 101] Network is unreachable`, Incorrect storage quota, Job pending ด้วย
"ReqNodeNotAvail, Reserved for maintenance", Migrating from Miniconda to Mamba (ทั้งหมดอยู่ด้านล่าง) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- หน้า Support ให้ดู FAQ นี้ก่อนเปิด ticket (`policy-support.md`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## Incorrect storage quota (p.394166275)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394166275 · แก้ล่าสุด / modified 2025-08-27 · อ่าน / read 2026-12-15

**อาการ** — `Disk quota exceeded` ทั้งที่ project ยังมีที่ว่าง; `myquota` แสดงว่าพื้นที่ถูกนับเข้า home (100 GB) แทน project dir
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `myquota`

**สาเหตุ** — group owner ของโฟลเดอร์/ไฟล์ไม่ใช่ project ID; quota ของ Lustre นับตาม group ไฟล์ที่ group เป็นชื่อผู้ใช้จึงนับเข้า home
ดูได้จากคอลัมน์ที่ 4 ของ `ls -l` (หรือ `ll`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- project dir เองตั้ง SetGID ไว้แล้ว (`drwxrws---` root:<project>) [อ่านสดแล้ว / read live]
- ไฟล์ที่สร้างใหม่ข้างในจึงได้ group ถูก; ที่ผิดมักมาจาก `mv` จาก `$HOME` (เก็บ group เดิม), `cp -p`/`rsync -a` (คัด group เดิม)
  หรือโฟลเดอร์ย่อยที่ไม่มี bit `s` [ของเรา / ours]
  verify: `ls -ld /project/<project-dir>`

**วิธีแก้** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
```bash
cd /project/<project-dir>
ls -l                                  # คอลัมน์ 4 ต้องเป็น <project>
chgrp -R <project> <F>                 # -R = ทั้งโฟลเดอร์และทุกอย่างข้างใน
```
**ป้องกัน**: ตั้ง SetGID ที่โฟลเดอร์ ให้ไฟล์ใหม่ได้ group ของโฟลเดอร์
```bash
chmod g+s <F>
```
หน้ายกตัวอย่าง: ไฟล์ที่สร้างก่อนตั้ง `g+s` ยังเป็น group ผู้ใช้ (ต้อง `chgrp` เอง) ไฟล์ที่สร้างหลังได้ group ของ project
- คัดลอกเข้า project ใช้ `rsync -rvz` ไม่ใช่ `-a` (`../reference-official-guide.md` §7) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- `chgrp`/`chmod` ทำได้เฉพาะไฟล์ของตัวเอง ห้ามแตะไฟล์ของสมาชิกคนอื่น แม้ quota เต็ม: ทำรายชื่อโฟลเดอร์และเจ้าของให้นักวิจัยส่งต่อ
  (`../SKILL.md` §4 "When a quota is full", §6g) [ของเรา / ours]
- `chgrp -R` บนโฟลเดอร์ใหญ่เป็นการจัดการไฟล์ (อนุญาตบน frontend) แต่ถ้าไฟล์เป็นล้าน ให้แจ้งนักวิจัยก่อนว่าจะใช้เวลา [ของเรา / ours]
- สาเหตุอื่นของ `Disk quota exceeded`: home เต็มจริง (cache ของ pip/conda/HF ใน `$HOME`) หรือจำนวนไฟล์ (inode) เต็ม — home 600,000,
  project 50,000,000 [อ่านสดแล้ว / read live]
  verify: `myquota`
ดู `../SKILL.md` §6f แถว `Disk quota exceeded`

## Migrating from Miniconda to Mamba (p.417955878)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/417955878 · แก้ล่าสุด / modified 2024-04-01 · อ่าน / read 2026-12-15

**อาการ** — script เก่าที่ `module load Miniconda...` ใช้ไม่ได้ หรือ conda ไปดึง channel ที่เสียเงิน [ของเรา / ours]
**สาเหตุ** — ThaiSC เลิกใช้ Miniconda; module `Miniconda` **ไม่มีแล้ว** บนเครื่อง [อ่านสดแล้ว / read live]
verify: `module -t avail Miniconda`

**วิธีแก้ตามหน้า** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. ดูเวอร์ชัน: `ml av Mamba`; โหลด: `ml Mamba/23.11.0-0` (default ตามหน้า)
2. ใช้ได้เฉพาะ channel ฟรี `conda-forge`, `bioconda`; `defaults` และ `anaconda` ของ Anaconda, Inc. **มีค่าบริการ**
3. ตรวจ `conda info` → "channel URLs" ต้องเป็น `https://conda.anaconda.org/conda-forge/...` (และ `.../bioconda/...`);
   ถ้าเห็น `https://repo.anaconda.com/pkgs/main/...` หรือ `.../pkgs/r/...` = channel เสียเงิน ต้องแก้
4. ดู "user config file" ใน `conda info` (`~/.condarc`) → `cat ~/.condarc` → ลบบรรทัด `defaults` / `anaconda` ออก; รูปที่ถูก:
   ```yaml
   channels:
     - conda-forge
     - bioconda
   channel_priority: strict
   ```
5. ติดตั้งโดยระบุ channel: `conda activate <env>` แล้ว `conda install -c conda-forge matplotlib`

**สถานะตอนนี้**
- `Mamba/23.11.0-0` ยังมี และมี `Miniforge3/25.3.0-3` ที่ใหม่กว่า (conda 25.3.0, mamba 2.1.1, `.condarc` ของระบบมีแค่ `conda-forge`);
  skill ใช้ `Miniforge3/25.3.0-3` เป็นหลัก [อ่านสดแล้ว / read live]
  verify: `module -t avail Mamba Miniforge3`
- ตัวอย่างใน `/project/common/Miniconda` ยังอยู่ แต่ module หายแล้ว อย่าคัดลอกบรรทัด `module load Miniconda` [อ่านสดแล้ว / read live]
  verify: `ls /project/common/Miniconda`
- `conda install` / `conda create` env ใหญ่: ThaiSC แนะนำทำบน transfer node; บน frontend ต้องเสร็จใน 5 นาที; ห้ามรัน Python ทดสอบบน
  login node ให้ทดสอบใน job (`../SKILL.md` usage rules 2, 9; §6d) [ของเรา / ours]
- `.yml` ของ env ก็ต้องไม่มี `defaults` (ดูหัวข้อ Errno 101 ถัดไป) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## Miniforge3 cannot connect to the internet with the error of [Errno 101] Network is unreachable (p.499482625)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/499482625 · แก้ล่าสุด / modified 2025-09-22 · อ่าน / read 2026-12-15

**อาการ** — `conda install` / `conda create` / `conda env create` ด้วย Miniforge3 ล้มด้วย `[Errno 101] Network is unreachable`
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**สาเหตุ** — env ไปใช้ channel `defaults` หรือ `anaconda` ซึ่งเสียเงินและเข้าไม่ได้จาก LANTA; ใช้ได้เฉพาะ `conda-forge`, `bioconda`
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- อีกสาเหตุ: รันอยู่บน compute/GPU node ซึ่งไม่มีอินเทอร์เน็ตเลย (`curl` ใน GPU job ล้มเหลว) [อ่านสดแล้ว / read live]

**วิธีแก้** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. `ml Miniforge3/25.3.0-3` → `conda info` ดู "user config file" → `cat ~/.condarc` → ลบ `defaults` / `anaconda`
   (รูปที่ถูกเหมือนหัวข้อ Migrating ด้านบน)
   verify: `module -t avail Miniforge3`
2. ถ้าสร้าง env จากไฟล์: `head file.yml` → ส่วน `channels:` ต้องมีแค่ `conda-forge` / `bioconda` → ลบ `defaults` / `anaconda`
- ติดตั้งบน login node (frontend ไม่เกิน 5 นาที หรือ transfer node สำหรับ env ใหญ่) ไม่ใช่ใน job [ของเรา / ours]
- ถ้าแก้แล้วยังล้ม: เช็ก `conda config --show channels` (รวม config ทุกชั้น) [ของเรา / ours]
ดู `../SKILL.md` §6f แถว `[Errno 101] Network is unreachable`

## Job is pending with "ReqNodeNotAvail, Reserved for maintenance" (p.674004993)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/674004993 · แก้ล่าสุด / modified 2024-12-04 · อ่าน / read 2026-12-15

**อาการ** — LANTA ยังไม่ปิดซ่อม แต่ job ค้าง `PD` ด้วยเหตุผล "ReqNodeNotAvail, Reserved for maintenance" [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: `squeue -u $USER -o '%i %T %r'`

**สาเหตุ** — Slurm ล้าง job ที่รันอยู่ทั้งหมดตอน maintenance จึงไม่ปล่อย job ที่ (เวลาเริ่ม + walltime `-t`) เลยเวลาเริ่ม maintenance
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- maintenance reservation (Flags=MAINT) มีจริงบนบาง node ครั้งละ 10 วัน ดูได้ด้วย `scontrol show res`; job ที่ `-t` คร่อม reservation
  บน node นั้นจะค้าง ReqNodeNotAvail / Reservation [อ่านสดแล้ว / read live]
  verify: `scontrol show res`

**วิธีแก้** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ถ้าอยากรันก่อน maintenance: `scancel <jobID>` → ลด `-t` ให้ (เวลาส่ง + walltime) จบก่อน maintenance → ส่งใหม่
  ตัวอย่างในหน้า: maintenance 12 เม.ย. 2024 08:00, ส่ง 8 เม.ย. 17:00 → `-t` ต้องน้อยกว่า `3-15:00:00`
- ถ้าไม่รีบ: ไม่ต้องทำอะไร job จะรันเองเมื่อ node ว่าง
- ส่งใหม่ของ agent ผ่าน `free-sbatch` ไป partition ฟรีเหมือนเดิม [ของเรา / ours]
- job ถูกฆ่าตรงเวลา `-t` พอดี (OverTimeLimit 0) จึงควรมี checkpoint (`../SKILL.md` §6e) [อ่านสดแล้ว / read live]
ดู `../SKILL.md` §6e ตาราง "Why a job waits" แถว `ReqNodeNotAvail, Reserved for maintenance`
