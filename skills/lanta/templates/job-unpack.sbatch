#!/bin/bash
# แตกไฟล์ที่ส่งขึ้นมาเป็นชิ้น (data.tar.gz.part-000, -001, ...) บน partition ฟรี compute-limited ส่งผ่าน free-sbatch เท่านั้น
# Unpack an upload sent in parts, on the free compute-limited partition; submit through free-sbatch only.
# สูตรเต็ม (tar | split, scp ครั้งเดียว, ส่งต่อเมื่อหลุด): guide/storage-transfer.md
#
# แทน <project>, <project-dir>, <F> ด้วยค่าจริง แล้วสร้างโฟลเดอร์ log ก่อน: mkdir -p /project/<project-dir>/<F>/runs
# งานนี้: 1) เช็ก sha256 ของทุกชิ้น (หยุดทันทีถ้าชิ้นไหนไม่ตรง) 2) แตกตรงจากชิ้นโดยไม่ต่อเป็นไฟล์ก้อนเดียว (ไม่ต้องใช้ที่สองเท่า)
#         3) แก้ group ให้เป็นของโปรเจกต์ 4) ไม่ลบชิ้นเอง: ลบหลังเช็กผลและได้ yes จากนักวิจัย
#SBATCH -A <project>
#SBATCH -p compute-limited
#SBATCH -N 1
#SBATCH -c 4
#SBATCH -t 04:00:00
#SBATCH -J unpack
#SBATCH -o /project/<project-dir>/<F>/runs/%x-%j.out

# อธิบาย:
#   -p compute-limited  ฟรี (billing 0 ณ 15 ธ.ค. 2026) นานสุด 1 วัน รันพร้อมกันได้ 5 งานต่อ account
#   -c 4                tar กับ gzip ใช้ CPU ไม่กี่ตัว คอขวดคือดิสก์
#   -t 04:00:00         ประมาณจากความเร็ว Lustre ที่อ่านได้ (เขียน ~370 MB/s) 300 GB ใช้ราว 15-30 นาที เผื่อไว้มาก
#                       ไฟล์เล็กจำนวนมากช้ากว่านี้มาก ถ้าหมดเวลาให้ส่งใหม่ด้วย -t ที่ยาวขึ้น (ไม่เกิน 1-00:00:00)

set -euo pipefail
IN='/project/<project-dir>/<F>/incoming'       # ที่วางชิ้นและ parts.sha256
OUT='/project/<project-dir>/<F>/data'         # ที่แตกไฟล์ออกมา
GROUP='<project>'

cd "$IN"
echo "== check $(date '+%F %T')"
sha256sum -c --quiet parts.sha256             # ชิ้นไหนไม่ตรงจะพิมพ์ FAILED แล้วงานหยุด (set -e)
echo "== all parts OK"

mkdir -p "$OUT"
echo "== unpack $(date '+%F %T')"
cat data.tar.gz.part-* | tar xzf - -C "$OUT"   # ข้อมูลที่ไม่ได้บีบ (tar cf) ให้ใช้ tar xf - แทน
echo "== chgrp $(date '+%F %T')"
chgrp -R "$GROUP" "$OUT"                      # กันไฟล์ไปนับเข้าโควตา home
echo "== done $(date '+%F %T')"
du -sh "$OUT"
