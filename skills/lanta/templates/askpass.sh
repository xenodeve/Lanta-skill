#!/bin/bash
# สคริปต์ SSH_ASKPASS สำหรับ LANTA
# ssh เรียกสคริปต์นี้ทุกครั้งที่ถามอะไร โดยส่งข้อความที่ถามมาเป็น $1 แล้วอ่านคำตอบจาก stdout
#   - ถามรหัสผ่าน              -> ตอบด้วยรหัสผ่านจากไฟล์รหัสผ่าน (ไม่พิมพ์ออกที่อื่นเลย)
#   - ถามรหัสจาก Authenticator -> รอไฟล์ ~/.lanta/otp ที่ "คน" เขียนเองได้นานสุด 180 วินาที อ่านแล้วลบทิ้ง
#     (ssh ของ LANTA ถามว่า "Verification code" คือรหัส 6 หลักจากแอป Google Authenticator หรือแอป TOTP ตัวอื่น
#      ชื่อไฟล์ otp กับคำที่ใช้จับคำถามข้างล่างคงไว้แบบเดิม เพื่อไม่ให้ setup ที่ใช้อยู่พัง)
#   - ถามให้ตั้งหรือยืนยันรหัสผ่าน (คำว่า new, again, retype, expire, change, current)
#                               -> หยุด ssh ทันที ไม่ตอบอะไรเลย ให้คน login เองในเทอร์มินัลของตัวเอง
#                                  (ไม่งั้นสคริปต์จะส่งรหัสผ่านเก่าไปเป็นรหัสใหม่ซ้ำ ๆ)
#   - ถามอย่างอื่น              -> จดข้อความที่ถาม (ไม่ใช่คำตอบ) ลง ~/.lanta/prompts.log แล้วตอบว่าง
#
# ก่อนจับคำ ตัดส่วน user@host ออกจากข้อความที่ถาม (เช่น "(<user>@lanta.nstda.or.th) Password:")
# เพื่อไม่ให้ชื่อผู้ใช้ที่บังเอิญมีคำว่า code หรือ new ไปเข้าทางผิด
#
# ถ้ายังไม่มีไฟล์รหัสผ่าน ยังไม่ได้กรอก หรือรอรหัสจาก Authenticator จนหมดเวลา สคริปต์จะหยุด ssh ตัวที่เรียกมันทันที
# แทนที่จะส่งค่าว่างไป เพราะค่าว่างนับเป็นการ login พลาดหนึ่งครั้ง (พลาดกี่ครั้งถึงโดนล็อกยังไม่รู้)
#
# ไฟล์รหัสผ่าน (ค่าเริ่มต้น ~/.lanta.env ถ้าเก็บไว้ที่อื่นให้แก้ LANTA_PASS_FILE ข้างล่าง) มีบรรทัดเดียว
#   LANTA_PASS='your password'
# เจ้าของบัญชีกรอกเองใน editor ของตัวเอง agent ไม่เปิดไฟล์นี้
# ก่อนกรอกจะมีคำว่า PUT_PASSWORD_HERE อยู่ เช็กว่ากรอกแล้วหรือยังด้วย: grep -c PUT_PASSWORD_HERE ~/.lanta.env  (0 = กรอกแล้ว)

LANTA_DIR=~/.lanta
LANTA_PASS_FILE=~/.lanta.env

stop_ssh() { echo "askpass: $1 ($(date '+%F %T'))" >> "$LANTA_DIR/prompts.log"; echo "askpass: $1" >&2; kill "$PPID" 2>/dev/null; exit 1; }

p="$1"
# ข้อความที่ใช้จับคำ: ตัดคำที่มี @ (user@host) ออกก่อน / the text matched, with any user@host token removed
m=$(printf '%s' "$p" | sed -E 's/[^[:space:]]*@[^[:space:]]*//g')
if printf '%s' "$m" | grep -qi -E "new|again|retype|expire|change|current"; then
  echo "askpass: ถาม: $p" >> "$LANTA_DIR/prompts.log"
  stop_ssh "LANTA ขอให้ตั้งหรือยืนยันรหัสผ่าน สคริปต์ไม่ตอบคำถามนี้ ให้เจ้าของบัญชี login เองในเทอร์มินัลของตัวเอง (ssh <user>@lanta.nstda.or.th) ตั้งรหัสใหม่ แล้วใส่รหัสใหม่ในไฟล์รหัสผ่าน / LANTA asks to set or confirm a password: askpass never answers this; the account owner logs in by hand in their own terminal, sets the new password, then puts the new password in the password file"
elif printf '%s' "$m" | grep -qi -E "otp|code|token|verification|2fa"; then
  f=$LANTA_DIR/otp
  for i in $(seq 1 180); do [ -s "$f" ] && break; sleep 1; done
  [ -s "$f" ] || stop_ssh "รอรหัสจาก Authenticator ครบ 180 วินาทีแล้วไม่มีไฟล์ $f จึงหยุด ssh (no code file: ssh stopped)"
  v=$(tr -d ' \r\n' < "$f" 2>/dev/null); rm -f "$f"; printf '%s\n' "$v"
elif printf '%s' "$m" | grep -qi pass; then
  [ -r "$LANTA_PASS_FILE" ] || stop_ssh "ไม่มีไฟล์รหัสผ่าน $LANTA_PASS_FILE จึงหยุด ssh (no password file: ssh stopped)"
  ! grep -q PUT_PASSWORD_HERE "$LANTA_PASS_FILE" || stop_ssh "ไฟล์รหัสผ่านยังไม่ได้กรอก จึงหยุด ssh (password file not filled: ssh stopped)"
  # ${...%$'\r'} ตัดตัวขึ้นบรรทัดแบบ Windows ที่ editor อย่าง Notepad อาจแอบใส่มา
  # (บันทึกไฟล์เป็น UTF-8 แบบไม่มี BOM เพราะ BOM ทำให้บรรทัดแรกพัง)
  ( . "$LANTA_PASS_FILE"; [ -n "${LANTA_PASS:-}" ] || exit 1; printf '%s\n' "${LANTA_PASS%$'\r'}" ) \
    || stop_ssh "อ่าน LANTA_PASS จากไฟล์รหัสผ่านไม่ได้ จึงหยุด ssh (LANTA_PASS empty or unreadable: ssh stopped)"
else
  echo "askpass: ไม่รู้จักคำถามนี้ (unknown prompt): $p" >> "$LANTA_DIR/prompts.log"; printf '\n'
fi
