# การส่งและจัดการงานด้วย Slurm (Slurm jobs)

ไฟล์นี้ย่อเนื้อหาจากหน้าคู่มือทางการของ ThaiSC (ไม่ใช่เอกสารทางการ) อ่านเมื่อ 2026-12-15 ความหมายของป้ายกำกับ
(`[อ่านสดแล้ว / read live]`, `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`, `[ของเรา / ours]`, `**[เสียเงิน / PAID]**`,
`**[หน้าเก่า / OUTDATED]**`) ดูที่ [`README.md`](README.md) ในโฟลเดอร์เดียวกัน

บรรทัด `verify:` คือคำสั่งอ่านอย่างเดียวที่รันบน frontend (`lanta.nstda.or.th`) ค่าบนเครื่องจริงชนะไฟล์นี้ทุกครั้ง [ของเรา / ours]

## ตาราง partition (อ่านสด 2026-12-15)

หน้าคู่มือแสดงแค่ 5 partition (compute, compute-devel, gpu, gpu-devel, memory); บนเครื่องจริงมี 10 partition [อ่านสดแล้ว / read live]
Slurm บนเครื่องคือ 25.05.4 (คู่มือเขียน 24.05) **[หน้าเก่า / OUTDATED]** [อ่านสดแล้ว / read live]
verify: `sinfo --version`

ค่าทั้งตารางนี้ [อ่านสดแล้ว / read live] (`scontrol show partition`, `sinfo -s`, `sacctmgr show qos`) ส่วน "ฟรี / เสียเงิน" ดูจาก
`TRESBillingWeights`: ทุกค่าเป็น 0 = ฟรี

| partition | nodes | เวลาสูงสุด | ไม่ใส่ `-t` ได้ | จำกัดเพิ่ม | billing weights | ค่าใช้จ่าย | verify |
|---|---|---|---|---|---|---|---|
| `compute` (ค่าตั้งต้น `*`) | 155 `lanta-c-[001-155]` | 5 วัน | 6 ชม. | `DefMemPerCPU`=`MaxMemPerCPU` 1900 MB | `CPU=1.0` | **[เสียเงิน / PAID]** | `scontrol show partition compute -o` |
| `compute-limited` | 155 (โหนดเดียวกับ compute) | 1 วัน | 6 ชม. | MaxNodes 4; QoS `limitedqueue`: รันพร้อมกัน 5 งานต่อโปรเจกต์ | `CPU=0.0` | ฟรี | `scontrol show partition compute-limited -o` |
| `compute-devel` | 5 `lanta-c-[156-160]` | 2 ชม. | 30 นาที | ไม่จำกัดจำนวน node (คู่มือเขียน 2 node **[หน้าเก่า / OUTDATED]**) | `CPU=1.0` | **[เสียเงิน / PAID]** | `scontrol show partition compute-devel -o` |
| `compute-long` | 2 `lanta-c-[141-142]` | 10 วัน | 5 วัน | QoS `longqueue`: 1 node (128 CPU) ต่องาน, 1 งานต่อโปรเจกต์ | `CPU=1.0` | **[เสียเงิน / PAID]** | `scontrol show partition compute-long -o` |
| `gpu` | 174 `lanta-g-[001-174]` | 5 วัน | 6 ชม. | `DefMemPerCPU` 7600 MB | `CPU=6.0,GRES/gpu=96.0,mem=0.75G` | **[เสียเงิน / PAID]** | `scontrol show partition gpu -o` |
| `gpu-limited` | 143 `lanta-g-[032-174]` | 1 วัน | 6 ชม. | MaxNodes 4; `QoS=N/A` (ไม่มีเพดาน 5 งาน); `DefMemPerCPU` 7600 MB | `CPU=0.0,GRES/gpu=0.0` | ฟรี | `scontrol show partition gpu-limited -o` |
| `gpu-devel` | 2 `lanta-g-[175-176]` | 2 ชม. | 30 นาที | มีแค่ 2 node มักรอนานที่สุด | เหมือน `gpu` | **[เสียเงิน / PAID]** | `scontrol show partition gpu-devel -o` |
| `memory` | 10 `lanta-m-[001-010]` | 5 วัน | 6 ชม. | `DefMemPerCPU` 32000 MB | `CPU=4,mem=.128G` | **[เสียเงิน / PAID]** | `scontrol show partition memory -o` |
| `memory-limited` | 2 `lanta-m-[007-008]` | 2 วัน | 6 ชม. | MaxNodes 2; QoS `limitedqueue` (5 งาน) | `CPU=0.0,mem=0.0` | ฟรี | `scontrol show partition memory-limited -o` |
| `memory-long` | 2 `lanta-m-[009-010]` | 10 วัน | 5 วัน | QoS `longqueue` | เหมือน `memory` | **[เสียเงิน / PAID]** | `scontrol show partition memory-long -o` |

- partition ซ้อนกัน: `-limited` และ `-long` ใช้ node ร่วมกับ partition หลัก [อ่านสดแล้ว / read live]
- ข้อความ motd เคยประกาศว่า `-limited` ฟรี "until October 25, 2025"; วันที่ 2026-12-15 weights ยังเป็น 0 [อ่านสดแล้ว / read live] การฟรีเปลี่ยนได้
  โดยไม่แจ้ง จึงส่งงานฟรีผ่าน guard `free-sbatch` เท่านั้น ซึ่งเช็ก weights ใหม่ทุกครั้ง (SKILL.md §3) [ของเรา / ours]
  verify: `scontrol show partition gpu-limited -o | grep -o 'TRESBillingWeights=[^ ]*'`
- งานจะถูกฆ่าตรงเวลา `-t` พอดี (`OverTimeLimit` 0; SIGTERM แล้ว SIGKILL ตามมา 30 วินาที) [อ่านสดแล้ว / read live]
  verify: `scontrol show config | grep -E 'OverTimeLimit|KillWait'`
- เพดานต่อโปรเจกต์ (QoS ชื่อเดียวกับ account): CPU 5120, GPU 160, รันพร้อมกัน 256 งาน, ส่งค้างได้ 1000 งาน; ไม่มีเพดานรายคน [อ่านสดแล้ว / read live]
  verify: `sacctmgr -n -P show qos <project>`
- maintenance แบบจองบาง node มีบ่อย [อ่านสดแล้ว / read live] verify: `scontrol show res`
- งานแบบ partition เสียเงิน ต้องได้ OK จากผู้อนุมัติสำหรับงานนั้น พร้อม SHr ที่คาดว่าจะใช้ (SKILL.md กฎข้อ 3); งานฟรีส่งผ่าน `free-sbatch` [ของเรา / ours]

## Managing your HPC jobs (p.260145218)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/260145218 · แก้ล่าสุด / modified 2024-02-28 · อ่าน / read 2026-12-15

หน้าสารบัญ ไม่มีเนื้อหาของตัวเอง ด้านล่างมีหน้า: Checking LANTA HPC Status, Checking Job status, Cancel Job, Checking remaining resources
(อยู่ใน [`billing.md`](billing.md)), Job array [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## Checking LANTA HPC Status (p.260636673)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/260636673 · แก้ล่าสุด / modified 2023-02-26 · อ่าน / read 2026-12-15

**ใช้ทำอะไร:** ดูสถานะเครื่องทั้งระบบด้วย `sinfo` (อ่านอย่างเดียว) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

ความหมายคอลัมน์ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- `PARTITION` ชื่อ partition (`*` = ค่าตั้งต้นถ้าไม่ใส่ `-p`)
- `AVAIL` `up` = ใช้ได้, `down` = ใช้ไม่ได้
- `TIMELIMIT` เวลาสูงสุดที่งานหนึ่งรันต่อเนื่องได้ (`วัน-ชม:นาที:วินาที`)
- `NODES` จำนวน node ในแถวนั้น
- `STATE` `idle` = ว่าง, `alloc` = ทุก core ถูกใช้, `mix` = ถูกใช้บางส่วน (และ `down` / `maint` สำหรับ node ที่เสียหรือซ่อม)
- `NODELIST` ชื่อ node

ตัวอย่าง `sinfo` ในหน้านี้ **[หน้าเก่า / OUTDATED]**: แสดง 5 partition และ `compute-devel` 2 node; ตอนนี้มี 10 partition และ `compute-devel` 5 node
(ดูตาราง partition ข้างบน) [อ่านสดแล้ว / read live]
verify: `sinfo -s`

เพิ่มเติม [ของเรา / ours]: `sinfo -s` สั้นกว่า (หนึ่งบรรทัดต่อ partition, A/I/O/T = allocated/idle/other/total); ดูความแน่นของคิวด้วย
`squeue -p <p> -h -t PD | wc -l`; ดูช่วงซ่อมด้วย `scontrol show res`; ประกาศของ ThaiSC อยู่ใน motd (`cat /etc/motd`) และ Facebook
`@thaisupercomputer` [อ่านสดแล้ว / read live]

## Checking Job status (p.266469425)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/266469425 · แก้ล่าสุด / modified 2025-11-10 · อ่าน / read 2026-12-15

**ใช้ทำอะไร:** ดูงานของตัวเองว่ารันอยู่ รอคิว หรือติดอะไร

**คำสั่ง:** หน้าคู่มือใช้ `myqueue` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] บนเครื่องจริง `myqueue` ไม่ใช่โปรแกรม แต่เป็น alias
`squeue -u $USER` ใน `/etc/profile.d/zzz-global-aliases.sh` ใช้ได้เฉพาะ login shell; ในสคริปต์หรือ shell ที่ agent ส่งคำสั่งเข้าไป ให้ใช้
`squeue -u $USER` แทน [อ่านสดแล้ว / read live]
verify: `grep myqueue /etc/profile.d/zzz-global-aliases.sh`

คอลัมน์ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]: `JOBID`, `PARTITION`, `NAME`, `USER`, `ST` (สถานะ: `R` รันอยู่, `PD` รอคิว),
`TIME` (เวลาที่รันไปแล้ว), `NODES`, `NODELIST(REASON)` (node ที่ใช้ หรือเหตุผลที่ยังรอ) ดูเหตุผลอย่างเดียว:
`squeue -u $USER -o "%.10i %.14P %.2t %R"` [ของเรา / ours] ตัวอย่างในหน้าใช้ partition `compute` **[เสียเงิน / PAID]**

**เหตุผลที่งานยังรอ (REASON)** [จากคู่มือ ยังไม่ได้ลอง / guide, untried] เว้นแต่ระบุป้ายอื่น:

| REASON | ความหมาย | ทำอะไร |
|---|---|---|
| `Resources` | งานเป็นคิวแรก รอทรัพยากรว่าง | รอ จะรันเองเมื่อมีที่ |
| `Priority` | ยังมีงานอื่นอยู่ก่อน | รอ; `-t` สั้นช่วยให้ backfill หยิบไปรันได้เร็ว (งาน `gpu-limited` สั้น ๆ เริ่มภายใน 2 นาที) [อ่านสดแล้ว / read live] |
| `QOSGrpBillingMinutes` | SHr ที่เหลือไม่พอสำหรับคำขอ **ทั้งหมด** (`-t` x billing) เช็กด้วย `sbalance` | ลด `-t` หรือจำนวน GPU (`scancel` แก้ แล้วส่งใหม่) หรือ PI ซื้อ SHr เพิ่ม; ถ้าเจอบน partition ฟรี ให้หยุดแล้วเช็ก weights ใหม่ [ของเรา / ours] |
| `PartitionTimeLimit` | `-t` เกินเวลาสูงสุดของ partition | `scancel`, แก้ `-t`, ส่งใหม่; เวลาสูงสุดดูจาก `sinfo` |
| `MaxCpuPerAccount` | ใช้ CPU เกินเพดานของโปรเจกต์ (5120) [อ่านสดแล้ว / read live] | รอ จะหายเองเมื่องานอื่นจบ (งานของสมาชิกคนอื่นนับด้วย) |
| `MaxJobPerAccount` | จำนวนงานเกินเพดาน (256 รันพร้อมกัน; 5 บน `compute-limited`/`memory-limited`) [อ่านสดแล้ว / read live] | รอ |
| `ReqNodeNotAvail, Reserved for maintenance` | node เสียหรืออยู่ในช่วงซ่อม (`sinfo` แสดง `down` / `maint`) | ปกติไม่ต้องทำอะไร งานจะรันเมื่อ node กลับมา; ถ้า `sinfo` แสดง `up` แปลว่า `-t` ของงานคร่อมช่วงซ่อม: `scancel` แล้วส่งใหม่ด้วย `-t` ที่จบก่อนช่วงซ่อม (หน้า p.674004993; `../reference-official-guide.md` §4.6) |

Slurm อาจแสดงชื่อแบบ `QOSMaxJobsPerAccountLimit` / `QOSMaxCpuPerAccount` แทนชื่อในคู่มือ; รายการสถานะและเหตุผลเพิ่มเติม (`CD`, `F`,
`TO`, `OOM`, `Dependency`, ...) อยู่ใน SKILL.md §6e [ของเรา / ours]
verify: `scontrol show res`

**FAQ ทำไมติด `QOSGrpBillingMinutes` ทั้งที่ยังมี SHr:** Slurm กัน SHr ไว้สำหรับทรัพยากรที่ขอทั้งก้อนตอนส่ง ตัวอย่างในหน้า: GPU 1 node 4 การ์ด
(`-p gpu -N 1 --gpus=4`) **[เสียเงิน / PAID]** นาน 1 วัน (`-t 24:00:00`) ต้องมีมากกว่า 72 SHr (3 x 24) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
สอดคล้องกับ `AccountingStorageEnforce=associations,limits,safe` [อ่านสดแล้ว / read live] สูตรละเอียดอยู่ใน [`billing.md`](billing.md)
verify: `scontrol show config | grep AccountingStorageEnforce`

เติม SHr: หน้าคู่มือชี้ไปที่ https://thaisc.atlassian.net/wiki/x/_AKEFw (วิธีขอ) และหน้าราคา; หน้าราคาปัจจุบัน (ตาม SKILL.md §3) คือ
https://thaisc.io/th/pricing [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: https://thaisc.io/th/pricing

## Cancel Job (p.267092005)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/267092005 · แก้ล่าสุด / modified 2023-03-02 · อ่าน / read 2026-12-15

**ใช้ทำอะไร:** ยกเลิกงานที่ส่งไปแล้ว ไม่ว่ากำลังรอหรือกำลังรัน [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

```
squeue -u $USER          # ดู JOBID ก่อน (หน้าคู่มือใช้ myqueue)
scancel <jobid>
squeue -u $USER          # เช็กว่าหายไปแล้ว
```

ตัวอย่างในหน้าเป็นงานบน `compute` **[เสียเงิน / PAID]** [จากคู่มือ ยังไม่ได้ลอง / guide, untried] การยกเลิกเปลี่ยนสถานะ ต้องถามผู้ใช้ก่อนทุกครั้ง
(SKILL.md "Before every command" ข้อ 2) และยกเลิกเฉพาะงานของตัวเอง; ยกเลิกทันทีที่งานตอบคำถามได้แล้ว เพื่อไม่ให้เปลือง SHr หรือคิว [ของเรา / ours]
งาน array: `scancel <id>_<task>` ยกเลิกทีละ task (หัวข้อ Job array ด้านล่าง) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
หลังยกเลิกดูสถานะสุดท้ายด้วย `sacct -j <jobid> -X -o JobID,State,Elapsed` (ควรเป็น `CANCELLED`) [ของเรา / ours]

## Running your first job (p.267583491)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/267583491 · แก้ล่าสุด / modified 2024-05-13 · อ่าน / read 2026-12-15

**ใช้ทำอะไร:** ลองส่งงานแรก (สคริปต์พิมพ์ข้อความแล้ว `sleep 60`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

ขั้นตอนในหน้า [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
1. คัดลอก template มาที่ home: `cd; cp -r /project/common/Introduction-to-LANTA/firstJob/ .`
2. `cd firstJob/`
3. แก้ `submit.sh` บรรทัดที่ 7 ให้เป็น account ของโปรเจกต์ (หน้าใช้ `vi`)
4. `sbatch submit.sh`
5. ดูสถานะด้วย `myqueue` (หรือ `squeue -u $USER`)
6. ดูผลด้วย `cat slurm-<jobid>.out` (ไม่ใส่ `-o` ผลจะไปอยู่ในโฟลเดอร์ที่สั่ง `sbatch`)

`/project/common/Introduction-to-LANTA/firstJob/submit.sh` มีอยู่จริงและตรงกับในหน้า (บรรทัด account เป็นตัวอย่าง, `-p compute`) [อ่านสดแล้ว / read live] (`../reference-official-guide.md` §4.2)
verify: `ls /project/common/Introduction-to-LANTA/firstJob/`

สคริปต์ในหน้าใช้ `#SBATCH -p compute` **[เสียเงิน / PAID]** และ account ตัวอย่าง (แทนด้วย `-A <project>`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
งานนี้ใช้ SHr น้อยมาก (1 CPU ราว 1 นาที) แต่ยังเป็นการใช้เงิน จึงต้องเปลี่ยนเป็น partition ฟรี [ของเรา / ours] แบบฟรี [ของเรา / ours]:

```
#!/bin/bash -l
#SBATCH -p compute-limited          # ฟรี (เช็กก่อน: TRESBillingWeights ทุกค่าเป็น 0)
#SBATCH -N 1
#SBATCH --cpus-per-task=1
#SBATCH -t 00:05:00                 # สั้นเท่าที่พอ (หน้าใช้ 1:00:00)
#SBATCH -J firstjob
#SBATCH -A <project>
echo "Welcome to LANTA"
sleep 60
```

- แก้ไฟล์แบบไม่ต้องเปิด editor (agent ส่งคำสั่งผ่าน shell ที่ไม่ interactive; `vi` จะค้าง):
  `sed -i -e 's/^#SBATCH -p compute .*/#SBATCH -p compute-limited/' -e 's/^#SBATCH -A .*/#SBATCH -A <project>/' submit.sh`
  แล้ว `grep '^#SBATCH' submit.sh` เช็กผล [ของเรา / ours]
- ส่งผ่าน guard: `LANTA_LEDGER=/project/<project-dir>/ledger.tsv free-sbatch <who> 'first job' submit.sh` ไม่ใช่ `sbatch` เปล่า
  (SKILL.md §3) [ของเรา / ours]
- หลังจบ: `sacct -j <jobid> -X -o JobID,Partition,Elapsed,AllocTRES%60,State` ต้องไม่มี `billing=` ที่มากกว่า 0 [ของเรา / ours]
- หน้าตั้งชื่องานว่า `fisrtjob` (พิมพ์ผิด ไม่มีผลกับการรัน) [ของเรา / ours]

verify: `scontrol show partition compute-limited -o | grep -o 'TRESBillingWeights=[^ ]*'`

## Job array (p.313032705)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/313032705 · แก้ล่าสุด / modified 2023-08-10 · อ่าน / read 2026-12-15

**ใช้ทำอะไร:** ส่งงานเหมือนกันหลายชิ้นที่ต่างกันแค่ input หรือพารามิเตอร์ ในครั้งเดียว [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

- `#SBATCH --array=0-9` สร้าง 10 งานอิสระ index 0-9 ทุกงานใช้ทรัพยากรตามบรรทัด `#SBATCH` เดียวกัน; หรือ `sbatch --array=0-9 submit.sh`
  [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ถ้าส่งผ่าน `free-sbatch` ต้องใส่ `--array` ในบรรทัด `#SBATCH` เพราะ guard ไม่ส่ง option ต่อให้
  `sbatch` [ของเรา / ours]
- แต่ละ task ได้ตัวแปร `$SLURM_ARRAY_TASK_ID` ใช้เลือกไฟล์ input/output [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- index ต่ำสุด 0 สูงสุดตั้งใน Slurm (`MaxArraySize` 1001 = index สูงสุด 1000) [อ่านสดแล้ว / read live]
  verify: `scontrol show config | grep MaxArraySize`
- แต่ละ task นับเป็นหนึ่งงานในเพดาน: ส่งค้างได้ 1000 และรันพร้อมกัน 256 ต่อโปรเจกต์; 5 บน `compute-limited` / `memory-limited`
  [อ่านสดแล้ว / read live] verify: `sacctmgr -n -P show qos limitedqueue`
- `squeue` แสดงเป็น `<JOBID>_1` ... `<JOBID>_5` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

ตัวอย่างพื้นฐานในหน้าใช้ `--partition=compute` **[เสียเงิน / PAID]**, `-A` ตัวอย่างที่เป็น account จริงของคนอื่น (ต้องเป็น `-A <project>`) และ
`#SBATCH -j test` ซึ่งพิมพ์ผิด ชื่องานคือ `-J` [ของเรา / ours] แบบฟรี [ของเรา / ours] (สร้างโฟลเดอร์ log ก่อน: `mkdir -p <F>/runs`):

```
#!/bin/bash
#SBATCH -p compute-limited
#SBATCH -t 00:10:00
#SBATCH --cpus-per-task=1
#SBATCH -J test
#SBATCH -A <project>
#SBATCH --array=1-5%5
#SBATCH -o <F>/runs/%x-%A_%a.out
./myapp.sh $SLURM_ARRAY_TASK_ID
```

(หน้าคู่มือเขียนผลทุก task ต่อท้าย `output.txt` ไฟล์เดียวด้วย `>>` ซึ่ง task ที่รันพร้อมกันจะเขียนแทรกกัน; แยกไฟล์ต่อ task ปลอดภัยกว่า [ของเรา / ours])

**จำกัดจำนวน task ที่รันพร้อมกัน:** `#SBATCH --array=0-9%2` (รันพร้อมกันได้ 2) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**ตั้งชื่อไฟล์ output/error:** `%A` = job ID หลัก, `%a` = task ID [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

```
#SBATCH --output=test.%A_%a.out
#SBATCH --error=test.%A_%a.err
```

**ยกเลิก** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]: `scancel <id>_3` (task เดียว), `scancel <id>_[1-3]` (เป็นช่วง), `scancel <id>` (ทั้ง array)

**ตัวอย่างขั้นสูง: แบ่งไฟล์ 1000 ไฟล์ใน `files.txt` เป็นกลุ่มละ 50** หน้าคู่มือใช้ `-p compute` **[เสียเงิน / PAID]**, `-c 8`, `--array=1-10`,
`SIZE=50`, `IDXBEG=$(( SLURM_ARRAY_TASK_ID * SIZE ))`, แล้ววน `sed -n ${IDX}p files.txt` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
ตัวอย่างนี้คำนวณผิด: บอกว่า 20 งาน งานละ 50 ไฟล์ แต่ใช้ `--array=1-10` และสูตรนั้นได้บรรทัด 50-549 เท่านั้น (ขาดบรรทัด 1-49 และ 550-1000)
[ของเรา / ours] แบบที่ครอบคลุมครบ [ของเรา / ours] (`mkdir -p <F>/runs` ก่อนส่ง):

```
#!/bin/bash -l
#SBATCH -p compute-limited
#SBATCH -N 1
#SBATCH -c 8
#SBATCH -t 1:00:00
#SBATCH -A <project>
#SBATCH -J job
#SBATCH --array=1-20%5                 # 20 x 50 = 1000; compute-limited รันพร้อมกันได้ 5
#SBATCH -o <F>/runs/%x-%A_%a.out
SIZE=50
INDEX_FILE="files.txt"
IDXBEG=$(( (SLURM_ARRAY_TASK_ID - 1) * SIZE + 1 ))
IDXEND=$(( SLURM_ARRAY_TASK_ID * SIZE ))
for IDX in $(seq $IDXBEG $IDXEND); do
    DATA=$(sed -n "${IDX}p" "$INDEX_FILE")
    ./myapplication "$DATA"
done
```

## Interactive session (p.507150345)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/507150345 · แก้ล่าสุด / modified 2024-07-15 · อ่าน / read 2026-12-15

**ใช้ทำอะไร:** ได้ shell บน compute / memory / GPU node เพื่อ debug ทดสอบสั้น ๆ หรือใช้โปรแกรมที่ต้องมีเทอร์มินัล; เปิด X11 ได้สำหรับดูกราฟิกเล็ก ๆ
[จากคู่มือ ยังไม่ได้ลอง / guide, untried] เป็นงาน Slurm ปกติ คิดเงินตลอดเวลาที่เปิดไว้แม้ไม่ได้ใช้ [ของเรา / ours]

**คำสั่ง `sinteract`** (ของ LANTA เอง มีบน `lanta.nstda.or.th` เท่านั้น ไม่มีบน transfer node) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- ถ้าไม่ระบุ account จะขึ้นเมนูให้เลือก (`[1] ... [q] Quit`, "Please type a selection") [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  บนเครื่องจริงมี `sinteract -A <project>` ข้ามเมนูได้ (v0.10.0) หน้าคู่มือไม่ได้บอก **[หน้าเก่า / OUTDATED]** [อ่านสดแล้ว / read live]
  agent ต้องใส่ `-A` เสมอ เพราะเมนูจะกินคำสั่งถัดไปเป็นคำตอบหรือค้าง [ของเรา / ours]
  verify: `sinteract --help`
- **ค่าตั้งต้น: 1 CPU บน `compute-devel` 30 นาที** [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ยืนยันจากตัวสคริปต์: partition ตั้งต้น
  `compute-devel` (เปลี่ยนได้ด้วยตัวแปร `SLURM_INTERACTIVE_PARTITION`), 30 นาทีคือ DefaultTime ของ `compute-devel`; สคริปต์รัน
  `srun --pty -p <part> -A <acct> <args> bash` [อ่านสดแล้ว / read live] **`sinteract` ที่ไม่ใส่ `-p` จึงเป็น `compute-devel` ซึ่ง
  [เสียเงิน / PAID]**
  verify: `scontrol show partition compute-devel -o | grep -o 'TRESBillingWeights=[^ ]*'`
- `sinteract` / `salloc` ไม่ผ่าน guard `free-sbatch`: ต้องเช็ก weights ของ partition เองทุกครั้ง (ทุกค่าต้องเป็น 0) และเขียน ledger เอง
  [ของเรา / ours]

**option** (`sinteract` จัดการ `-A`, `-p`, `-X`, `-v`, `-h`, `-V` เอง ที่เหลือส่งต่อให้ `srun` ตามเดิม [อ่านสดแล้ว / read live]):

| option | ความหมาย |
|---|---|
| `-p, --partition` | partition [จากคู่มือ ยังไม่ได้ลอง / guide, untried] |
| `-G, --gpus` | จำนวน GPU ต้องใส่ถ้าต้องการ GPU [จากคู่มือ ยังไม่ได้ลอง / guide, untried] |
| `-c, --cpus-per-task` | จำนวน CPU [จากคู่มือ ยังไม่ได้ลอง / guide, untried] |
| `-t` | เวลาสูงสุด `HH:MM:SS` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]; ถ้าไม่ใส่ได้ DefaultTime ของ partition (`gpu`, `gpu-limited`: 6 ชม.) [อ่านสดแล้ว / read live] |
| `-X` | X11 forwarding: ssh ต้องเปิด X11 และเครื่องเราต้องมี X server [จากคู่มือ ยังไม่ได้ลอง / guide, untried] |
| `-A` | account (ไม่มีในหน้าคู่มือ) [อ่านสดแล้ว / read live] |

ตัวอย่างในหน้า **ทุกตัว [เสียเงิน / PAID]** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- `sinteract -c 4 -X` (ไม่มี `-p` = `compute-devel`) **[เสียเงิน / PAID]**
- `sinteract -p compute -c 32 -t 3:00:00` **[เสียเงิน / PAID]**
- `sinteract -p gpu -c 16 -G 1 -t 01:00:00` **[เสียเงิน / PAID]**
- `sinteract -p gpu -c 64 -G 4 -t 04:00:00` **[เสียเงิน / PAID]**

แบบฟรี (หลังเช็ก weights ด้วยมือ) [ของเรา / ours]:

```
scontrol show partition gpu-limited -o | grep -o 'TRESBillingWeights=[^ ]*'   # ต้องเป็น 0 ทุกค่า
sinteract -A <project> -p gpu-limited -c 16 -G 1 -t 00:30:00
sinteract -A <project> -p compute-limited -c 4 -t 00:30:00
```

ใส่ `-t` สั้นเสมอ และ `exit` ทันทีที่เสร็จ [ของเรา / ours]

**กฎเดียว: agent ไม่ใช้ `sinteract` หรือ `salloc` เลย ใช้ `sbatch` ผ่าน `free-sbatch` เท่านั้น** [ของเรา / ours]
เหตุผล: คำขอแบบ interactive ที่ยังรอคิวอยู่จะค้าง shell เดียวของตัวช่วย (`lanta.sh`) ไว้จนกว่าจะได้เครื่อง (คิว `gpu-limited` อาจรอเป็นชั่วโมง)
และ guard `free-sbatch` ไม่ได้ครอบ `sinteract` / `salloc` จึงไม่มีอะไรเช็กค่าคิดเงินให้ `sinteract` มีไว้ให้นักวิจัยพิมพ์เองในเทอร์มินัล
ของตัวเองเท่านั้น หลังเช็ก weights ด้วยมือตามบล็อกข้างบน (SKILL.md "Before every sbatch")

**ออกจาก session:** `exit` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] แล้วเช็กว่าไม่มีงานค้างด้วย `squeue -u $USER` [ของเรา / ours]

**เช็กว่าอยู่เครื่องไหน:** `hostname -A` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

| ชื่อ | เครื่อง |
|---|---|
| `login[xx]` | frontend / login node |
| `lanta-c-[xxx]` | compute node |
| `lanta-m-[xxx]` | memory node |
| `lanta-g-[xxx]` | GPU node |

บน frontend ได้เช่น `login02 login02 x3002c0s9b0n0.loginNET.lanta.nstda.or.th` [อ่านสดแล้ว / read live] หน้าคู่มือบอกว่ารหัสเครื่องขึ้นต้น `x300` =
frontend และ `x100` = compute node **[หน้าเก่า / OUTDATED]**: GPU node ก็ขึ้นต้น `x100` และ memory node ขึ้นต้น `x3003` จึงดูจากชื่อ
`login` / `lanta-c-` / `lanta-m-` / `lanta-g-` แทน [อ่านสดแล้ว / read live]
verify: `scontrol show node lanta-m-001 | grep NodeHostName`

## งานยาวกว่า 1 วัน: checkpoint แล้วส่งเป็นสายงาน (chain)

หัวข้อนี้เป็นสูตรของเราเอง ไม่ได้มาจากหน้าคู่มือ SKILL.md §6e ชี้มาที่นี่ [ของเรา / ours]

partition ฟรี (`gpu-limited`, `compute-limited`) ให้งานละไม่เกิน 1 วัน และงานถูกหยุดตรงเวลา `-t` พอดี (`OverTimeLimit` 0,
SIGTERM แล้วอีก 30 วินาที SIGKILL) [อ่านสดแล้ว / read live] งานที่ยาวกว่านั้นจึงต้อง (1) เซฟ checkpoint เป็นระยะ (2) เริ่มต่อจาก checkpoint
ล่าสุดเอง (3) ส่งเป็นหลายงานต่อกัน แต่ละงานมีบรรทัด ledger ของตัวเอง

**1. โค้ดเทรนแบบ Hugging Face Trainer** (Python ทั่วไปของ Hugging Face ยังไม่ได้ลองบน LANTA) [ของเรา / ours]
```python
import os, signal
from transformers import Trainer, TrainingArguments, TrainerCallback
from transformers.trainer_utils import get_last_checkpoint

STOP = {"now": False}
signal.signal(signal.SIGUSR1, lambda s, f: STOP.update(now=True))   # Slurm เตือนก่อนหมดเวลา (ข้อ 2)

class SaveAndStop(TrainerCallback):
    def on_step_end(self, args, state, control, **kw):
        if STOP["now"]:                      # ใช้การเซฟของ Trainer เอง แล้วหยุดอย่างเรียบร้อย
            control.should_save = True
            control.should_training_stop = True
        return control

out = "/project/<project-dir>/<F>/ckpt"      # ใต้ project ไม่ใช่ /scratch (ถูกล้าง) และไม่ใช่ home
args = TrainingArguments(output_dir=out, save_strategy="steps", save_steps=500, save_total_limit=2)  # + ค่าอื่นของงาน
trainer = Trainer(model=model, args=args, train_dataset=train_ds, callbacks=[SaveAndStop()])
last = get_last_checkpoint(out) if os.path.isdir(out) else None
trainer.train(resume_from_checkpoint=last)   # งานแรก last = None; งานถัดไปเริ่มต่อจาก checkpoint ล่าสุด
if not STOP["now"]:
    open(os.path.join(out, "DONE"), "w").close()   # เทรนครบแล้ว: งานถัดไปในสายจะเห็นไฟล์นี้แล้วจบทันที
```
- `save_steps`: เลือกให้ช่วงระหว่าง checkpoint สั้นกว่าเวลาที่ยอมเสียได้ถ้างานล้ม (เช่น 30-60 นาที) `save_total_limit=2` กันดิสก์เต็ม
- งานที่หยุดเพราะ SIGUSR1 จบด้วย exit 0 (สถานะ `COMPLETED`) ซึ่งสำคัญกับข้อ 3

**2. job script ของแต่ละงานในสาย** (`part.sbatch`; option ของ Slurm ยังไม่ได้ลองบน LANTA) [ของเรา / ours]
```bash
#!/bin/bash
#SBATCH -A <project>
#SBATCH -p gpu-limited
#SBATCH -N 1
#SBATCH --gpus=1
#SBATCH -c 16
#SBATCH -t 23:30:00
#SBATCH -J train
#SBATCH -o /project/<project-dir>/<F>/runs/%x-%j.out
#SBATCH --signal=B:USR1@600          # (Slurm) ส่ง USR1 ให้สคริปต์นี้ 10 นาทีก่อนหมดเวลา เผื่อเวลาเซฟโมเดลใหญ่
#SBATCH --kill-on-invalid-dep=yes    # (Slurm) ถ้างานก่อนหน้าล้ม งานนี้ถูกยกเลิกทันที ไม่ค้าง DependencyNeverSatisfied
CKPT=/project/<project-dir>/<F>/ckpt
[ -e "$CKPT/DONE" ] && { echo "เทรนครบแล้ว ไม่ต้องทำต่อ (already finished)"; exit 0; }
module purge
module load Miniforge3/25.3.0-3
conda activate /project/<project-dir>/<F>/envs/<name>
export HF_HUB_OFFLINE=1 HF_DATASETS_OFFLINE=1 TRANSFORMERS_OFFLINE=1 WANDB_MODE=offline
python train.py &                    # รันเบื้องหลัง เพื่อให้ trap ทำงานได้
PID=$!
trap 'echo "เหลือ 10 นาที: ให้โปรแกรมเซฟ"; kill -USR1 "$PID"' USR1
wait "$PID"; rc=$?
if [ "$rc" -gt 128 ]; then wait "$PID"; rc=$?; fi   # trap ตัด wait รอบแรก: รอให้เซฟเสร็จ
exit "$rc"
```
หลาย GPU ที่เปิดด้วย `srun` ทุก process ต้องได้สัญญาณ: ใช้ `--signal=USR1@600` (ไม่มี `B:`) ซึ่ง Slurm ส่งให้ทุก process ของ step และไม่ต้องใช้ trap
[ของเรา / ours]

**3. `afterok` หรือ `afterany`** (ความหมายของ Slurm) [ของเรา / ours]
- `afterok:<id>` งานนี้เริ่มเมื่องานก่อนหน้าจบแบบ `COMPLETED` (exit 0) เท่านั้น ใช้ตัวนี้เป็นค่าตั้งต้น: งานที่หยุดเพราะ USR1 แล้วเซฟเรียบร้อย
  จบด้วย 0 สายจึงเดินต่อ ส่วนงานที่ crash (`FAILED`, `OUT_OF_MEMORY`) สายหยุดเอง ไม่เผาเวลาคิวด้วยการล้มซ้ำ ๆ
- `afterany:<id>` เริ่มไม่ว่างานก่อนหน้าจบแบบไหน ใช้เฉพาะเมื่อโปรแกรมหยุดอย่างเรียบร้อยไม่ได้ (โดนตัดที่ `TIMEOUT`) และต้องมีเงื่อนไขหยุด:
  ไฟล์ `DONE` (ข้อ 1), จำนวนงานในสายจำกัด (ส่งไว้ล่วงหน้าแค่ N งาน) และเช็กว่า checkpoint เดินหน้าจริง เช่น เก็บเลข step ล่าสุดไว้ในไฟล์
  ถ้างานใหม่เริ่มแล้วเลข step ไม่เพิ่มจากรอบก่อน ให้ `exit 1` ไม่ใช่เทรนซ้ำจากจุดเดิม
- ทั้งสองแบบ: ถ้าเห็นงานในสายล้มสองครั้งติด ให้ `scancel` งานที่เหลือในสาย (ถามนักวิจัยก่อน) แล้วอ่าน log

**4. ส่งทั้งสายในครั้งเดียว ระหว่างที่ session ยังเปิดอยู่** [ของเรา / ours]
`free-sbatch` ไม่ส่ง option ใด ๆ ต่อให้ `sbatch` บรรทัด `--dependency` จึงต้องอยู่ในไฟล์ script ของแต่ละงาน และ `free-sbatch` พิมพ์เลข job
ออก stdout บรรทัดเดียว (ข้อความอื่นไปที่ stderr) สร้างไฟล์ของงานที่ 2, 3, ... แล้วส่งต่อกันในคำสั่งเดียว (ตัวอย่าง 4 งาน ราว 4 วัน):
```bash
R 'cd <F>/train && export LANTA_LEDGER=<P>/ledger.tsv && prev=$(<P>/bin/free-sbatch <who> "train 1/4" part.sbatch) && echo "1: $prev" && for i in 2 3 4; do sed "/^#SBATCH -A/a #SBATCH --dependency=afterok:$prev" part.sbatch > part-$i.sbatch && prev=$(<P>/bin/free-sbatch <who> "train $i/4" part-$i.sbatch) && echo "$i: $prev" || break; done' 120
```
- ส่งครบทั้งสายตอนที่ login อยู่แล้ว ไม่ต้องกลับมา login ใหม่ (และใช้รหัสจาก Authenticator ใหม่) ทุกวันเพื่อส่งงานถัดไป
- ห้ามใส่ `exit` ในคำสั่งที่ส่งผ่าน `run` ของตัวช่วย มันจะปิด shell เดียวที่ใช้อยู่ (จึงใช้ `|| break`)
- ถ้า `free-sbatch` ปฏิเสธงานไหน (exit 4: partition ไม่ฟรีแล้ว) สายจะหยุดตรงนั้น บอกนักวิจัย อย่าหาทางอ้อม
- ดูทั้งสาย: `R 'squeue -u $USER -o "%.10i %.10j %.2t %.20E %R"'` (`%E` = dependency) งานที่รออยู่จะขึ้นเหตุผล `Dependency`
- ทุกงานในสายมีบรรทัด ledger ของตัวเอง (guard เขียนให้) เมื่อแต่ละงานจบให้กรอก `actual_SHr` และ `state`
- งานในสายแต่ละงานเริ่มแล้ว ต้องเช็ก `billing=0` เหมือนงานฟรีทุกงาน (SKILL.md กฎข้อ 3)
