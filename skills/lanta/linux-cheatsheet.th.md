# คำสั่งที่ใช้กับ LANTA บ่อย ๆ (ฉบับย่อ)

ไม่ต้องจำ agent พิมพ์ให้เอง หน้านี้มีไว้เวลาอยากรู้ว่าคำสั่งที่เห็นทำอะไร ตัวอย่างที่มี `<...>` ให้แทนด้วยของจริง

## เชื่อมต่อและย้ายไฟล์

| คำสั่ง | ทำอะไร | ตัวอย่าง |
|---|---|---|
| `ssh` | login เข้าเครื่องอื่นผ่านเน็ต แล้วสั่งงานบนเครื่องนั้น (LANTA ถามรหัสผ่าน แล้วถาม Verification code ซึ่งก็คือรหัส 6 หลักจากแอป Authenticator) | `ssh <user>@lanta.nstda.or.th` |
| `scp` | copy ไฟล์ระหว่างเครื่องเรากับ LANTA (ไฟล์ใหญ่ให้ส่งผ่าน transfer node) | `scp data.zip <user>@transfer.lanta.nstda.or.th:/project/<project-dir>/` |
| `rsync -rvz` | copy ทั้งโฟลเดอร์ ส่งเฉพาะส่วนที่เปลี่ยน (ห้ามใช้ `-a` บน LANTA เพราะกลุ่มไฟล์จะผิด แล้วไปกินโควตา home) Git Bash ไม่มี rsync มาให้ | `rsync -rvz results/ <user>@transfer.lanta.nstda.or.th:/project/<project-dir>/results/` |
| `tar czf` / `tar xzf` | รวมไฟล์เล็ก ๆ จำนวนมากเป็นไฟล์เดียวก่อนส่ง (ส่งเร็วกว่ามาก) แล้วค่อยแตกไฟล์ปลายทาง | `tar czf data.tar.gz data/` แล้ว `tar xzf data.tar.gz` |
| `split -b` | หั่นไฟล์ใหญ่เป็นชิ้น ๆ เพราะ scp ส่งต่อจากจุดที่หลุดไม่ได้ หลุดทีก็เสียแค่ชิ้นเดียว ส่งทุกชิ้นใน `scp` **ครั้งเดียว** (scp แต่ละครั้งคือ login ใหม่ ต้องใช้รหัสจาก Authenticator ใหม่) ห้ามวน scp ทีละชิ้น ถ้าหลุด เทียบชื่อและขนาดกับ `ls -l` บน LANTA แล้วส่งเฉพาะชิ้นที่ขาดหรือสั้น ในคำสั่งเดียวอีกเช่นกัน สูตรเต็ม: [`guide/storage-transfer.md`](guide/storage-transfer.md) | `tar czf - data/ \| split -b 2G -d -a 3 - data.tar.gz.part-` แล้ว `scp data.tar.gz.part-* lanta-transfer:<dir>/` |
| `sha256sum` | เช็กว่าไฟล์สองฝั่งเหมือนกันทุกไบต์ (เลขที่ได้ต้องตรงกัน) | `sha256sum data.tar.gz` |
| `wget -c` | โหลดไฟล์จากเน็ต (บน transfer node ตามคู่มือ ThaiSC) `-c` ให้โหลดต่อจากที่ค้างไว้ได้ | `wget -c <url>` |
| `echo ... > ~/.lanta/otp` | เขียนรหัสจาก Authenticator ลงไฟล์ให้สคริปต์ช่วยเอาไปใช้ พิมพ์รหัสที่ขึ้นในแอปตอนนั้นเลย (เปลี่ยนทุก 30 วินาที) | Git Bash: `echo 123456 > ~/.lanta/otp` PowerShell: `Set-Content -NoNewline -Encoding ascii -Path $HOME\.lanta\otp -Value 123456` |

## ส่งงานและดูงาน (Slurm)

| คำสั่ง | ทำอะไร | ตัวอย่าง |
|---|---|---|
| `sbatch` | ส่ง job script เข้าคิว ได้เลข job id กลับมา (ห้ามรัน script ตรง ๆ ด้วย `bash` เพราะจะไปรันบนเครื่อง login) | `sbatch job.sbatch` |
| `squeue` | ดูงานที่รออยู่หรือกำลังรัน `R` = รันอยู่ `PD` = รอคิว | `squeue -u $USER` |
| `myqueue` | ตัวย่อของ `squeue -u $USER` ใช้ได้เฉพาะตอน login เอง (ใน script ไม่มี) | `myqueue` |
| `sacct` | ดูประวัติงานที่จบไปแล้ว ใช้เวลาเท่าไร สถานะอะไร | `sacct -j <jobid> -X -o JobID,Elapsed,State` |
| `scancel` | ยกเลิกงาน (งานที่ทำค้างไว้จะหายไป) | `scancel <jobid>` |
| `scontrol show job` | ดูรายละเอียดงานหนึ่งงาน เช่น เช็กว่าคิดเงินเป็น 0 จริงไหม | `scontrol show job <jobid> \| grep -o 'billing=[0-9]*'` |
| `sinfo` | ดูว่ามี partition อะไรบ้าง ว่างหรือเต็ม | `sinfo -s` |
| `sacct ... MaxRSS` | ดูว่างานจบเพราะ RAM ไม่พอหรือหมดเวลา | `sacct -j <jobid> -o JobID,State,ExitCode,MaxRSS,ReqMem,Elapsed -P` |
| `tail -n` | ดูบรรทัดท้าย ๆ ของ log งาน (agent ไม่ใช้ `tail -f` เพราะจะค้างไม่จบ) | `tail -n 50 runs/<name>-<jobid>.out` |
| `scontrol show res` | ดูช่วงปิดปรับปรุงเครื่อง ถ้างานรอด้วยเหตุผล `ReqNodeNotAvail` | `scontrol show res` |
| `sacctmgr show qos` | ดูเพดานของโปรเจกต์ เช่น รันพร้อมกันได้กี่งาน ใช้ GPU ได้กี่ใบ | `sacctmgr -P show qos <project>` |
| `sinteract` | ขอเครื่องมาใช้แบบโต้ตอบ สำหรับนักวิจัยพิมพ์เองในเทอร์มินัลของตัวเองเท่านั้น (agent ใช้ `sbatch` ผ่าน `free-sbatch` เสมอ) เช็กค่าคิดเงินของ partition ด้วยมือก่อน นับเวลาตลอดที่เปิดค้างไว้ ใช้เสร็จต้องพิมพ์ `exit` ถ้าไม่ใส่ `-p` จะไปลง `compute-devel` ซึ่งเสีย SHr | `sinteract -A <project> -p gpu-limited -G 1 -c 16 -t 00:30:00` |
| `sbatch --test-only` | ถามคิวว่างานนี้น่าจะได้เริ่มเมื่อไร โดยไม่ส่งงานจริง ไม่เสีย SHr | `sbatch --test-only -A <project> -p gpu-limited --gpus=1 -c 16 -t 10 --wrap=true` |
| `timeout` | ตัดคำสั่งทิ้งถ้ารันนานเกินที่กำหนด กันคำสั่งค้าง | `timeout 240 git clone <url>` |

## เงินกับพื้นที่

| คำสั่ง | ทำอะไร | ตัวอย่าง |
|---|---|---|
| `sbalance` | ดู SHr ที่โปรเจกต์ได้มา ใช้ไป และเหลือเท่าไร | `sbalance` |
| `sbill` | ดูว่างานแต่ละงานใช้ทรัพยากรไปเท่าไร (ใช้ได้บนเครื่อง login หลักเท่านั้น) | `sbill -j <jobid>` หรือ `sbill -S 12/01/26 -E 12/15/26` |
| `myquota` | ดูพื้นที่เก็บไฟล์ที่ใช้ไปใน home กับ project | `myquota` |

## โปรแกรมบนเครื่อง

| คำสั่ง | ทำอะไร | ตัวอย่าง |
|---|---|---|
| `module avail` | ดูว่ามีโปรแกรม/เวอร์ชันอะไรให้โหลดบ้าง | `module avail cuda` |
| `module load` | โหลดโปรแกรมเวอร์ชันที่ต้องการมาใช้ (ระบุเวอร์ชันทุกครั้ง และโหลดทีละบรรทัด) | `module load cuda/13.0` |
| `module purge` | ล้างโปรแกรมที่โหลดไว้ทั้งหมด เริ่มใหม่สะอาด ๆ | `module purge` |

## Python บน LANTA

| คำสั่ง | ทำอะไร | ตัวอย่าง |
|---|---|---|
| `module load Miniforge3` | โหลด conda มาใช้ (ใส่เวอร์ชันด้วย) | `module load Miniforge3/25.3.0-3` |
| `conda create -y -p` | สร้าง environment ไว้ในโฟลเดอร์โปรเจกต์ (อย่าไว้ใน home เพราะที่เต็มเร็ว) `-y` ให้ไม่ต้องรอตอบ yes | `conda create -y -p /project/<project-dir>/<my-folder>/envs/myenv -c conda-forge python=3.12` |
| `conda activate` | เปิดใช้ environment | `conda activate /project/<project-dir>/<my-folder>/envs/myenv` |
| `conda deactivate` | ปิด environment ก่อน `module purge` หรือก่อนส่งงาน | `conda deactivate` |
| `apptainer exec --nv` | รันโปรแกรมใน container โดยให้เห็น GPU | `apptainer exec --nv -B $PWD:$PWD image.sif python3 train.py` |

## แก้ปัญหาที่เจอบ่อย

| คำสั่ง | ทำอะไร | ตัวอย่าง |
|---|---|---|
| `sed -i 's/\r$//'` | แก้ script ที่เขียนบน Windows ให้ Slurm รับ (error เรื่อง DOS line breaks) | `sed -i 's/\r$//' job.sbatch` |
| `chgrp -R` | เปลี่ยนกลุ่มไฟล์ให้เป็นของโปรเจกต์ ไม่งั้นไปกินโควตา home | `chgrp -R <project> <folder>` |
| `chmod g+s` | ให้ไฟล์ใหม่ในโฟลเดอร์ได้กลุ่มของโปรเจกต์เอง | `chmod g+s <folder>` |
| `ls -la` | ดูให้ชัดก่อนลบอะไร (ลบแล้วกู้คืนเองไม่ได้) | `ls -la <folder>` |
| `du -sh` | ดูว่าโฟลเดอร์ไหนกินที่เยอะ รวมไฟล์ที่ขึ้นต้นด้วยจุด (cache มักซ่อนอยู่ในนั้น) ดูเฉพาะโฟลเดอร์ของเราเอง ไฟล์ของคนอื่นห้ามลบ | `du -sh <folder>/.[!.]* <folder>/* 2>/dev/null \| sort -h \| tail` (home: `du -sh ~/.[!.]* ~/*`) |
| `export LD_LIBRARY_PATH=...` | แก้ error `libcudart.so.13` ตอนใช้ `PrgEnv-nvidia` กับ `cuda/12.X` (จากประกาศ Update Notice #2/2026) | `export LD_LIBRARY_PATH=$CRAY_LD_LIBRARY_PATH:${LD_LIBRARY_PATH}` |

## คำที่เจอบ่อย

- **partition** กลุ่มเครื่องที่มีกติกาและราคาของตัวเอง เช่น `gpu-limited` ฟรีแต่จำกัดเวลา 1 วัน ส่วน `gpu` เสีย SHr
- **SHr** หน่วยที่ใช้คิดค่าเครื่อง GPU A100 หนึ่งใบนาน 1 ชั่วโมงบน `gpu` = 0.75 SHr (ราคาสายวิชาการ 15 บาทต่อ SHr ณ 15 ธ.ค. 2026)
- **job script** ไฟล์ที่บอก Slurm ว่าจะขอเครื่องแบบไหน นานเท่าไร แล้วให้รันอะไร (บรรทัด `#SBATCH`)
- **รหัสจาก Authenticator** รหัส 6 หลักจากแอป Google Authenticator (หรือแอป TOTP ตัวอื่นที่ตั้งจาก secret เดียวกัน) ssh จะถามว่า Verification code ต้องใช้ทุกครั้งที่ login ใหม่ และเปลี่ยนทุก 30 วินาที ส่วน secret key กับ QR ในอีเมลจาก ThaiSC ห้ามส่งให้ใครหรือวางในแชตเด็ดขาด
- **transfer node** เครื่อง `transfer.lanta.nstda.or.th` สำหรับย้ายไฟล์ใหญ่ (เครื่อง login หลักห้ามโอนนานเกิน 5 นาที) ที่ลองแล้วใช้ได้คือ scp จากเครื่องเราขึ้นไป ส่วนการ login เข้าไปโหลดของจากเน็ต (wget, Hugging Face) ThaiSC เขียนวิธีไว้ในคู่มือ แต่ skill นี้ยังไม่เคยลองเอง
- **สถานะงาน** `PD` รอคิว, `R` กำลังรัน, `CD` จบปกติ, `F` จบแบบพัง, `TO` หมดเวลา, `OOM` RAM ไม่พอ, `CA` ถูกยกเลิก
- **checkpoint** การเซฟงานไว้เป็นระยะ ๆ เพราะงานถูกหยุดตรงเวลา `-t` พอดี (gpu-limited ได้ไม่เกิน 1 วันต่องาน) งานยาวต้องเซฟแล้วส่งงานต่อ
- **Update Notice** หน้าประกาศของ ThaiSC ว่าหลังปิดปรับปรุงเครื่องมีอะไรเปลี่ยน ควรอ่านทุกครั้งหลัง maintenance

## อยากเริ่มเรียน Linux

ThaiSC มีคอร์สเรียนเองภาษาไทย (self-paced) เริ่มจาก **"Basic Linux CLI for HPC"** แล้วต่อด้วย "Getting Started with HPC"
ดูรายชื่อคอร์สได้ที่ <https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/1384677380>
