# คู่มือ LANTA แยกตามบท (LANTA guide, chapter by chapter)

โฟลเดอร์นี้ย่อคู่มือทางการของ ThaiSC ทุกหน้าลงเป็นบท ๆ ให้ agent อ่านก่อนลงมือ ไม่ใช่เอกสารทางการของ ThaiSC
เขียนด้วยคำของเราเอง ยกคำพูดจากหน้าเดิมแค่สั้น ๆ คำสั่ง ชื่อ option และศัพท์เทคนิคคงเป็นภาษาอังกฤษ

- ที่มา: Confluence space `LANTA` (https://thaisc.atlassian.net/wiki/spaces/LANTA, ทางเข้า http://thaisc.io/en/docs) 124 หน้า
  และ space `PREP` (How-to articles, https://thaisc.atlassian.net/wiki/spaces/PREP/pages/188907525) 15 หน้า
  อ่านผ่าน REST API สาธารณะเมื่อ 2026-12-15
- รายการหน้าทั้งหมด (ตัวหาร), สถานะ และคำสั่งเช็กซ้ำ: [`../coverage.md`](../coverage.md)
- กฎใน [`../SKILL.md`](../SKILL.md) ชนะตัวอย่างในหน้าคู่มือเสมอ (ลำดับความสำคัญ: "What is a rule here")

## ป้ายกำกับ (tags)

| ป้าย | ความหมาย |
|---|---|
| `[อ่านสดแล้ว / read live]` | อ่านจากเครื่อง LANTA จริงด้วยคำสั่ง read-only หรือ job ฟรี (ระบุวันที่) |
| `[จากคู่มือ ยังไม่ได้ลอง / guide, untried]` | หน้าคู่มือเขียนไว้ skill นี้ยังไม่ได้ลองเอง |
| `[ของเรา / ours]` | ข้อสรุป ข้อแก้ หรือนิสัยความปลอดภัยของ skill นี้ ไม่ใช่คำของ ThaiSC |
| `**[เสียเงิน / PAID]**` | ตัวอย่างในหน้าใช้ partition ที่คิด SHr (`gpu`, `compute`, `memory`, `*-devel`, `*-long`, หรือ `sinteract` ที่ไม่ใส่ `-p` ซึ่งไปลง `compute-devel`) ให้เปลี่ยนเป็น `-limited` ผ่าน `free-sbatch` หรือขอ OK จากผู้อนุมัติก่อน |
| `**[หน้าเก่า / OUTDATED]**` | หน้าคู่มือไม่ตรงกับระบบจริงแล้ว บอกไว้ว่าค่าปัจจุบันคืออะไร |
| `verify: <คำสั่ง>` | คำสั่ง read-only (หรือ URL) ที่ใช้เช็กค่านั้นซ้ำก่อนใช้งาน ทั้งชุดรันได้ด้วย [`../templates/lanta-facts-check.sh`](../templates/lanta-facts-check.sh) |

ค่าที่มีเวอร์ชัน (โมดูล, partition, ขีดจำกัด, driver, ราคา) เป็นแค่ "แนวทาง" ที่อ่านไว้วันเดียว ก่อนพึ่งค่าไหน ให้รันบรรทัด
`verify:` ของมัน ถ้าระบบจริงต่าง ให้ทำตามระบบจริงและบอกนักวิจัยหนึ่งบรรทัด

## บท (chapters)

| บท | ไฟล์ |
|---|---|
| บัญชี โครงการ การ login, Authenticator, VS Code / MobaXterm | [`access-login.md`](access-login.md) |
| นโยบายการใช้ frontend, support, Update Notice, training | [`policy-support.md`](policy-support.md) |
| FAQ และการแก้ปัญหา | [`faq-troubleshooting.md`](faq-troubleshooting.md) |
| พื้นที่เก็บข้อมูลและการโอนไฟล์ | [`storage-transfer.md`](storage-transfer.md) |
| Slurm: partition, ส่งงาน, ดูสถานะ, ยกเลิก, array, interactive | [`slurm-jobs.md`](slurm-jobs.md) |
| SHr: `sbalance`, `sbill`, การคิดเงิน | [`billing.md`](billing.md) |
| ระบบ module และขอสิทธิ์ซอฟต์แวร์ | [`modules-software.md`](modules-software.md) |
| คอมไพเลอร์, MPI, EasyBuild, Intel | [`compilers-mpi.md`](compilers-mpi.md) |
| Python: Mamba / Miniforge, cray-python, uv, Jupyter | [`python.md`](python.md) |
| GPU, PyTorch หลายการ์ด, NCCL, Hugging Face | [`gpu-ai.md`](gpu-ai.md) |
| Apptainer (container) | [`containers.md`](containers.md) |
| โปรแกรมเคมีและ CAE | [`apps-chemistry-cae.md`](apps-chemistry-cae.md) |
| ชีวสารสนเทศ ภูมิอากาศ (WRF) และ how-to อื่น ๆ | [`apps-bio-climate.md`](apps-bio-climate.md) |

## หัวข้อของ SKILL.md ที่ย้ายมาไว้ที่นี่ (ไม่ใช่หน้าคู่มือ ThaiSC)

สี่ไฟล์นี้คือหัวข้อยาว ๆ ของ [`../SKILL.md`](../SKILL.md) ที่ย้ายมาทั้งหัวข้อโดยไม่แก้เนื้อหา เพื่อให้ SKILL.md สั้นลง เขียนเป็นภาษาอังกฤษสำหรับ agent
และใช้ป้ายแบบ SKILL.md (`(read)`, `(ours)`, ...) ไม่ใช่ป้ายในวงเล็บเหลี่ยมของบทข้างบน SKILL.md ยังมีหัวข้อสั้น ๆ ที่บอกกฎหลักของแต่ละไฟล์

| หัวข้อใน SKILL.md | ไฟล์ |
|---|---|
| Local setup, First-time setup (agent-led) | [`agent-setup.md`](agent-setup.md) |
| 1. Logging in: ssh config, askpass, `lanta.sh`, transfer node | [`agent-login.md`](agent-login.md) |
| 6c. Common tasks | [`agent-tasks.md`](agent-tasks.md) |
| 6d. Python and machine learning | [`agent-python-ml.md`](agent-python-ml.md) |
