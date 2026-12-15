#!/bin/bash
# สคริปต์ช่วยใช้ LANTA: เปิด ssh shell ค้างไว้ตัวเดียวทั้งรอบการทำงาน (คนพิมพ์ OTP แค่ครั้งเดียว)
# คำสั่งจะถูกต่อท้ายลงไฟล์ แล้วอ่าน output กลับมาจนเจอตัวบอกจุดจบ (end marker)
#
# วิธีใช้:
#   lanta.sh connect                  เปิด shell ไว้เบื้องหลัง จากนั้นคนเขียน OTP ลง ~/.lanta/otp
#   lanta.sh run '<commands>' [secs]  รันคำสั่งบน LANTA แล้วพิมพ์ output รอนานสุด secs วินาที (ค่าเริ่มต้น 120)
#   lanta.sh status                   บอกว่าเชื่อมต่ออยู่หรือไม่ (connected / not connected)
#   lanta.sh close                    ปิด shell ฝั่ง LANTA
#
# ต้องมี: askpass.sh อยู่ข้างกันใน ~/.lanta, บล็อก "Host lanta" ใน ssh config (ดู ssh_config.example)
# และไฟล์รหัสผ่านตามที่ askpass.sh ระบุ ทำมาเพื่อ Git Bash บน Windows ซึ่งใช้ ssh ControlMaster ไม่ได้
# แต่ก็รันบน macOS และ Linux ได้เหมือนกัน
# อย่ารันงานยาว ๆ ผ่าน `run` ตรง ๆ เพราะ shell มีตัวเดียว งานค้างก็บังคำสั่งอื่นหมด งานคำนวณให้ส่งเป็น job ด้วย sbatch
# ห้ามใช้ nohup ... & บน login node (ห้ามทิ้ง process ยาว ๆ ไว้) ไฟล์ใหญ่ให้ scp จากเครื่องเราไป transfer node แทน

D=~/.lanta; cd "$D" || exit 1
case "$1" in
  connect)
    if [ -f pid ] && kill -0 "$(cat pid)" 2>/dev/null; then echo "เชื่อมต่ออยู่แล้ว (already connected, pid $(cat pid))"; exit 0; fi
    : > cmds; : > out.log; rm -f otp          # ไฟล์ OTP เก่าที่ค้างอยู่จะทำให้ login ด้วยรหัสผิด
    ( SSH_ASKPASS=$D/askpass.sh SSH_ASKPASS_REQUIRE=force ssh -T -o BatchMode=no \
        -o PreferredAuthentications=keyboard-interactive,password lanta 'bash -s' < <(tail -f cmds) > out.log 2>&1
      echo "LANTA_SSH_EXITED rc=$?" >> out.log ) &
    echo $! > pid
    echo "เริ่ม ssh แล้ว (ssh started) รอ OTP ในไฟล์ $D/otp ไม่เกิน 3 นาที (ใน Claude Code ให้ผู้วิจัยพิมพ์: ! echo <OTP> > ~/.lanta/otp)";;
  run)
    m="LANTA_END_$(date +%s)_${RANDOM}${RANDOM}"; n=$(wc -l < out.log); t=${3:-120}   # marker ไม่ซ้ำกัน (ไม่ใช้ %N เพราะ date ของ macOS ไม่มี)
    printf '%s\necho %s rc=$?\n' "$2" "$m" >> cmds
    for i in $(seq 1 "$t"); do grep -q -E "$m|LANTA_SSH_EXITED" out.log && break; sleep 1; done
    tail -n +$((n+1)) out.log
    grep -q "$m" out.log || { echo "lanta.sh: ผ่านไป ${t} วินาทียังไม่เจอ end marker (no end marker): คำสั่งยังรันอยู่ หรือการเชื่อมต่อหลุด"; exit 1; };;
  status)
    if [ -f pid ] && kill -0 "$(cat pid)" 2>/dev/null && ! grep -q LANTA_SSH_EXITED out.log; then echo "เชื่อมต่ออยู่ (connected)"; else echo "ยังไม่ได้เชื่อมต่อ (not connected)"; fi;;
  close)
    echo exit >> cmds; sleep 2; [ -f pid ] && kill "$(cat pid)" 2>/dev/null; rm -f pid; echo "ปิดแล้ว (closed)";;
  *) echo "วิธีใช้ (usage): lanta.sh connect|run '<cmd>' [timeout]|status|close"; exit 2;;
esac
