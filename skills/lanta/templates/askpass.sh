#!/bin/bash
# สคริปต์ SSH_ASKPASS สำหรับ LANTA
# ssh เรียกสคริปต์นี้ทุกครั้งที่ถามอะไร โดยส่งข้อความที่ถามมาเป็น $1 แล้วอ่านคำตอบจาก stdout
#   - ถามรหัสผ่าน          -> ตอบด้วยรหัสผ่านจากไฟล์รหัสผ่าน (ไม่พิมพ์ออกที่อื่นเลย)
#   - ถาม OTP / code       -> รอไฟล์ ~/.lanta/otp ที่ "คน" เขียนเองได้นานสุด 180 วินาที อ่านแล้วลบทิ้ง
#   - ถามอย่างอื่น          -> จดข้อความที่ถาม (ไม่ใช่คำตอบ) ลง ~/.lanta/prompts.log แล้วตอบว่าง
#
# ไฟล์รหัสผ่าน (ค่าเริ่มต้น ~/.lanta.env ถ้าเก็บไว้ที่อื่นให้แก้ LANTA_PASS_FILE ข้างล่าง) มีบรรทัดเดียว
#   LANTA_PASS='your password'
# เจ้าของบัญชีกรอกเองใน editor ของตัวเอง agent ไม่เปิดไฟล์นี้
# ก่อนกรอกจะมีคำว่า PUT_PASSWORD_HERE อยู่ เช็กว่ากรอกแล้วหรือยังด้วย: grep -c PUT_PASSWORD_HERE ~/.lanta.env  (0 = กรอกแล้ว)

LANTA_DIR=~/.lanta
LANTA_PASS_FILE=~/.lanta.env

p="$1"
if echo "$p" | grep -qi -E "otp|code|token|verification|2fa"; then
  f=$LANTA_DIR/otp
  for i in $(seq 1 180); do [ -s "$f" ] && break; sleep 1; done
  v=$(tr -d ' \r\n' < "$f" 2>/dev/null); rm -f "$f"; printf '%s\n' "$v"
elif echo "$p" | grep -qi pass; then
  # ${...%$'\r'} ตัดตัวขึ้นบรรทัดแบบ Windows ที่ editor อย่าง Notepad อาจแอบใส่มา
  # (บันทึกไฟล์เป็น UTF-8 แบบไม่มี BOM เพราะ BOM ทำให้บรรทัดแรกพัง)
  ( . "$LANTA_PASS_FILE"; printf '%s\n' "${LANTA_PASS%$'\r'}" )
else
  echo "askpass: ไม่รู้จักคำถามนี้ (unknown prompt): $p" >> "$LANTA_DIR/prompts.log"; printf '\n'
fi
