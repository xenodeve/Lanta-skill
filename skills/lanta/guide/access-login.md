# การขอสิทธิ์และการเข้าระบบ (Access and login)

ไฟล์นี้สรุปหน้าคู่มือทางการของ ThaiSC (Confluence space `LANTA` และ `PREP`) ด้วยคำของเราเอง ไม่ใช่เอกสารทางการของ ThaiSC
อ่านหน้าทั้งหมดผ่าน REST API สาธารณะเมื่อ 2026-12-15 ความหมายของป้าย (tag) และคำว่า verify ดูที่ [`README.md`](README.md) ในโฟลเดอร์เดียวกัน

ป้ายที่ใช้: `[อ่านสดแล้ว / read live]` = ตรงกับที่อ่านจากเครื่องจริง 2026-12-15 (ไฟล์ live facts, ป้าย (read) ใน `../SKILL.md`
หรือบรรทัด `> Live check` ใน `../reference-official-guide.md`) · `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` = หน้าคู่มือเขียนไว้ ·
`[ของเรา / ours]` = ข้อสรุปหรือนิสัยความปลอดภัยของเรา

เรื่องการ login ของ agent เอง (askpass, ไฟล์รหัส, รหัสจาก Authenticator, persistent shell) อยู่ที่ `../SKILL.md` §1 ไม่ซ้ำที่นี่
เรื่อง SSH key ทั้งหมดอยู่ใต้กฎ `../SKILL.md` §6g "SSH keys"

---

## LANTA USER GUIDE (p.230719694)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/230719694 · แก้ล่าสุด / modified 2026-04-24 · อ่าน / read 2026-12-15

หน้าราก (root) ของคู่มือ บอกว่าเป็น "living document" บางส่วนยังเขียนไม่เสร็จ แล้วเป็นสารบัญ: Introduction (Quick Start,
Get access, Getting started), Software environment / installation / Application Software (AI, Bioinformatics, Chemistry,
Climate, Compiler, CAE, Container, R/Python/Perl, การขอสิทธิ์ software), PI e-service, Training, Update Notice, Support,
FAQ, Usage policy [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- รายการ FAQ ในหน้านี้ยังมี "Migrating from Miniconda to Mamba" แต่ module `Miniconda` ไม่มีแล้วบนเครื่อง ใช้ `Miniforge3/25.3.0-3`
  (หรือ `Mamba/23.11.0-0`) แทน [อ่านสดแล้ว / read live]
  verify: `module -t avail Miniforge3 Mamba Miniconda`
- ลิงก์ "Recent update (June/2025)" ในสารบัญเก่าแล้ว ประกาศล่าสุดคือ #2/2026 (ดู `policy-support.md`) [ของเรา / ours]
  verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/814153735

## Introduction to LANTA (p.259948671)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259948671 · แก้ล่าสุด / modified 2024-05-13 · อ่าน / read 2026-12-15

หน้าแม่ (parent) ว่าง ๆ ใต้มันคือ Quick Start Guide, Get Access to LANTA, Getting started, Software installation guideline
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## Getting started (p.394264944)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394264944 · แก้ล่าสุด / modified 2024-05-13 · อ่าน / read 2026-12-15

หน้าแม่ ใต้มันคือ LANTA overview, Login to LANTA, Managing your HPC jobs, Storage quota, File transfers, Running your first
job, Checking spent SHr in jobs, Interactive session, Software management system [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
หน้าลูกที่ไม่อยู่ในไฟล์นี้สรุปไว้ใน `../reference-official-guide.md` §4 (jobs), §6 (storage), §7 (transfer) [ของเรา / ours]

## LANTA overview (p.733085704)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/733085704 · แก้ล่าสุด / modified 2025-02-25 · อ่าน / read 2026-12-15

ภาพรวมของเครื่อง (ฉบับเต็มอยู่ใน `../reference-official-guide.md` §0)

**Login node มีสองแบบ ใช้ร่วมกันทุกคน ห้ามงานหนักทั้งสองเครื่อง** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- frontend `lanta.nstda.or.th`: แก้ไฟล์ เตรียม script คอมไพล์ ส่งและดู job มีเครื่องมือ LANTA ครบ อินเทอร์เน็ตช้า
  ดาวน์โหลด/โอนไฟล์ที่ใช้เวลาเกิน 5 นาทีไม่ได้
- transfer node `transfer.lanta.nstda.or.th`: สำหรับโอนไฟล์และดาวน์โหลดจากอินเทอร์เน็ต เน็ตเร็ว เครื่องมือน้อย
  (`sbill`, `sinteract` ไม่มี) แนะนำให้สร้าง conda/mamba env ใหญ่ ๆ และ pull container image ที่นี่
- transfer node login แยกกัน ใช้รหัสจาก Authenticator ใหม่อีกครั้ง; ชื่อนี้ resolve ไม่ได้จากในคลัสเตอร์ ต้องต่อจากเครื่องของนักวิจัย
  [อ่านสดแล้ว / read live] (SKILL.md §1 "The transfer node")

**ส่วนอื่นของระบบ**
- Parallel file system: Lustre 10 PB เห็นไฟล์เดียวกันทุก node [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; เครื่องจริง `/lustrefs`
  รวม 11.2P = pool `disk` 10.2P (home, project) + pool `flash` 963T (scratch) [อ่านสดแล้ว / read live]
  verify: `df -h /lustrefs`
- Interconnect 200 Gbps [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- Scheduler คือ Slurm งานคำนวณหนักทุกอย่าง "MUST submit to SLURM" ห้ามรันตรงบน compute node [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  - Slurm ตอนนี้คือ 25.05.4 [อ่านสดแล้ว / read live]
    verify: `sinfo --version`
- **compute / GPU / memory node ไม่มีอินเทอร์เน็ต** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; ยืนยันแล้วว่า `curl` ใน GPU job ล้มเหลว
  [อ่านสดแล้ว / read live] ทุกอย่างที่ job ใช้ต้องวางไว้ก่อน `sbatch`

**สเปก (ตามหน้า)** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

| | Compute node | GPU node | Memory node |
|---|---|---|---|
| CPU | AMD EPYC 7713 | AMD EPYC 7713 | AMD EPYC 7713 |
| จำนวน node | 160 | 176 | 10 |
| socket x core | 2 x 64 = 128 | 1 x 64 = 64 | 2 x 64 = 128 |
| thread ต่อ core | 1 | 1 | 1 |
| RAM | 256 GB | 512 GB | 4,096 GB |
| GPU | - | 4x Nvidia A100 | - |

- ตัวเลข node และ core ตรงกับ Slurm: compute 160 (155 `compute` + 5 `compute-devel`), GPU 176 (174 `gpu` + 2 `gpu-devel`),
  memory 10; GPU node `Gres=gpu:a100:4`, RealMemory 514400 MB [อ่านสดแล้ว / read live]
  verify: `sinfo -o '%P %D %c %m %G'`
- GPU node ของ LANTA ทุกเครื่องเป็น 4x NVIDIA A100-SXM4 40 GB (job ที่อ่านเห็น 40 GB; Slurm ไม่มี GPU ชนิดอื่นในรายการ),
  driver 580.65.06, compute capability 8.0 [อ่านสดแล้ว / read live]; หน้าคู่มือเขียนแค่ "4x Nvidia A100" ไม่บอกขนาดหน่วยความจำ
  [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ดังนั้น model + KV cache ต้องพอดี 40 GB ต่อการ์ด [ของเรา / ours]
  verify: `sinfo -o '%P %D %G' -p gpu,gpu-devel,gpu-limited` (เห็น `gpu:a100:4`) และ verify: inside a job: nvidia-smi
- partition ที่ไม่เสียเงินคือ `gpu-limited` (143 node), `compute-limited`, `memory-limited` (billing weight 0) ส่วน `gpu`,
  `compute`, `memory`, `*-devel`, `*-long` **[เสียเงิน / PAID]** ตารางเต็มอยู่ที่ `../SKILL.md` §2 [อ่านสดแล้ว / read live]
  verify: `scontrol show partition gpu-limited -o`

## Quick Start Guide (p.447021064)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/447021064 · แก้ล่าสุด / modified 2024-12-04 · อ่าน / read 2026-12-15

ทางลัดทั้งเส้นทางในหน้าเดียว:
1. **ได้สิทธิ์ LANTA** สามขั้น: สมัคร ThaiSC user account ที่ https://www.thaisc.io → (PI เท่านั้น) ส่ง proposal → เข้าร่วม
   project; บัญชี LANTA ส่งทางอีเมล 1-3 วันทำการหลังเข้าร่วม project มีบัญชีสองแบบ: (i) ThaiSC user account ใช้กับเว็บ
   thaisc.io เท่านั้น **ใช้เข้า LANTA ไม่ได้** (ii) LANTA user account ใช้เข้าเครื่อง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
   verify: https://thaisc.io
2. **Login**: ต้องมีแอป Google Authenticator (2FA) และ SSH client (PuTTY/MobaXterm บน Windows, terminal บน macOS/Linux);
   ครั้งแรกตั้งค่า Authenticator ด้วย QR หรือ secret key; host `lanta.nstda.or.th` → username → password → รหัส 6 หลักจาก
   Authenticator; บางครั้ง (เช่น login ครั้งแรก) ถูกบังคับเปลี่ยน password; เข้ามาแล้วอยู่บน frontend ให้อ่าน Frontend
   Usage Policy (`policy-support.md`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
3. **พื้นที่ทำงาน**: `myquota` แสดง home (100 GB, ที่ลงจอดตอน login) และ project dir (5 TB) ทุก project ที่เป็นสมาชิก
   [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; ตรงกับเครื่อง: home 100G / 600,000 inode, project 5T / 50,000,000 inode
   [อ่านสดแล้ว / read live]
   verify: `myquota`
4. **เครดิต**: `sbalance`; 1 SHr = 1 ชั่วโมงของ compute node (128 core) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
   **[หน้าเก่า / OUTDATED]** ตัวอย่างในหน้าเรียงคอลัมน์ `Remaining(%) Allocation(SHr) Remaining(SHr) Used(SHr)`;
   เครื่องจริงเรียง `Remaining(%) Allocation(SHr) Used(SHr) Remaining(SHr)` อ่านตามชื่อหัวคอลัมน์เสมอ [อ่านสดแล้ว / read live]
   verify: `sbalance`
5. **โอนไฟล์**: ใช้ transfer node `transfer.lanta.nstda.or.th` แทน frontend (รายละเอียด `../reference-official-guide.md` §7)
   [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
6. **Software**: Lmod; `module avail` ดูรายการ, `module load <software>` โหลด [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
   verify: `module -t avail 2>&1 | head`
7. **รัน job** หกขั้น: เตรียม input → ดูทรัพยากร (`sinfo`) → เขียน `submit.sh` → `sbatch submit.sh` → ดูสถานะ (`myqueue`)
   → ดู output; งานจริงทำใน project dir; มี script ช่วยใน `/project/common/` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
   - `myqueue` เป็นแค่ alias ของ `squeue -u $USER` ใน login shell ไม่มีใน script ที่ไม่ใช่ login shell [อ่านสดแล้ว / read live]
     verify: `type myqueue`
   - ทุก `sbatch` ของ agent ผ่าน guard `free-sbatch` ไป partition ฟรี (`gpu-limited`, `compute-limited`, `memory-limited`);
     partition เสียเงินต้องได้ OK จากผู้อนุมัติก่อน (`../SKILL.md` rule 3) [ของเรา / ours]
   - ใน `/project/common/` มี `Introduction-to-LANTA`, `LLM`, `Miniforge3`, `Apptainer`, ตัวอย่าง application ฯลฯ
     [อ่านสดแล้ว / read live] ตัวอย่างหลายตัวใช้ `-p gpu` / `-p compute` **[เสียเงิน / PAID]** และ `-A` เป็นบัญชีตัวอย่าง: เปลี่ยนเป็น
     `-p gpu-limited` / `-p compute-limited` และ `-A <project>` ก่อนส่ง [ของเรา / ours]
     verify: `ls /project/common`
8. **Support**: ดู FAQ ก่อน แล้วอีเมล `thaisc-support@nstda.or.th` ตาม template (ดู `policy-support.md`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## Get Access to LANTA (p.389513227)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/389513227 · แก้ล่าสุด / modified 2024-05-13 · อ่าน / read 2026-12-15

สามขั้น: (1) สมัคร ThaiSC user account ที่ www.thaisc.io (2) PI เท่านั้น: ส่ง proposal (3) เข้าร่วม project — PI เข้าเองอัตโนมัติ,
สมาชิกได้อีเมลเชิญแล้วทำตาม [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ThaiSC user account **ไม่ใช่** บัญชี LANTA; บัญชี LANTA ส่งมาประมาณ 3 วันทำการหลังเป็นสมาชิก project (Quick Start เขียน 1-3)
  [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- username ของเว็บกับของ LANTA เหมือนกัน แต่ password ของเว็บใช้กับเว็บเท่านั้น [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: https://thaisc.io

## PI e-service (p.393871413)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/393871413 · แก้ล่าสุด / modified 2024-02-28 · อ่าน / read 2026-12-15

หน้าแม่ บอกว่า PI ทำสี่อย่างนี้เองได้บนเว็บ: Adding New Team Member, Requesting for Extend Project Duration, Requesting for
Project Home Storage Expansion, Requesting for Service Node-Hour (SHr) (สรุปแต่ละหน้าอยู่ด้านล่าง) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
สมาชิกที่ไม่ใช่ PI ทำเองไม่ได้ ต้องขอให้ PI ทำ; agent ร่างคำขอให้ได้ แต่คนกดส่งคือ PI [ของเรา / ours]
verify: https://thaisc.io

## ThaiSC user account registration (p.394264589)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394264589 · แก้ล่าสุด / modified 2024-04-25 · อ่าน / read 2026-12-15

ขั้นตอนบนเว็บ https://thaisc.io/th/login [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. Login/Register → Sign Up → กรอกแบบฟอร์ม → "Sign Up"
2. ได้อีเมลยืนยัน → กดลิงก์ในอีเมล → ตั้ง password
3. จำ username กับ password ไว้ (username เดียวกับ LANTA, password ใช้กับเว็บเท่านั้น)
4. ยืนยันตัวตน: วันเกิด และ laser code หลังบัตรประชาชนไทย (หน้าบอกว่าไม่เก็บข้อมูลนี้ ใช้ตรวจเท่านั้น) และต้องอ่านและยอมรับ
   privacy policy กับ terms of use
5. ระบบพาไปหน้า login → เข้าด้วย username/password → เห็น profile และสถานะ verified
- มีปัญหาบัญชี: `thaisc-support@nstda.or.th`
- agent ไม่กรอกเลขบัตร วันเกิด หรือ password แทนนักวิจัย นักวิจัยทำเองในเบราว์เซอร์ของตัวเอง [ของเรา / ours]
verify: https://thaisc.io/th/login

## Proposal submission (p.394526721)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394526721 · แก้ล่าสุด / modified 2024-02-28 · อ่าน / read 2026-12-15

PI เท่านั้นที่ส่ง proposal [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. Login ที่ thaisc.io (ลืมรหัส: "Forget password") → ปุ่ม `+NEW PROPOSAL` (ถ้าไม่เห็น: ไอคอนคนมุมขวาบน → Dashboard)
2. กรอกแบบฟอร์ม → NEXT → รายละเอียดบริการที่ขอ:
   - ถ้ามี project บน TARA ให้ใส่ ID (เช่น `projxxxx`, `prexxxx`, `trialxxxx`)
   - software ที่จะใช้บน LANTA; ต้องตรวจเงื่อนไข licence ก่อนติดตั้ง "Unauthorized software installations are strictly prohibited"
   - ผู้ย้ายจาก TARA: ใส่งบ 0 บาท และให้เหตุผลว่าย้ายมาจาก TARA
   - พื้นที่: แต่ละ project ได้ project home 5 TB; ขอมากกว่าต้องให้เหตุผล
3. ข้อมูลออกใบเสนอราคา/ใบแจ้งหนี้/ใบเสร็จ (ผู้ใช้ภายนอก สวทช. กรอกขั้นนี้)
4. ต้องอ่านและยอมรับ PI Agreement, Usage Policy, Computing Resource Usage Agreement → ตรวจทาน → ส่ง
5. ดูสถานะบน dashboard; อนุมัติแล้วได้อีเมลจาก ThaiSC
- ราคา/อัตรา SHr ดูที่ `../SKILL.md` §3 (ราคาเปลี่ยนได้ เช็กกับหน้าเว็บ) [ของเรา / ours]
  verify: https://thaisc.io/th/pricing

## Joining a project (p.447643649)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/447643649 · แก้ล่าสุด / modified 2024-05-13 · อ่าน / read 2026-12-15

PI เข้าร่วมอัตโนมัติ ไม่ต้องทำอะไร สมาชิก (TM) ได้อีเมลเชิญหลัง PI เพิ่มชื่อ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. เปิดอีเมลเชิญ → "Join the project" → ไปหน้า Login/Register ของ thaisc.io → login (ยังไม่มีบัญชี: สมัครตามหน้า registration)
2. อ่านและติ๊กยอมรับ TM Agreement, Usage Policy, Computing Resource Usage Agreement
3. "JOIN THIS PROJECT"
4. บัญชี LANTA พร้อมใน 1-3 วันทำการ แจ้งทางอีเมล
- อีเมลแจ้งบัญชี LANTA มี QR และ secret key ของ Authenticator ตามหน้า Howto Add Google Authenticator (ด้านล่าง) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: https://thaisc.io

## Adding New Team Member (p.394527286)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394527286 · แก้ล่าสุด / modified 2024-02-28 · อ่าน / read 2026-12-15

PI ทำบน thaisc.io: Login → "User Dashboard" → กด project proposal → "Additional Services, click here!" → "Add a Team Member"
→ ใส่ชื่อ นามสกุล อีเมล หน่วยงาน → "SUBMIT" → สมาชิกได้อีเมลเชิญ → หลังสมาชิกตอบรับ ThaiSC สร้างบัญชีและส่งข้อมูลให้
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: https://thaisc.io

## Requesting for Service Node-Hour (SHr) (p.394527480)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394527480 · แก้ล่าสุด / modified 2024-02-28 · อ่าน / read 2026-12-15

PI ทำบน thaisc.io: Login → "User Dashboard" → project proposal → "Additional Services, click here!" → "Service Node-Hour
Request" → ใส่งบและเหตุผล → "NEXT" → ตรวจ/แก้ข้อมูลออกเอกสาร ("EDIT") → "SUBMIT" → "CLOSE" → ดูที่ "Notification of Service
Request pending approval" (สถานะ Submitted → Approved) → **หลังชำระเงินเสร็จ** SHr ทั้งหมดจึงขึ้นเป็น allocated SHr และได้อีเมลแจ้ง
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ระยะเวลาสูงสุดของ ticket เพิ่ม SHr/พื้นที่: 5 วันทำการ (หน้า Support) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- หลังได้ SHr แล้วเช็กยอดจริงด้วย `sbalance` (ยอดจาก `sbalance` ถือเป็นหลัก) [อ่านสดแล้ว / read live]
  verify: `sbalance`

## Requesting for Project Home Storage Expansion (p.394264980)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394264980 · แก้ล่าสุด / modified 2024-02-28 · อ่าน / read 2026-12-15

PI ทำบน thaisc.io: Login → "User Dashboard" → project proposal → "Additional Services, click here!" → "Project Home Expansion
Request" → "Add another storage size" (เลือกขนาด หรือพิมพ์ตัวเลขเอง) → ใส่ขนาดและเหตุผล → "NEXT" → "SUBMIT" → "CLOSE" → ดูสถานะที่
"Notification of Service Request pending approval" (Submitted → Approved) → ThaiSC ขยายพื้นที่และแจ้งทางอีเมล; ขนาดปัจจุบันแสดงในหน้า
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ก่อนขอเพิ่ม ให้เช็กก่อนว่าไฟล์นับผิดที่หรือเปล่า (group ผิด, ดู `faq-troubleshooting.md` "Incorrect storage quota") [ของเรา / ours]
  verify: `myquota`

## Requesting for Extend Project Duration (p.477134853)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/477134853 · แก้ล่าสุด / modified 2024-06-21 · อ่าน / read 2026-12-15

PI ทำบน thaisc.io: Login → "User Dashboard" → project proposal → "Additional Services, Click Here!" → "Request to Extend Project
Duration HPC" → กดไอคอนปฏิทินเลือกวันสิ้นสุดใหม่ (HPC Resource Usage End date) + เหตุผล → "NEXT" → "SUBMIT" → "CLOSE" → ติดตามที่
"Notification of Service Request Pending Approval" (Submitted → Approved) → แจ้งทางอีเมล วันสิ้นสุดใหม่แสดงเอง
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- วันหมดอายุของ project ดูได้จากเว็บ ไม่มีคำสั่งบนเครื่องที่อ่านแล้วว่าบอกวันนี้ เตือนนักวิจัยล่วงหน้าเมื่อใกล้หมด [ของเรา / ours]
  verify: https://thaisc.io

## Login to LANTA (p.394559489)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394559489 · แก้ล่าสุด / modified 2024-02-28 · อ่าน / read 2026-12-15

LANTA บังคับ 2FA [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. **ตั้ง Authenticator** (ครั้งแรกเท่านั้น): ติดตั้ง Google Authenticator (Android / iPhone & iPad) → สแกน QR จากลิงก์ในอีเมลของ
   ThaiSC → ได้รหัส 6 หลักที่ใช้ตอน login
2. **Windows (MobaXterm)**: Session → SSH → `Remote host: lanta.nstda.or.th`, `Specify username: <user>` → OK → ใส่ password →
   "Verification code" = รหัสจาก Authenticator; ครั้งแรกถูกบังคับเปลี่ยน password และ **ต้องพิมพ์ password เก่าซ้ำอีกครั้งก่อนตั้งใหม่**
3. **macOS/Linux**:
   ```bash
   ssh <user>@lanta.nstda.or.th     # password -> "Verification code" (6 หลัก)
   ```
   ครั้งแรก: `Current password:` (รหัสจากอีเมลลงทะเบียน), `New password:`, `Retype new password:`
4. เห็น welcome message = เข้าได้แล้ว
- รหัสจาก Authenticator ถูกถามทุกการ login ใหม่ (ssh, scp, sftp, รวม transfer node) [อ่านสดแล้ว / read live]
- agent ไม่พิมพ์ password ลงแชต ไม่เก็บไว้ใน repo; วิธีให้ agent ทำงานด้วย login เดียวต่อ session อยู่ที่ `../SKILL.md` §1 [ของเรา / ours]
- การเปลี่ยน password ครั้งแรกให้นักวิจัยทำเองใน terminal ของตัวเอง: askpass ของ SKILL.md ตอบทุก prompt ที่มีคำว่า `pass`
  ด้วย password ในไฟล์ จึงจะตอบ `New password:` ด้วยรหัสเดิม ใช้กับขั้นนี้ไม่ได้ [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394559489

## การ Login เข้าระบบ LANTA โดยใช้โปรแกรม Visual Studio Code (p.570195972)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/570195972 · แก้ล่าสุด / modified 2024-09-12 · อ่าน / read 2026-12-15

ใช้ extension **SSH FS** ของ VS Code (ไม่ใช่ Remote-SSH) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. Extensions → ค้น "SSH FS" → ติดตั้ง
2. "Open a Remote Window" (มุมล่างซ้าย) → "Open settings and edit configurations" → Add → ตั้งชื่อ → Save → Back → เลือก config ที่สร้าง
3. กรอก `Host = lanta.nstda.or.th`, `Root = /home/<user>` หรือ `/project/<project-dir>/`, `Username = <user>`, `Password` → Save
4. Terminal: SSH FS → "Open remote SSH terminal" → ใส่ Password และ "Activation code" (= รหัสจาก Authenticator)
5. Workspace: SSH FS → "Add as Workspace folder" → Password + Activation code → เปิดแก้ไฟล์บน LANTA ใน VS Code ได้
- หน้าให้เก็บ password ไว้ใน settings ของ VS Code; เราแนะนำให้เว้นว่างไว้ ให้ถามทุกครั้ง [ของเรา / ours]
- อย่าใช้ Remote-SSH: มันติดตั้งและรัน server process บน login node ซึ่งนโยบายไม่ได้อนุญาต (`../SKILL.md` usage rule 6)
  ส่วน SSH FS แค่เปิดไฟล์และ terminal ผ่าน ssh [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/570195972

## Howto Add Google Authenticator (PREP p.431980548)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/431980548 · แก้ล่าสุด / modified 2026-05-01 · อ่าน / read 2026-12-15

หน้านี้ใช้ Chrome extension "Authenticator" (ลิงก์ Chrome Web Store ในหน้า) มีสามวิธี [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. **จาก QR**: เปิด URL ในอีเมลแจ้งเรื่อง Google Authenticator → กดปุ่ม scan ของ extension → เลือก QR ที่เปิดไว้ → ขึ้นว่า add สำเร็จ
2. **ใส่ secret key เอง**: คลิกไอคอน Authenticator บนแถบ extension → รูปปากกา → `+` → Manual Entry → กรอกจากอีเมล
   "[ThaiSC] ขอแจ้งรายละเอียดการเข้าใช้ทรัพยากร LANTA Supercomputer ภายใต้โครงการ <project>": `issuer: lanta`,
   `secret key` (จากอีเมล), `username: <user>` → OK
3. **Import QR Image** จากไฟล์รูปที่แนบในอีเมล
- แอป TOTP ตัวไหนก็ใช้ได้แบบเดียวกัน (Google Authenticator บนมือถือ ตามหน้า Login) [ของเรา / ours]
- secret key คือรหัสลับ: ห้ามวางในแชต ใน repo หรือใน ticket; agent ไม่เคยขอดู secret key [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/431980548

## Mobaxterm (PREP p.313786402)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/313786402 · แก้ล่าสุด / modified 2023-08-07 · อ่าน / read 2026-12-15

ล้างค่าที่ MobaXterm จำไว้: ล้าง configuration → สร้าง session ใหม่ → ตั้ง "Save sessions passwords" เป็น **Never** → ลบ
username/password ที่เก็บไว้ ("Delete all" หรือ "Delete selected") → OK → ต่อ `lanta.nstda.or.th` แล้วใส่รหัสจาก Authenticator
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ความหมาย: อย่าให้ MobaXterm จำ password ของ LANTA [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/313786402

## Passwordless for LANTA (PREP p.314343435)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/314343435 · แก้ล่าสุด / modified 2026-06-08 · อ่าน / read 2026-12-15

**นี่คือหน้าของ ThaiSC ที่สอน login ด้วย SSH key การจะใช้หรือไม่เป็นทางเลือกของนักวิจัยเอง ทำเองผ่านหน้านี้ agent ไม่สร้าง
ไม่ติดตั้ง และไม่ใช้ key เองโดยพลการ** (`../SKILL.md` §6g "SSH keys") [ของเรา / ours]

สิ่งที่หน้าเขียน [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ใน MobaXterm (แท็บ `+`): `ssh-keygen -t ed25519` → Enter (ใช้ชื่อ default หรือเปลี่ยนได้) → **ตั้ง passphrase สองครั้ง** →
  `ssh-copy-id -i .ssh/id_ed25519.pub <user>@lanta.nstda.or.th` (ขั้นนี้ถาม password และรหัสจาก Authenticator) →
  `cp .ssh/id_ed25519 ~/Desktop/` → ใน MobaXterm: edit session ของ `lanta.nstda.or.th` → Advanced SSH settings → ติ๊ก
  "Use private key" → เลือกไฟล์ `id_ed25519`
- บน Linux: `ssh-keygen -t ed25519` (default) → `ssh-copy-id ...` → `cp ~/.ssh/id_ed25519 .` แล้ว "download your privatekey file
  ... to your computer"
- ส่วน Linux ของหน้าจึงสร้าง private key บนเครื่องที่รัน `ssh-keygen` แล้วให้คัดออกมา ถ้ารันบน LANTA สำเนา key จะค้างอยู่บน LANTA [ของเรา / ours]
- หน้า **ไม่ได้บอก** ว่าหลังติดตั้ง key แล้ว LANTA ยังถามรหัสจาก Authenticator อีกหรือไม่ (ยังไม่รู้) [ของเรา / ours]
- ข้อควรระวังและกฎทั้งหมดเรื่อง key อยู่ที่ `../SKILL.md` §6g "SSH keys" (เช่น ไม่ทำ key ที่ไม่มี passphrase) [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/314343435

## PasswordLess for user login tara (PREP p.197263361)
ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/197263361 · แก้ล่าสุด / modified 2023-08-08 · อ่าน / read 2026-12-15

**หน้านี้เป็นของเครื่อง TARA (`tara.nstda.or.th`) ไม่ใช่ LANTA** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- สอน key login บน TARA: `ssh-keygen -t ecdsa -b 521` (passphrase ใส่หรือไม่ก็ได้ตามหน้า) → `ssh-copy-id -i ~/.ssh/id_ecdsa.pub <user>@tara.nstda.or.th`
  → คัด private key `id_ecdsa` ออกมาเก็บบนเครื่องตัวเอง (MobaXterm sftp, หรือ WinSCP โดยสร้างโฟลเดอร์ `privatekey` บน TARA แล้ว `cp`
  key ใส่) → ตั้งใน MobaXterm / PuTTY / WinSCP; ท้ายหน้ามีสำเนาขั้นตอน Passwordless for LANTA และข้อความอ้างอิงเรื่องเลือก
  algorithm (rsa 4096, ecdsa 521, ed25519)
- สำหรับ LANTA ใช้หน้า PREP p.314343435 แทน; กฎ SSH key เดียวกัน (`../SKILL.md` §6g): เป็นทางเลือกของนักวิจัยผ่านหน้าของ ThaiSC
  agent ไม่สร้าง ไม่ติดตั้ง ไม่ใช้ key เอง [ของเรา / ours]
- การคัด private key ไปไว้ในโฟลเดอร์บนเครื่อง server ตามหน้า ทิ้งสำเนา key ไว้ในที่ที่คนอื่นอาจเห็น ถ้าทำต้องลบทิ้งทันที [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/PREP/pages/197263361
