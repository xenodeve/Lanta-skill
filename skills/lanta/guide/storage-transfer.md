# พื้นที่เก็บข้อมูลและการย้ายไฟล์ (Storage and file transfer)

ไฟล์นี้ย่อเนื้อหาจากหน้าคู่มือทางการของ ThaiSC (ไม่ใช่เอกสารทางการ) อ่านเมื่อ 2026-12-15 ความหมายของป้ายกำกับ
(`[อ่านสดแล้ว / read live]`, `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]`, `[ของเรา / ours]`, `**[เสียเงิน / PAID]**`,
`**[หน้าเก่า / OUTDATED]**`) ดูที่ [`README.md`](README.md) ในโฟลเดอร์เดียวกัน

บรรทัด `verify:` คือคำสั่งอ่านอย่างเดียวที่รันบน frontend (`lanta.nstda.or.th`) เพื่อเช็กค่าปัจจุบัน ก่อนพึ่งตัวเลขในไฟล์นี้ให้รันก่อนเสมอ
ค่าบนเครื่องจริงชนะไฟล์นี้ทุกครั้ง [ของเรา / ours]

## Storage quota (p.259948627)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259948627 · แก้ล่าสุด / modified 2024-05-13 · อ่าน / read 2026-12-15

**ใช้ทำอะไร:** ดูว่าใช้พื้นที่ไปเท่าไร และรู้ว่า LANTA มีพื้นที่เก็บข้อมูล 3 ที่ แต่ละที่ใช้ทำอะไร

**ดูโควตา:** คำสั่ง `myquota` (รันบน frontend ได้ อ่านอย่างเดียว) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] หน้าตาผลลัพธ์ที่อ่านสด
(แทนชื่อจริงด้วย placeholder) [อ่านสดแล้ว / read live]:

```
                             Block Quota Limits          Inode Quota Limits
                                Used       Size         IUsed        Inodes
                          ---------------------  --------------------------
/home/<user>                  2.809M       100G            28        600000
/project/<project-dir>        4.162G         5T          8359      50000000
```

- `Block` = ขนาดพื้นที่ (bytes), `Inode` = จำนวนไฟล์และโฟลเดอร์; `Used` = ที่ใช้อยู่, `Size` / `Inodes` = เพดาน
  ถ้าแตะเพดานจะสร้างหรือเพิ่มไฟล์ไม่ได้อีก (`Disk quota exceeded`) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- บรรทัดที่สองคือโฟลเดอร์โปรเจกต์ของเรา ชื่อเต็มแบบ `<project>-<shortname>` (ในไฟล์นี้เรียก `<project-dir>`) ถ้าเป็นสมาชิกหลายโปรเจกต์
  จะเห็นทุกบรรทัด [ของเรา / ours]
- `lfs quota -u $USER /lustrefs/disk` บอกการใช้ของตัวเองบน Lustre โดยไม่มีเพดานรายคน [อ่านสดแล้ว / read live]
  verify: `lfs quota -u $USER /lustrefs/disk`
- `/scratch` ไม่แสดงใน `myquota` [อ่านสดแล้ว / read live]

**พื้นที่ 3 แบบ** (ตามหน้าคู่มือ ปรับด้วยค่าที่อ่านสด):

| ระบบ | ขนาด / โควตา | path | ใช้ทำอะไร | verify |
|---|---|---|---|---|
| user home | 100 GB, 600,000 inodes [อ่านสดแล้ว / read live] | `$HOME` = `/home/<user>` (ชี้ไป `/lustrefs/disk/home/<user>`) [อ่านสดแล้ว / read live] | พื้นที่ส่วนตัว: dotfiles, สคริปต์เล็ก ๆ [จากคู่มือ ยังไม่ได้ลอง / guide, untried] | `myquota` |
| project home | 5 TB, 50,000,000 inodes (ค่าตั้งต้น; บางโปรเจกต์ไม่เท่ากัน) [อ่านสดแล้ว / read live] | `/project/<project-dir>` [อ่านสดแล้ว / read live] | ที่ทำงานหลัก: โปรแกรม ข้อมูล ผลลัพธ์ แชร์กับสมาชิกโปรเจกต์เดียวกัน [จากคู่มือ ยังไม่ได้ลอง / guide, untried] | `myquota` |
| scratch | หน้าคู่มือเขียน 900 TB (แชร์ทุกคน); สดคือ pool `flash` 963 TB [อ่านสดแล้ว / read live]; โควตาต่อโปรเจกต์ยังไม่รู้ [ของเรา / ours] | `/scratch/<project-dir>` (ชี้ไป `/lustrefs/flash/scratch`) [อ่านสดแล้ว / read live] | SSD อ่านเขียนเร็ว สำหรับไฟล์ชั่วคราวระหว่างคำนวณเท่านั้น [จากคู่มือ ยังไม่ได้ลอง / guide, untried] | `lfs df -h /scratch` |

**กฎลบไฟล์ (purge):** ไฟล์ใน scratch ที่ไม่ได้เข้าถึง 30 วันจะถูกลบ [จากคู่มือ ยังไม่ได้ลอง / guide, untried] เช็กจาก frontend ไม่ได้ว่าบังคับจริงแค่ไหน
[ของเรา / ours] ดังนั้นผลลัพธ์ที่ต้องเก็บไว้ ให้ย้ายไป `/project/<project-dir>/` เสมอ และใน scratch เก็บเฉพาะของที่สร้างใหม่ได้ [ของเรา / ours]
หน้าคู่มือไม่พูดถึงการสำรองข้อมูล (backup) ของ home หรือ project: ถือว่าไม่มี backup [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259948627

**กลุ่มเจ้าของไฟล์ (group) และ setgid:** โฟลเดอร์ `/project/<project-dir>` และ `/scratch/<project-dir>` เป็น `drwxrws---` เจ้าของกลุ่ม
`<project>` และตั้ง SetGID ไว้ [อ่านสดแล้ว / read live] ไฟล์ในโปรเจกต์ต้องมี group เป็น `<project>`; ถ้า group เป็นชื่อผู้ใช้ ไฟล์นั้นจะถูกนับเข้าโควตา
home 100 GB แล้วเต็มเร็ว (หน้า "Incorrect storage quota" p.394166275, ดู [`../reference-official-guide.md`](../reference-official-guide.md) §6.1)
[จากคู่มือ ยังไม่ได้ลอง / guide, untried] แก้ด้วย (เฉพาะไฟล์ของตัวเอง):

```
ls -la /project/<project-dir>/<F>          # คอลัมน์ที่ 4 คือ group
chgrp -R <project> /project/<project-dir>/<F>
chmod g+s /project/<project-dir>/<F>       # โฟลเดอร์ใหม่ข้างในจะได้ group นี้ต่อ
```

`chgrp` ยังจำเป็นสำหรับไฟล์ที่สร้างก่อนตั้ง `g+s` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ทั้งสองคำสั่งเปลี่ยนสถานะไฟล์ จึงบอกผู้ใช้ก่อนทุกครั้ง
และไม่แตะไฟล์ของสมาชิกคนอื่น [ของเรา / ours] ขั้นตอนเมื่อโควตาเต็ม: SKILL.md §4 "When a quota is full" [ของเรา / ours]
verify: `ls -ld /project/<project-dir> /scratch/<project-dir>`

**ขอพื้นที่เพิ่ม:** PI ยื่นผ่าน e-service บน thaisc.io (User Dashboard > Additional Services) ใช้เวลาถึง 5 วันทำการ
(ดู `../reference-official-guide.md` §9.4-9.5) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: https://thaisc.io

## File transfers (p.259883051)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259883051 · แก้ล่าสุด / modified 2024-05-13 · อ่าน / read 2026-12-15

**ใช้ทำอะไร:** ย้ายไฟล์ระหว่างเครื่องเรากับ LANTA และดาวน์โหลดข้อมูลจากอินเทอร์เน็ตเข้า LANTA

**กฎหลัก:** การย้ายไฟล์ที่ใช้เวลาเกิน 5 นาที ต้องทำผ่าน data transfer node `transfer.lanta.nstda.or.th` เท่านั้น ห้ามทำบน frontend; ThaiSC
"reserves the right to terminate" การย้ายไฟล์ใหญ่บน frontend ที่กระทบผู้ใช้อื่น [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
ประมาณเวลาก่อนเสมอ: ขนาด / ความเร็ว; scp ไป transfer node วัดได้ราว 13 MB/s จากเน็ตบ้านหนึ่งครั้ง [อ่านสดแล้ว / read live] ดังนั้นไฟล์ราว 4 GB
ก็เกิน 5 นาทีแล้ว ถ้าไม่แน่ใจให้ใช้ transfer node [ของเรา / ours]

- transfer node มีการล็อกอินของตัวเอง: รหัสผ่าน แล้วตามด้วยรหัสจาก Authenticator 6 หลักใหม่ทุกครั้ง [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  ทุก `scp` / `sftp` / `rsync` ผ่าน ssh คือการล็อกอินใหม่หนึ่งครั้ง ต้องใช้รหัสจาก Authenticator ใหม่ [ของเรา / ours]
- ชื่อ `transfer.lanta.nstda.or.th` resolve ไม่ได้จากในคลัสเตอร์ (NXDOMAIN บน frontend) resolve ได้จากอินเทอร์เน็ตภายนอกเท่านั้น
  host key เหมือนของ `lanta.nstda.or.th` [อ่านสดแล้ว / read live] จึงต้องสั่งจากเครื่องของนักวิจัยเสมอ ไม่ใช่จาก shell บน LANTA [ของเรา / ours]
  verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259883051
- `sbill` และ `sinteract` ไม่มีบน transfer node [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- สิ่งที่สกิลนี้ลองจริงแล้ว: อัปโหลดด้วย `scp` จากเครื่องนักวิจัยไป transfer node เท่านั้น (ไฟล์ 3.5 GB) [อ่านสดแล้ว / read live]
  การล็อกอินแบบ interactive บน transfer node, `wget` บนนั้น, `rsync` และดึงไฟล์กลับ ยังไม่ได้ลอง (ดู SKILL.md §1 "The transfer node" ว่าลองครั้งแรกอย่างปลอดภัยอย่างไร) [ของเรา / ours]

**Windows: MobaXterm SFTP** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
1. เปิด session แบบ SFTP ใน MobaXterm: Remote host `transfer.lanta.nstda.or.th`, Username = ชื่อผู้ใช้ LANTA (`<user>`)
2. ใส่รหัสผ่าน LANTA
3. ใส่รหัสจาก Authenticator (two-factor)
4. ลากวางไฟล์/โฟลเดอร์ระหว่างเครื่องเรากับ LANTA ได้เลย เปลี่ยนโฟลเดอร์ปลายทางได้จากช่อง path ด้านบนของหน้าต่างฝั่ง LANTA

นักวิจัยพิมพ์รหัสผ่านและรหัสจาก Authenticator เอง ไม่ให้ MobaXterm จำรหัสผ่าน (หน้า PREP p.313786402 แนะนำ "Never") [ของเรา / ours]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259883051

**macOS / Linux: scp** (เพิ่ม `-r` เมื่อย้ายโฟลเดอร์; ถามรหัสผ่าน แล้วถาม "Verification code") [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

```
scp localfile.dat <user>@transfer.lanta.nstda.or.th:/home/<user>
scp -r local-directory <user>@transfer.lanta.nstda.or.th:/project/<project-dir>/<F>/
scp [source] <user>@transfer.lanta.nstda.or.th:[PATH]
```

ไฟล์ใหญ่ควรวางใน `/project/<project-dir>/...` ไม่ใช่ home (100 GB) [ของเรา / ours] Windows ที่มี Git Bash / OpenSSH ก็ใช้ `scp` แบบเดียวกันได้
(เส้นทางที่ลองแล้วคือแบบนี้) [อ่านสดแล้ว / read live]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259883051

**จาก TARA มา LANTA** (TARA คือเครื่องเก่าของ ThaiSC ไม่ใช่ LANTA): บน TARA ใช้ `scp [source] <user>@transfer.lanta.nstda.or.th:[PATH]`
แล้วใส่รหัสผ่าน LANTA และรหัสจาก Authenticator [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

**ดาวน์โหลดจากอินเทอร์เน็ตไฟล์ใหญ่** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- กรณี a) ไฟล์อยู่บนเครื่องเรา: `scp` ไป transfer node (ข้างบน)
- กรณี b) ไฟล์อยู่บนอินเทอร์เน็ต: ล็อกอิน transfer node (`ssh <user>@transfer.lanta.nstda.or.th`, MobaXterm หรือ PuTTY) แล้ว `wget [url]`

เส้นทาง b ยังไม่ได้ลอง; เส้นทางที่ลองแล้วคือดาวน์โหลดลงเครื่องนักวิจัยก่อน แล้ว `scp` ขึ้น transfer node [อ่านสดแล้ว / read live] ถ้าจะใช้ b
ให้นักวิจัยพิมพ์เองในเทอร์มินัลของตัวเอง ใช้ `wget -c` (ต่อไฟล์ที่ค้างได้) และเช็กขนาดหรือ `sha256sum` หลังโหลดเสร็จ; บน transfer node
ห้ามคำนวณใด ๆ เช่นเดียวกับ frontend (SKILL.md "LANTA's usage rules" ข้อ 1, 9) [ของเรา / ours]
ก่อนโหลดโมเดล ดูก่อนว่ามีสำเนาแชร์ใน `/project/common/LLM` หรือยัง (SKILL.md §6d) [ของเรา / ours]
verify: `ls /project/common/LLM/HF/model`

**rsync: ใช้ `-rvz` ห้ามใช้ `-a`** [จากคู่มือ ยังไม่ได้ลอง / guide, untried]

```
rsync -rvz [source] <user>@transfer.lanta.nstda.or.th:[PATH]
```

เหตุผลจากหน้าคู่มือ: โฟลเดอร์โปรเจกต์ตั้งให้ไฟล์ใหม่รับ group ของโปรเจกต์ไว้; `rsync -a` เก็บ permission และ group เดิมจากเครื่องต้นทาง
ทำให้ได้ `Permission denied` หรือ `Disk quota exceeded` [จากคู่มือ ยังไม่ได้ลอง / guide, untried] หน้าคู่มือเรียกกลไกนี้ว่า "sticky bit"
แต่ที่เห็นบนเครื่องจริงคือ SetGID (`drwxrws---`) ไม่ใช่ sticky bit [ของเรา / ours] ถ้าเผลอใช้ `-a` ไปแล้ว แก้ด้วย `chgrp -R` / `chmod g+s`
ตามหัวข้อ Storage quota ข้างบน [ของเรา / ours] Git Bash บน Windows ไม่มี `rsync` มาให้ จึงใช้ `scp` แทน [ของเรา / ours]
verify: `ls -ld /project/<project-dir>`

**ไฟล์เล็ก (ไม่เกิน 5 นาที):** ย้ายผ่าน frontend ได้ (`scp`, `rsync`, `sftp` อยู่ในรายการที่นโยบาย frontend อนุญาต; ดู
`../reference-official-guide.md` §1.5, §7) [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ห้ามใช้ Git LFS ดึงไฟล์ใหญ่บน frontend
[จากคู่มือ ยังไม่ได้ลอง / guide, untried]

## ส่งไฟล์ใหญ่ (หลายสิบถึงหลายร้อย GB): tar, split, sha256, ส่งต่อเมื่อหลุด

หัวข้อนี้เป็นสูตรของเราเอง ไม่ได้มาจากหน้าคู่มือ คำสั่งเป็นของมาตรฐานที่มีใน Git Bash, macOS และ Linux [ของเรา / ours]
SKILL.md §6c "Upload data or a model" ชี้มาที่นี่

**ข้อจำกัดที่ทำให้ต้องมีสูตรนี้**
- `scp` ทุกครั้งคือการ login ใหม่หนึ่งครั้ง ต้องใช้รหัสจาก Authenticator ใหม่หนึ่งรหัส และนับเป็นการ login ถ้าพลาด
  ส่วนพลาดกี่ครั้งถึงโดนล็อกยังไม่รู้ (SKILL.md §9) [ของเรา / ours]
- `scp` ส่งต่อจากจุดที่หลุดไม่ได้ ไฟล์เดียว 300 GB หลุดตอนชั่วโมงที่ 5 ก็ต้องส่งใหม่ทั้งไฟล์ [ของเรา / ours]
- ความเร็วที่วัดได้ครั้งเดียวคือราว 13 MB/s จากเน็ตบ้าน [อ่านสดแล้ว / read live] ที่ความเร็วนี้ 300 GB ใช้ราว 6-7 ชั่วโมง
  เครื่องของนักวิจัยต้องเปิดค้างและไม่หลับตลอดเวลานั้น [ของเรา / ours]

**0. ก่อนเริ่ม เช็กพื้นที่สองฝั่ง** [ของเรา / ours]
- เครื่องนักวิจัยต้องมีที่ว่างเท่ากับขนาด archive (ข้อมูลที่บีบแล้ว) เพราะชิ้นที่ `split` ออกมาวางอยู่บนดิสก์จนกว่าจะส่งเสร็จ
  ถ้าทำ `tar` เป็นไฟล์ก่อนแล้วค่อย `split` จะต้องใช้ที่สองเท่า จึงให้ต่อ `tar` เข้า `split` ตรง ๆ (ข้อ 1) ไม่ต้องมีไฟล์ archive ก้อนเต็ม
  เช็ก: Git Bash / Linux `df -h .` · macOS `df -h .` · PowerShell `Get-PSDrive C`
- บน LANTA: `myquota` ต้องเหลือที่อย่างน้อยสองเท่าของ archive ถ้าจะต่อชิ้นเป็นไฟล์เดียวก่อนแตก หรือหนึ่งเท่าบวกขนาดข้อมูลที่แตกแล้ว
  ถ้าแตกตรงจากชิ้น (ข้อ 5) ปลายทางอยู่ใต้ `/project/<project-dir>/` ไม่ใช่ home (100 GB)

**1. รวมและหั่นในขั้นเดียว** (บนเครื่องนักวิจัย, ในโฟลเดอร์ที่มีที่ว่างพอ) [ของเรา / ours]
```bash
tar czf - <folder> | split -b 2G -d -a 3 - data.tar.gz.part-     # ได้ data.tar.gz.part-000, -001, ...
ls -l data.tar.gz.part-* > parts.list                              # ขนาดของทุกชิ้น ไว้เทียบทีหลัง
sha256sum data.tar.gz.part-* > parts.sha256                        # ลายนิ้วมือของทุกชิ้น
```
- ข้อมูลที่บีบมาแล้ว (ภาพ jpg, วิดีโอ, `.zip`, `.safetensors`) ใช้ `tar cf -` แทน `tar czf -` จะเร็วกว่ามากและขนาดแทบไม่ต่าง
- `-a 3` ให้เลขชิ้นสามหลัก (ได้ถึง 1000 ชิ้น) 2G ต่อชิ้นหมายความว่าหลุดหนึ่งครั้งเสียไม่เกิน 2 GB
- macOS: ถ้า `split` ไม่รับ `-d` ให้ตัด `-d` ออก (ชื่อชิ้นจะเป็น `part-aaa`, `part-aab`, ... เรียงถูกเหมือนกัน)

**2. ส่งทุกชิ้นใน `scp` ครั้งเดียว** (หนึ่ง login หนึ่งรหัสจาก Authenticator) [ของเรา / ours]
```bash
scp data.tar.gz.part-* parts.sha256 lanta-transfer:/project/<project-dir>/<F>/incoming/
```
- สร้างโฟลเดอร์ปลายทางก่อนผ่าน session ที่เปิดอยู่: `R 'mkdir -p /project/<project-dir>/<F>/incoming'`
- Windows ใช้ตัวแปร askpass แบบเดียวกับใน SKILL.md §6c แล้วรันเบื้องหลังบนเครื่องนักวิจัย นักวิจัยเขียนรหัสจาก Authenticator
  ลง `~/.lanta/otp` หนึ่งครั้ง
- **ห้ามวน `for f in part-*; do scp "$f" ...; done`** แต่ละรอบคือ login ใหม่ ต้องใช้รหัสใหม่ทุกชิ้น และถ้ารหัสหมดอายุระหว่างทาง
  จะนับเป็น login พลาดต่อกันหลายครั้ง

**3. ถ้าหลุดกลางทาง: ส่งเฉพาะชิ้นที่ขาดหรือไม่ครบ ใน `scp` ครั้งเดียวเช่นกัน** [ของเรา / ours]
- ดูฝั่ง LANTA ผ่าน session ที่เปิดอยู่ (ไม่ใช่ login ใหม่): `R 'ls -l /project/<project-dir>/<F>/incoming/'`
- เทียบกับ `parts.list` บนเครื่องนักวิจัย ทั้ง **ชื่อและขนาด**: ชิ้นที่หลุดกลางทางมีชื่ออยู่แต่ขนาดสั้นกว่า ต้องส่งใหม่ด้วย
- ส่งชิ้นที่ขาดทั้งหมดในคำสั่งเดียว: `scp data.tar.gz.part-017 data.tar.gz.part-018 data.tar.gz.part-042 lanta-transfer:/project/<project-dir>/<F>/incoming/`
  (`scp` เขียนทับชิ้นที่สั้นอยู่แล้วเอง)
- หลุดอีกก็ทำข้อนี้ซ้ำ ถ้าหลุดสองครั้งติดกันแบบเดิม หยุดก่อนแล้วถามนักวิจัย (เน็ต เครื่องหลับ หรือ login ไม่ผ่าน ดู `~/.lanta/prompts.log`)

**4. ตรวจทุกชิ้น** ก่อนต่อหรือแตก [ของเรา / ours]
- ไม่กี่ GB: `R 'cd /project/<project-dir>/<F>/incoming && sha256sum -c parts.sha256'` บน frontend ได้
- หลายสิบ GB ขึ้นไปเป็นงานอ่านดิสก์หนัก: ใส่ `sha256sum -c` ไว้ในงานแตกไฟล์ (ข้อ 5) ซึ่งหยุดเองถ้าชิ้นไหนไม่ตรง
- ชิ้นที่ขึ้น `FAILED` ให้ส่งใหม่ตามข้อ 3

**5. แตกไฟล์เป็น job บน `compute-limited`** (ฟรี; การแตกไฟล์ใหญ่คือ I/O หนัก ไม่ทำบน frontend) [ของเรา / ours]
template: [`../templates/job-unpack.sbatch`](../templates/job-unpack.sbatch) แตกตรงจากชิ้น (`cat part-* | tar xzf -`) ไม่ต้องต่อเป็นไฟล์ก้อนเดียวก่อน
จึงไม่ต้องใช้ที่สองเท่า ส่งผ่าน `free-sbatch` เหมือนงานฟรีทั่วไป หลังงานจบและเช็กแล้วว่าไฟล์ครบ ค่อยถามนักวิจัยว่าลบชิ้นใน `incoming/` ได้ไหม
(การลบต้องได้คำตอบ yes ก่อน: SKILL.md §6g)

**6. ไฟล์เล็กเป็นล้านไฟล์ตอนเทรน: อย่าแตกออกถ้าไม่จำเป็น** [ของเรา / ours]
- Lustre (`/project`, `/scratch`) ช้ากับการเปิดไฟล์เล็กจำนวนมาก และทุกไฟล์กิน inode (project 50 ล้าน, home 600,000 [อ่านสดแล้ว / read live])
- เก็บข้อมูลเป็นก้อนใหญ่ไม่กี่ก้อน แล้วให้โค้ดเทรนอ่านจากก้อนนั้นตรง ๆ: shard ของ tar แบบ WebDataset (`.tar` ละ 1-10 GB),
  HDF5, Arrow / Parquet (Hugging Face `datasets` อ่านได้), LMDB หรือ numpy memmap
- ถ้าโค้ดต้องการไฟล์แยกจริง ๆ ให้แตกในงานเองลงที่ชั่วคราวของ node: `module load use-local-tmp/1.0` ในงาน แล้วแตกลง `$TMPDIR`
  (NVMe ราว 787 GB ลบเมื่องานจบ ความเร็วยังไม่ได้วัด, SKILL.md §2) [อ่านสดแล้ว / read live] หรือแตกลง `/scratch/<project-dir>/...`
  ซึ่งถูกล้างเมื่อไม่ได้แตะ 30 วัน [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ทั้งสองแบบเป็นที่ชั่วคราว ของที่ต้องเก็บอยู่ใน `/project`

## home เต็มเพราะ cache: ย้ายอย่างไรให้ได้ที่คืนจริง

`mv` จาก `$HOME` ไป `/project` บน Lustre ก้อนเดียวกันไม่ได้คัดลอกไฟล์ แค่เปลี่ยนชื่อ ไฟล์จึงยังมี group เดิม (ชื่อผู้ใช้) และยังนับเข้า
โควตา home เหมือนเดิม (`faq-troubleshooting.md` หัวข้อ Incorrect storage quota) ดังนั้น `mv` ไม่ช่วยให้ home ว่างขึ้น [ของเรา / ours]

ทำแบบนี้แทน (ทุกการลบต้องได้ yes จากนักวิจัยก่อน และลบเฉพาะไฟล์ของตัวเอง; SKILL.md §6g) [ของเรา / ours]
1. ดูว่าอะไรใหญ่ **รวมไฟล์และโฟลเดอร์ที่ขึ้นต้นด้วยจุด** (cache ส่วนใหญ่ซ่อนอยู่ในนั้น):
   `R 'du -sh ~/.[!.]* ~/* 2>/dev/null | sort -h | tail -n 20'`
2. cache ที่สร้างใหม่ได้ ล้างด้วยเครื่องมือของมันเอง ไม่ต้องย้าย:
   - pip: `pip cache purge` (ดูขนาดก่อนด้วย `pip cache dir` แล้ว `du -sh` path นั้น)
   - conda / mamba: `module load Miniforge3/25.3.0-3` แล้ว `conda clean -a -y`
   - Hugging Face: ลบเฉพาะโมเดลที่ไม่ใช้แล้วใน `~/.cache/huggingface/hub` (ดูรายการด้วย `du -sh ~/.cache/huggingface/hub/*`)
3. ตั้งให้ cache ใหม่ไปลง project ตั้งแต่นี้ (ใส่ในสคริปต์งานหรือพิมพ์ก่อนติดตั้ง ไม่ใส่ใน `~/.bashrc` ตามคำเตือนของคู่มือ §2.1):
   ```bash
   export PIP_CACHE_DIR=/project/<project-dir>/<F>/.cache/pip
   export CONDA_PKGS_DIRS=/project/<project-dir>/<F>/conda-pkgs
   export HF_HOME=/project/<project-dir>/<F>/.cache/huggingface
   export APPTAINER_CACHEDIR=/scratch/<project-dir>/<F>/.apptainer
   ```
4. ของที่ต้องเก็บไว้จริง (env, โมเดลที่ดาวน์โหลดเอง) ให้ **คัดลอกแล้วค่อยลบต้นทาง** ไม่ใช่ `mv`:
   `cp -r ~/<dir> /project/<project-dir>/<F>/` → เช็กว่าครบ (`du -sh` ทั้งสองฝั่ง, `ls -l` ว่า group เป็น `<project>`) → ถามนักวิจัย
   → `rm -r ~/<dir>` (เขียน path เต็ม ไม่ใช้ตัวแปร) env ของ conda ที่ย้ายที่แล้วมักพัง (path ฝังอยู่ในไฟล์) สร้างใหม่ใต้ project ดีกว่า
5. ถ้าเคย `mv` ไปแล้ว: ไฟล์ที่อยู่ใน project แต่ group ผิด แก้ด้วย `chgrp -R <project> <folder>` (หัวข้อ Storage quota ข้างบน)
   แล้วโควตา home จะลดเอง
