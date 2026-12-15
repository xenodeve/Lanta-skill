# SHr ค่าใช้จ่ายและยอดคงเหลือ (Billing and SHr)

ไฟล์นี้ย่อเนื้อหาจากหน้าคู่มือทางการของ ThaiSC (ไม่ใช่เอกสารทางการ) อ่านเมื่อ 2026-12-15 ความหมายของป้ายกำกับ
(`[อ่านสดแล้ว / read live]`, `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`, `[ของเรา / ours]`, `**[เสียเงิน / PAID]**`,
`**[หน้าเก่า / OUTDATED]**`) ดูที่ [`README.md`](README.md) ในโฟลเดอร์เดียวกัน

บรรทัด `verify:` คือคำสั่งอ่านอย่างเดียวที่รันบน frontend (`lanta.nstda.or.th`) หรือ URL ค่าบนเครื่องจริงชนะไฟล์นี้ทุกครั้ง; รายละเอียดเต็มและแหล่งที่มา
อยู่ใน SKILL.md §3 (ไฟล์นี้ย่อจากที่นั่น ถ้าขัดกันให้ถือ SKILL.md) [ของเรา / ours]

## SHr คิดอย่างไร (สรุปจาก SKILL.md §3)

- **SHr** (service unit hour) = 1 ชั่วโมงของ compute node หนึ่งเครื่อง (128 core) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- สูตร: billing-minutes ของงาน = `billing` ใน `AllocTRES` x นาทีที่รัน; **SHr = billing-minutes / 7680** (7680 = 128 core x 60 นาที)
  อ่านจากซอร์สของ `sbalance` [อ่านสดแล้ว / read live]
- ยอดของโปรเจกต์เก็บใน QoS ชื่อเดียวกับ account เป็น `GrpTRESMins billing = <SHr> x 7680`, flag `NoDecay` (ไม่เติมเอง)
  เช่นโปรเจกต์ 108 SHr มี `GrpTRESMins billing=829440` [อ่านสดแล้ว / read live]
  verify: `sacctmgr -n -P show qos <project>`
- **`PriorityFlags=MAX_TRES`**: `billing` ของงานคือค่า**มากที่สุด**ของ TRES ที่คูณน้ำหนักแล้ว ไม่ใช่ผลรวม [อ่านสดแล้ว / read live]
  verify: `scontrol show config | grep PriorityFlags`

**น้ำหนัก billing ต่อ partition** [อ่านสดแล้ว / read live]:

| partition | `TRESBillingWeights` | SHr ต่อ node-ชั่วโมง | verify |
|---|---|---|---|
| `compute`, `compute-devel`, `compute-long` | `CPU=1.0` | 1 **[เสียเงิน / PAID]** | `scontrol show partition compute -o \| grep -o 'TRESBillingWeights=[^ ]*'` |
| `gpu`, `gpu-devel` | `CPU=6.0,GRES/gpu=96.0,mem=0.75G` | 3 (เต็ม node: 4 x 96 = 64 x 6 = 384) **[เสียเงิน / PAID]** | `scontrol show partition gpu -o \| grep -o 'TRESBillingWeights=[^ ]*'` |
| `memory`, `memory-long` | `CPU=4,mem=.128G` | 4 **[เสียเงิน / PAID]** | `scontrol show partition memory -o \| grep -o 'TRESBillingWeights=[^ ]*'` |
| `compute-limited` | `CPU=0.0` | 0 (ฟรี) | `scontrol show partition compute-limited -o \| grep -o 'TRESBillingWeights=[^ ]*'` |
| `gpu-limited` | `CPU=0.0,GRES/gpu=0.0` | 0 (ฟรี) | `scontrol show partition gpu-limited -o \| grep -o 'TRESBillingWeights=[^ ]*'` |
| `memory-limited` | `CPU=0.0,mem=0.0` | 0 (ฟรี) | `scontrol show partition memory-limited -o \| grep -o 'TRESBillingWeights=[^ ]*'` |

(`compute-devel`, `compute-long`, `gpu-devel`, `memory-long` เช็กด้วยคำสั่งเดียวกันโดยเปลี่ยนชื่อ partition) งาน smoke บน `gpu-limited`
(`--gpus=1 -c 16`, 5 นาที) ไม่มี `billing` ใน `AllocTRES` และ `sbalance` ไม่ขยับ: ฟรีจริง [อ่านสดแล้ว / read live]
น้ำหนักเปลี่ยนได้โดยไม่แจ้ง จึงเช็กทุกครั้งก่อนส่ง (guard `free-sbatch`) [ของเรา / ours]

**ตัวอย่างบน `gpu` / `gpu-devel`** **[เสียเงิน / PAID]** (คำนวณจากน้ำหนักและสูตรที่อ่านสดด้านบน ยังไม่ได้รันงานเสียเงินจริง) [ของเรา / ours]:

| งาน | billing | SHr ต่อชั่วโมง |
|---|---|---|
| A100 1 ใบ, `-c 16`, memory ตั้งต้น (121.6 GB) | max(96, 96, 91.2) = 96 | **0.75** |
| A100 1 ใบ, `-c 17` | 102 (CPU เป็นตัวกำหนด) | 0.80 |
| A100 1 ใบ, `-c 64` | 384 | 3.00 (ราคาเต็ม node) |
| A100 2 ใบ, `-c 32` | 192 | 1.50 |
| A100 4 ใบ (เต็ม node) | 384 | **3.00** |
| A100 1 ใบ 10 นาที | 96 | รวม 0.125 SHr |
| อะไรก็ได้บน `gpu-limited` | 0 | **0** |

- ดังนั้น **1 SHr = 1.33 A100-ชั่วโมงบน `gpu`** (108 SHr = 144 A100-ชั่วโมง = 36 GPU node-ชั่วโมง; `sbalance -g` ให้ 36.00 ตรงกัน) [ของเรา / ours]
- กฎ: ต่อ GPU ขอไม่เกิน 16 CPU และ 128 GB ไม่อย่างนั้น CPU หรือ memory จะเป็นตัวกำหนดราคา [ของเรา / ours]
- Slurm กัน SHr ของ **คำขอทั้งหมด** (`-t` x billing) ตอนส่ง: ขอเกินยอดคงเหลือ งานจะค้าง `QOSGrpBillingMinutes` ตลอด จึงขอเท่าที่ต้องใช้
  (ดู [`slurm-jobs.md`](slurm-jobs.md) หัวข้อ Checking Job status) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**ราคา (หน้าทางการ อ่าน 2026-12-15; รองจากเครื่อง และเปลี่ยนได้)** [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ยกเว้นที่ระบุ:
- อัตรา SHr: compute node 1 ต่อ node-ชั่วโมง, memory node 4, GPU node 3, **GPU การ์ด 0.75 ต่อการ์ด-ชั่วโมง**; ตัวเลข SHr ชุดนี้ตรงกับน้ำหนัก billing ที่อ่านสด [อ่านสดแล้ว / read live]
- หน่วยงานรัฐ / การศึกษาในไทย **15 บาทต่อ SHr**; บริษัทจดทะเบียนในไทย 45 บาทต่อ SHr; บริษัทต่างชาติไม่มีอัตราแสดงบนหน้า (ตัวเลข "70 บาท"
  ที่เห็นที่อื่นไม่อยู่บนหน้า: ยังไม่ยืนยัน)
- ตัวอย่างบนหน้า: compute node-ชั่วโมง 1 SHr x 15 = 15 บาท; GPU node-ชั่วโมง 3 SHr x 15 = 45 บาท; ดังนั้น A100 1 ชั่วโมง = 0.75 x 15 = 11.25 บาท
  ที่อัตราการศึกษา และ 108 SHr ราว 1,620 บาท
- งบขั้นต่ำต่อโปรเจกต์ 5,000 บาท; โปรเจกต์มีอายุ 1 ปีนับจากวันได้ account (โปรเจกต์แบบจ่ายเงิน; POC มีวันของตัวเอง); รวม Project Home 5 TB,
  User Home 100 GB; หน้านี้ไม่ได้พูดถึง partition ฟรี
- ห้ามบอกราคาเป็นบาทว่าเป็นปัจจุบันโดยไม่บอกอัตราและวันที่ และต้องถามนักวิจัยว่าโปรเจกต์ใช้อัตราไหน (POC หรือโปรเจกต์ที่ได้ทุนอาจไม่ได้จ่ายต่อ SHr) [ของเรา / ours]

verify: https://thaisc.io/th/pricing

## Checking remaining resources (p.311984129)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/311984129 · แก้ล่าสุด / modified 2024-05-13 · อ่าน / read 2026-12-15

**ใช้ทำอะไร:** ดูว่าโปรเจกต์เหลือ SHr เท่าไร ใครใช้ไปเท่าไร และแปลงเป็น node-ชั่วโมงได้กี่ชั่วโมง

**`sbalance`** (อ่านอย่างเดียว ใช้บน frontend) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] หน้าตาผลบนเครื่องจริง [อ่านสดแล้ว / read live]:

```
Account    Descr   Remaining(%)  Allocation(SHr)        Used(SHr)   Remaining(SHr)
----------------------------------------------------------------------------------
<project>  <descr>      100.00%           108.00             0.00           108.00
```

ลำดับคอลัมน์ในหน้าคู่มือ (`Allocation`, `Remaining`, `Used`) **[หน้าเก่า / OUTDATED]**: ตอนนี้เป็น `Allocation(SHr) Used(SHr) Remaining(SHr)`
อ่านตามชื่อหัวคอลัมน์ ไม่ใช่ตามตำแหน่ง [อ่านสดแล้ว / read live] คอลัมน์แรกคือ account ที่ใช้กับ `-A` [ของเรา / ours]
verify: `sbalance`

**ตาราง SHr ต่อ node-ชั่วโมงในหน้า** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]: compute-devel 1, compute 1, memory 4, gpu-devel 3, gpu 3;
ถ้าไม่ขอเต็ม node คิดตามสัดส่วนทรัพยากรที่ขอ ตารางนี้ขาดแถว `-limited` (0, ฟรี) และ `-long` (compute-long 1, memory-long 4) ซึ่งมีบนเครื่องจริง
**[หน้าเก่า / OUTDATED]** [อ่านสดแล้ว / read live] ดูตารางน้ำหนักด้านบน
verify: `scontrol show partition gpu -o | grep -o 'TRESBillingWeights=[^ ]*'`

**ดูการใช้รายคน:** `sbalance -d` คอลัมน์ `Account User Used(%) Used(SHr)` (หน้าคู่มือมีแถว `Total` ด้วย) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
หัวคอลัมน์ยืนยันแล้ว แต่ยังไม่เห็นแถวข้อมูลเพราะยังไม่มีการใช้ [อ่านสดแล้ว / read live]
verify: `sbalance -d`

**แปลงเป็น node-ชั่วโมงคงเหลือ:** `-c` (compute), `-m` (memory), `-g` (gpu) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
ตัวอย่าง `-g` ในหน้าได้อัตรา 3.5 SHr ต่อ node-ชั่วโมง **[หน้าเก่า / OUTDATED]**: ตอนนี้ `-g` ใช้ 3.0 (108 SHr -> 36.00), `-c` 1.0 (108.00),
`-m` 4.0 (27.00) [อ่านสดแล้ว / read live]
verify: `sbalance -g`

option อื่นที่หน้าไม่ได้บอก (`sbalance` 0.2.3): `-X/--exact` (ใช้ sacct), `-S/--start`, `--estimate {compute,gpu,memory}`, `-o/--format`,
`--csv` / `--json` / `--table`, `--output FILE`, `-v`, `-V` [อ่านสดแล้ว / read live]
verify: `sbalance --help`

ผลของ `sbalance` เป็นตัวตัดสินสุดท้าย ถ้าขัดกับ `sbill` (ข้อความใน `sbill` เอง) [อ่านสดแล้ว / read live] ยอดเพิ่มหรือขยายอายุ: PI ยื่นผ่าน thaisc.io
(User Dashboard > Additional Services) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: https://thaisc.io/th/pricing

## Checking spent SHr in jobs (p.557776898)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/557776898 · แก้ล่าสุด / modified 2025-05-30 · อ่าน / read 2026-12-15

**ใช้ทำอะไร:** ดูว่าแต่ละงานใช้ SHr ไปเท่าไร

**`sbill`** มีบน frontend `lanta.nstda.or.th` เท่านั้น ไม่มีบน transfer node; ค่าตั้งต้นแสดงงานที่รันวันนี้ อัปเดตแบบเรียลไทม์
[จากคู่มือ ยังไม่ได้ลอง / guide, untried] เวอร์ชันบนเครื่อง 1.5.2 (21-May-2025) นับบัญชีตั้งแต่ 2024-02-01 ช่วงตั้งต้นคือวันนี้ 00:00 ถึงตอนนี้;
ถ้าไม่มีงานจะขึ้น `*** No (associated) jobs to be displayed ***` [อ่านสดแล้ว / read live]
verify: `sbill --help`

คอลัมน์ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]: `JobID JobName Account Partition NCPUS NGPUS Elapsed State SHr` และบรรทัดสรุป
`Total SHr spent`, `Total CPU-core-hour granted`, `Total GPU-card-hour granted`, `Total displayed/filtered jobs`
ตัวอย่างในหน้ามีงานบน `gpu` และ `memory` **[เสียเงิน / PAID]**: งาน 4 GPU บน `gpu` 64 core 10 วินาที = 0.008 SHr ตรงกับอัตรา 3 SHr ต่อ
node-ชั่วโมง [ของเรา / ours]

**option ที่หน้าให้** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:

```
sbill -j <jobid>[,<jobid>...]              # เฉพาะงานที่ระบุ
sbill -S <start> -E <end>                  # ตามช่วงเวลา (ช่วงยาวจะช้า)
sbill -A <project>                         # เฉพาะ account
sbill -o default,SHrPerHour -j <jobid>     # SHr ต่อชั่วโมงของงาน
sbill -l
sbill --help
```

- ความหมายของ `-S` / `-E` ในหน้าคู่มือ ("start after -S", "before -E") **[หน้าเก่า / OUTDATED]**: ตาม `sbill --help` บนเครื่อง
  `-S` = งานที่ **จบ** หลังเวลานี้, `-E` = งานที่ **เริ่ม** ก่อนเวลานี้ [อ่านสดแล้ว / read live]
- รูปแบบวันที่: หน้าบอก `MM/DD/YY`; บนเครื่องรับ `YYYY-MM-DD[THH:MM[:SS]]`, `MM/DD[/YY]`, `MMDD[YY]`, `MM.DD[.YY]`, `now-1day` ฯลฯ ด้วย
  [อ่านสดแล้ว / read live]
- ยอดรวมรายสัปดาห์/เดือนให้ตรง ใช้ `--trim` (ตัดส่วนของงานที่คร่อมขอบช่วง); รายละเอียด `sbill --helptruncate` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  `-T/--trim/--truncate` และ `--helptrim/--helptruncate` มีจริง [อ่านสดแล้ว / read live]
- option อื่นบนเครื่อง: `--name`, `-u`, `-p`, `--state`, `-X/--summary`, `--sum-by-account`, `--sum-by-user`, `--to_csv`; ตัวแปร `SBILL_FORMAT`
  ตั้งคอลัมน์ตั้งต้น [อ่านสดแล้ว / read live]

เช็กว่างานฟรีไม่เสียเงินจริง [ของเรา / ours]: `sbill -j <jobid>` ควรได้ SHr 0 (หรือ <0.01) และ
`sacct -j <jobid> -X -o JobID,Partition,Elapsed,AllocTRES%60,State` ไม่มี `billing=` ที่มากกว่า 0; แล้ว `sbalance` ต้องไม่ขยับ
verify: `sbill -j <jobid>`
