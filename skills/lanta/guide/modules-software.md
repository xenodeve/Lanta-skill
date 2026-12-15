# ระบบ module และ software บน LANTA (Modules and software)

ไฟล์นี้ย่อเนื้อหาจากหน้าคู่มือทางการของ ThaiSC (ไม่ใช่เอกสารทางการ) อ่านเมื่อ 2026-12-15 ความหมายของป้าย `[...]` ดูที่ [`README.md`](README.md) ในโฟลเดอร์เดียวกัน

หน้าที่อยู่ในบทนี้: Software management system (Lmod), Application software (สารบัญหมวด software), การขอสิทธิ์การเข้าถึง software (software ที่ต้องมี license) และพื้นฐานการใช้ module พร้อมบรรทัด `verify:` สำหรับเช็คของจริงบนเครื่อง

---

## พื้นฐาน module ที่ agent ต้องรู้ก่อนใช้ software ใด ๆ

สรุปจากหลายหน้า (p.267091990, p.383582209) รวมกับของที่อ่านสดแล้ว

- LANTA ใช้ Lmod จัดการ software, library และ toolchain ทั้งหมด ไม่ต้องติดตั้ง compiler หรือ library พื้นฐานเอง ให้หาใน module ก่อนเสมอ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- module มาจากสองกลุ่ม: (1) ของ HPE Cray (Cray PE: `PrgEnv-*`, `cce`, `cray-mpich`, `cray-libsci`, `cuda`, `craype-*` ...) อยู่ใต้ `/opt/cray/pe/lmod/modulefiles/...` ซึ่งมีลำดับชั้น (hierarchy) ตาม compiler เช่น `cray-mpich` โผล่หลังโหลด compiler แล้ว (2) ของ ThaiSC ที่ติดตั้งด้วย EasyBuild อยู่ที่ `/lustrefs/disk/modules/easybuild/modules/all` ไม่มีลำดับชั้น เห็นได้ด้วย `module avail` ทันที [อ่านสดแล้ว / read live]
- ชื่อ module ของ ThaiSC มักมีรูป `<ชื่อ>/<version>-<toolchain>-<version ของ toolchain>` เช่น `Boost/1.81.0-cpeGNU-23.03`, `GDAL/3.6.4-cpeIntel-23.09` [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- **ระบุ version ทุกครั้งที่ `module load`** เพราะค่า default เลื่อนได้หลัง maintenance: ตอนนี้ `cuda` default = 13.0, `cray-python` default = 3.12.12, `EasyBuild` default = 5.2.0, ชุด login default = CPE 26.03 (`cce/21.0.0`, `cray-mpich/9.1.0`, `PrgEnv-cray/8.7.0`) [อ่านสดแล้ว / read live]
  verify: `module -t avail cuda` · `module -t avail cray-python` · `module -t avail EasyBuild` · `module -t avail cpe`
- ชุด module ที่โหลดให้ตอน login (9 ตัว): `craype-x86-milan`, `libfabric/2.3.1`, `craype-network-ofi`, `perftools-base/26.03.0`, `cce/21.0.0`, `craype/2.7.36`, `cray-mpich/9.1.0`, `cray-libsci/26.03.0`, `PrgEnv-cray/8.7.0` ไม่มี `xpmem` แล้ว; `module purge` แล้ว `module reset` จะได้ 9 ตัวนี้คืน [อ่านสดแล้ว / read live]
  verify: `module -t list` (ใน shell ที่เพิ่ง login)
- คำสั่งหาของ (อ่านอย่างเดียว ใช้บน frontend ได้):
  - `module -t avail <name>` รายชื่อแบบบรรทัดละตัว เหมาะให้ agent อ่าน (`(D)` = default)
  - `module spider <name>` หาทุก version รวมที่ซ่อนอยู่หลัง hierarchy; `module spider <name>/<ver>` บอกว่าต้องโหลดอะไรก่อน
  - `module overview` (หรือ `ml ov`) สรุปชื่อพร้อมจำนวน version; `module help <name>`, `module show <name>/<ver>` ดูว่า module ตั้งค่าอะไร
  - `module keyword <คำ>` ค้นจากคำอธิบาย
  [จากคู่มือ ยังไม่ได้ลอง / guide, untried] (`module -t` และ `module show` เป็นของ Lmod ทั่วไป [ของเรา / ours])
- ใน job script: ขึ้นต้นด้วย `module purge` หรือ `module reset` (เลือกตามกฎข้างล่าง) แล้วโหลด module **ชุดเดียวกัน version เดียวกันกับตอน build** ทีละบรรทัด ห้ามใส่ `module load` หรือ path ไว้ใน `~/.bashrc` เพราะจะชนกันเมื่อมีหลาย software chain [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- **กฎเดียวของ skill นี้ เรื่อง `module reset` กับ `module purge` ในบรรทัดแรกของ job** [ของเรา / ours] (คู่มือใช้ทั้งสองแบบ: ตัวอย่าง HelloWorld MPI ใช้ `module reset`; template ห้าส่วน, WRF, ParaView, FDS ใช้ `module purge` แล้วโหลด toolchain): **ขึ้นต้นด้วย `module purge` แล้ว `module load` ทุกอย่างที่งานต้องใช้ ชุดเดียวกับตอน build** ซึ่งรวมถึง toolchain ที่พา MPI มาด้วย (`cpeGNU` / `cpeCray` / `cpeIntel/<ver>`, `PrgEnv-<x>/<ver>` หรือ module ของ EasyBuild ที่ชื่อมี toolchain เช่น `ParaView/5.12.1-cpeCray-23.03-NoGUI`) และชุดที่ไม่ใช่ Cray (`gcc-native` + `cuda`, `Miniforge3`, `Apptainer`; แบบนี้ใช้ใน job จริงแล้ว เช่น build และ smoke job ใน SKILL.md §6, §6d [อ่านสดแล้ว / read live]); **ยกเว้นเมื่อโปรแกรม build ด้วยชุดที่โหลดให้ตอน login เอง** (wrapper `cc` / `CC` / `ftn` โดยไม่ได้โหลด toolchain module ใด เช่น HelloWorld) ให้ขึ้นต้นด้วย `module reset` แทน เพราะ `module purge` ถอด `craype-network-ofi`, `libfabric`, `cray-mpich`, `craype-x86-milan` ที่ MPI ต้องใช้ออกไปด้วย และไม่มีอะไรโหลดกลับ (เหตุผลนี้เป็นข้อสรุปของเรา ยังไม่ได้ลองบน LANTA) [ของเรา / ours]
- `module load` ที่อยู่ใน pipe (`... | module load x`) ไม่มีผลกับ shell หลัก ให้เขียนแยกบรรทัด [อ่านสดแล้ว / read live]
- เลือกทางเดียวต่อ software หนึ่งตัว: ติดตั้งเอง (manual / EasyBuild) หรือ conda env หรือ container อย่าผสมกัน (library ชนกัน) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
- หลัง maintenance ทุกครั้ง อ่าน Update Notice ของ ThaiSC (p.814153735) แล้วเช็ค module ที่ job ของเราโหลดใหม่ เพราะมีการลบ/เปลี่ยนชื่อ module (เช่น `cudatoolkit` → `cuda`, `libfabric/1.22.0` ถูกลบ) [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
  verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/814153735

ตัวอย่างลำดับที่ agent ควรทำก่อนเขียน job script ที่ใช้ software ตัวใหม่ [ของเรา / ours]:

```bash
module -t avail GROMACS          # มีไหม มี version อะไร ตัวไหน (D)
module spider GROMACS/<ver>      # ต้องโหลดอะไรก่อน
module show GROMACS/<ver>        # ตั้ง PATH / ตัวแปรอะไรบ้าง
module help GROMACS/<ver>        # วิธีใช้ที่ ThaiSC เขียนไว้ (ถ้ามี)
```

---

## Software management system (p.267091990)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/267091990 · แก้ล่าสุด / modified 2024-03-01 · อ่าน / read 2026-12-15

หน้าสั้น ๆ บอกว่ามี library และ software พื้นฐานติดตั้งไว้ใน module system ให้ใช้หรือใช้เป็นฐาน build งานของตัวเอง และใช้ Lmod จัดการ [จากคู่มือ ยังไม่ได้ลอง / guide, untried] ตารางคำสั่งในหน้า:

| ทำอะไร | คำสั่ง |
|---|---|
| ดู module ทั้งหมด | `module avail` หรือ `ml av` |
| โหลด | `module load <name>/<ver>` หรือ `ml load ...` |
| ดูที่โหลดอยู่ | `module list` หรือ `ml` |
| สลับ | `module swap <old> <new>` |
| เอาออก | `module unload <name>` |
| กลับชุด default | `module restore` (หน้าอื่นใช้ `module reset` ด้วย) |
| เอาออกทั้งหมด | `module purge` |

[จากคู่มือ ยังไม่ได้ลอง / guide, untried]

ข้อควรรู้ [ของเรา / ours]:
- `module avail` เฉย ๆ ยาวมาก ให้ใส่ชื่อเสมอ (`module -t avail <name>`) และอ่านเฉพาะส่วนที่ต้องการ
- หน้านี้ไม่พูดถึง `module save` / `module restore <ชื่อ>` (collection ส่วนตัว) อย่าพึ่งมันใน job; เขียน `module load` ตรง ๆ ใน script ดีกว่า (อ่านง่าย ทำซ้ำได้)
- ชุด default ที่หน้า software guideline เขียนไว้ (มี `xpmem`) เก่าแล้ว ดูชุด 9 ตัวในหัวข้อพื้นฐานด้านบน **[หน้าเก่า / OUTDATED]**

verify: `module -t list` · `module --version`

---

## Application software (p.259817555)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/259817555 · แก้ล่าสุด / modified 2024-02-28 · อ่าน / read 2026-12-15

หน้าสารบัญ (index) ของ software ที่ ThaiSC ติดตั้งและเขียนวิธีใช้ไว้ แบ่งหมวดดังนี้ [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:

| หมวดในหน้าทางการ | อยู่ที่ไหนใน skill นี้ |
|---|---|
| AI, Machine learning, and Deep learning | `../SKILL.md` §6d (Python and machine learning), `../reference-official-guide.md` §2, §5 |
| Bioinformatics | [`apps-bio-climate.md`](apps-bio-climate.md) |
| Chemistry | [`apps-chemistry-cae.md`](apps-chemistry-cae.md) |
| Climate and Weather | [`apps-bio-climate.md`](apps-bio-climate.md) |
| Compiler and Toolchain | [`compilers-mpi.md`](compilers-mpi.md) |
| Computer-Aided Engineering (CAE) | [`apps-chemistry-cae.md`](apps-chemistry-cae.md) |
| Container (Apptainer/Singularity) | `../reference-official-guide.md` §3, `../SKILL.md` §6d (ดูสารบัญใน [`README.md`](README.md) ด้วย) |
| Programming language (R, Python, Perl) | `../SKILL.md` §5, §6d, `../reference-official-guide.md` §2.3 to §2.5 |
| การขอสิทธิ์การเข้าถึง software | หัวข้อถัดไปในไฟล์นี้ |

ก่อนใช้ app ใด ให้เช็คว่า module มีจริงและ version ตรงกับหน้า เพราะหน้าคู่มือบางหน้าเขียนไว้ก่อนการอัปเดตปี 2025 และ 2026 [ของเรา / ours]

verify: `module overview` · `ls /project/common/` (ตัวอย่าง script ของแต่ละ app อยู่ใต้นี้ เช่น `Amber`, `GROMACS`, `Gaussian`, `VASP`, `WRF`, `OpenFOAM`, `QuantumEspresso` [อ่านสดแล้ว / read live])

---

## การขอสิทธิ์การเข้าถึง software (p.307986433)

ที่มา / source: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/307986433 · แก้ล่าสุด / modified 2023-07-20 · อ่าน / read 2026-12-15

software บางตัวใช้ได้เฉพาะบุคคลหรือกลุ่มวิจัยที่เข้าเงื่อนไข license agreement ของผู้ผลิต ThaiSC จึงเปิดสิทธิ์ให้เป็นราย username เท่านั้น module ของ software เหล่านี้อาจ "มองเห็น" ใน `module avail` แต่ใช้ไม่ได้จนกว่าจะได้สิทธิ์ [จากคู่มือ ยังไม่ได้ลอง / guide, untried] (ส่วนที่ว่ามองเห็นแต่ใช้ไม่ได้เป็นการคาดของเรา [ของเรา / ours])

กติการ่วม [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:
- **ผู้ยื่นขอต้องเป็น PI ของโครงการเท่านั้น** สมาชิกส่งแทนโดย cc PI ไม่ได้
- ส่งหลักฐานและรายชื่อทางอีเมล `thaisc-support@nstda.or.th`
- ขอให้หลายคนในอีเมลเดียวได้ ต้องระบุ ชื่อ, HPC username และ software ที่ขอ ของแต่ละคนให้ชัด
- ถ้า PI เคยยื่นหลักฐานของ software นั้นไปแล้ว การเพิ่มสมาชิกทีหลังแจ้งแค่ชื่อและ HPC username
- แต่ละ software จัดการ license ต่างกัน (จำกัดสถานที่ติดตั้ง, lock MAC address, ต้องมี license server) ควรอ่าน license agreement เองให้เข้ากับรูปแบบการใช้ ส่วน software ในระบบกลางของ ThaiSC มีข้อตกลงเพิ่มเติมกับผู้ผลิตแล้ว

ราย software [จากคู่มือ ยังไม่ได้ลอง / guide, untried]:

| Software | หลักฐานที่ต้องส่ง | รายชื่อ |
|---|---|---|
| Amber | มหาวิทยาลัย/หน่วยงานรัฐ: PI ขอจากอีเมลโดเมนของหน่วยงานต้นสังกัด; เอกชน: เอกสารยืนยันว่าเป็น non-profit | ชื่อสมาชิก + HPC username |
| VASP | หลักฐาน license VASP: ภาพหน้าจอ VASP portal ที่มีรายชื่อผู้มีสิทธิ์ หรืออีเมลที่ลงทะเบียนใน portal | ชื่อ-นามสกุล + HPC username ที่ตรงกับอีเมลใน portal; ThaiSC เปิด VASP ที่ติดตั้งไว้ให้เฉพาะผู้ที่ VASP Software GmbH ให้สิทธิ์ |
| Gaussian | มหาวิทยาลัย/หน่วยงานรัฐ: PI ขอสิทธิ์พร้อมยืนยันว่าไม่ได้เป็นคู่แข่งของ Gaussian Inc. | ชื่อสมาชิก + HPC username |

ระยะเวลา: หน้า Support ของ ThaiSC (p.394264577) ระบุว่าคำขอสิทธิ์ software ใช้ราว 3 วันทำการ และต้องมาจาก PI [จากคู่มือ ยังไม่ได้ลอง / guide, untried]
verify: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/394264577

สิ่งที่ agent ทำได้และไม่ควรทำ [ของเรา / ours]:
- agent ไม่ส่งอีเมลแทนใคร ให้ร่างข้อความให้นักวิจัย แล้วบอกว่า PI ต้องเป็นคนส่ง
- ร่างไม่ใส่รหัสผ่านหรือรหัสจาก Authenticator; ใส่แค่ชื่อ, username, ชื่อโครงการ, software
- ก่อนเขียน job ที่ใช้ Amber/VASP/Gaussian ให้เช็คก่อนว่ามีสิทธิ์แล้ว: `id -nG` (ดูว่ามี group ของ software นั้นหรือไม่; หน้า VASP p.260440082 บอกชื่อ group ไว้: `vasp` สำหรับ 6.3.2 และ 6.4.3, ต้องมีทั้ง `vasp` และ `vasp65` สำหรับ 6.5.1 ดู `apps-chemistry-cae.md` หัวข้อ VASP; หน้าขอสิทธิ์ p.307986433 และหน้าอื่นไม่ได้บอกชื่อ group ของ Amber และ Gaussian) และ `module spider <name>/<ver>`; ถ้าไม่แน่ใจให้ถามนักวิจัยหรือ ThaiSC อย่าลองรันเพื่อดูว่าผ่านไหมบน partition ที่เสียเงิน
- อย่าติดตั้ง software ที่มี license เอง ถ้าไม่ได้ license ถูกต้อง: คู่มือ (หน้า proposal) เขียนว่าการติดตั้ง software โดยไม่ได้รับอนุญาตห้ามเด็ดขาด (`../reference-official-guide.md` §2.7)

verify: `module -t avail VASP` · `module -t avail Gaussian` · `module -t avail Amber` · `id`
