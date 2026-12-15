#!/bin/bash
# lanta-facts-check.sh — อ่านค่าที่เปลี่ยนตามเวอร์ชันของ LANTA สด ๆ แล้วพิมพ์คู่กับค่าที่ skill จดไว้ (read-only)
# Read-only check of LANTA's versioned facts, printed beside the values this skill recorded (2026-12-15).
#
# ใช้ที่ไหน / where: บน frontend (login node) เท่านั้น ส่งไฟล์ขึ้นไปก่อนผ่าน session ที่เปิดอยู่ (ไฟล์เล็ก ไม่ต้อง login ใหม่):
#   บนเครื่องเรา / locally:  b64=$(base64 -w0 <skill>/templates/lanta-facts-check.sh)
#   ส่งขึ้น / upload:        ~/.lanta/lanta.sh run "mkdir -p /project/<project-dir>/bin && echo '$b64' | base64 -d > /project/<project-dir>/bin/lanta-facts-check.sh" 30
#   (macOS ไม่มี base64 -w0: ใช้ base64 -i <file> | tr -d '\n')
# แล้วรัน / then run:
#   ~/.lanta/lanta.sh run 'bash /project/<project-dir>/bin/lanta-facts-check.sh' 90
#   หรือคนรันเองในเทอร์มินัลของตัวเองหลัง login: bash lanta-facts-check.sh
# สิ่งที่สคริปต์นี้ไม่ทำ / what it never does: ไม่ส่งงาน ไม่จอง node ไม่ใช้ SHr ไม่เขียนไฟล์ใด ๆ
# (no job submission, no allocation, no SHr, no file written); ทุกคำสั่งมี timeout รวมกันไม่เกิน ~55 วินาที
# nvidia-smi ไม่มีบน frontend: ข้อมูลการ์ด GPU ต้องอ่านใน job (ดู SKILL.md §2)
#
# วิธีอ่านผล / how to read it: บรรทัด "recorded" = ค่าที่ skill จดไว้วันที่ 2026-12-15,
# บรรทัด "live" = ค่าตอนนี้ ถ้าไม่ตรงกัน ให้เชื่อค่า live และบอกนักวิจัยหนึ่งบรรทัด (SKILL.md, precedence ข้อ 3)

RECORDED_DATE=2026-12-15

# run <seconds> <command...> : รันแบบมี timeout, stdin ว่าง, ไม่ให้ค้าง
run() {
  local t=$1; shift
  if ! command -v "$1" >/dev/null 2>&1; then echo "  live: n/a ($1 not found here)"; return; fi
  timeout "$t" "$@" </dev/null 2>&1
  local rc=$?
  [ "$rc" -eq 124 ] && echo "  live: n/a (timed out after ${t}s)"
  [ "$rc" -ne 0 ] && [ "$rc" -ne 124 ] && echo "  (exit code $rc)"
  return 0
}

hdr() { printf '\n== %s ==\n' "$1"; }
rec() { printf '  recorded %s: %s\n' "$RECORDED_DATE" "$1"; }

echo "lanta-facts-check: host $(hostname 2>/dev/null), $(date '+%Y-%m-%d %H:%M %Z' 2>/dev/null)"

hdr "Slurm version  (verify: sinfo --version)"
rec "slurm 25.05.4"
run 4 sinfo --version

hdr "Partitions: MaxTime, DefaultTime, nodes, QoS, DefMemPerCPU, billing weights  (verify: scontrol show partition <p> -o)"
rec "compute* 5-00:00:00 def 06:00:00 155 nodes CPU=1.0 | compute-limited 1-00:00:00 CPU=0.0 (free) QoS limitedqueue"
rec "compute-devel 02:00:00 def 00:30:00 5 nodes CPU=1.0 | compute-long 10-00:00:00 def 5-00:00:00 2 nodes QoS longqueue"
rec "gpu 5-00:00:00 174 nodes CPU=6.0,GRES/gpu=96.0,mem=0.75G | gpu-limited 1-00:00:00 143 nodes CPU=0.0,GRES/gpu=0.0 (free) QoS N/A"
rec "gpu-devel 02:00:00 2 nodes (paid, as gpu) | memory 5-00:00:00 CPU=4,mem=.128G | memory-limited 2-00:00:00 CPU=0.0,mem=0.0 (free)"
rec "memory-long 10-00:00:00 | DefMemPerCPU gpu/gpu-limited 7600, compute 1900, memory 32000"
if command -v scontrol >/dev/null 2>&1; then
  timeout 4 scontrol show partition -o </dev/null 2>&1 | awk '{
    n=""; mt=""; dt=""; tn=""; q=""; dm=""; bw="(none: billing field absent)";
    for (i=1;i<=NF;i++) { split($i,kv,"=");
      if (kv[1]=="PartitionName") n=kv[2]; else if (kv[1]=="MaxTime") mt=kv[2];
      else if (kv[1]=="DefaultTime") dt=kv[2]; else if (kv[1]=="TotalNodes") tn=kv[2];
      else if (kv[1]=="QoS") q=kv[2]; else if (kv[1]=="DefMemPerCPU") dm=kv[2];
      else if (kv[1]=="TRESBillingWeights") bw=substr($i, index($i,"=")+1); }
    printf "  live: %-16s max %-11s def %-11s nodes %-4s QoS %-12s DefMemPerCPU %-6s weights %s\n", n, mt, dt, tn, q, dm, bw }'
else echo "  live: n/a (scontrol not found here)"; fi

hdr "GPU type per partition  (verify: sinfo -o '%P %D %G')"
rec "gpu, gpu-devel, gpu-limited: gpu:a100:4 (4x NVIDIA A100-SXM4 40 GB per node; the card itself: nvidia-smi inside a job)"
run 4 sinfo -h -o '  live: %P nodes %D gres %G'

hdr "QoS limits: your accounts, limitedqueue, longqueue  (verify: sacctmgr -n -P show qos <name>)"
rec "project QoS MaxJobsPA 256, MaxSubmitPA 1000, MaxTRESPA cpu=5120,gres/gpu=160, GrpTRESMins billing=<SHr x 7680>, Flags NoDecay"
rec "limitedqueue MaxJobsPA 5 | longqueue MaxJobsPA 1, MaxTRES cpu=128,node=1"
ACCTS=""
if command -v sacctmgr >/dev/null 2>&1; then
  ACCTS=$(timeout 6 sacctmgr -n -P show assoc user="$USER" format=Account </dev/null 2>/dev/null | sort -u | paste -sd, -)
fi
echo "  live: your accounts: ${ACCTS:-n/a}"
QLIST="limitedqueue,longqueue${ACCTS:+,$ACCTS}"
echo "  live: Name|MaxJobsPA|MaxSubmitPA|MaxTRESPA|MaxTRES|GrpTRESMins|Flags"
run 8 sacctmgr -n -P show qos "$QLIST" format=Name,MaxJobsPA,MaxSubmitPA,MaxTRESPA,MaxTRES,GrpTRESMins,Flags

hdr "Key modules  (verify: module -t avail <name>; (D) / default marks the default)"
rec "Miniforge3/25.3.0-3 | Mamba/23.11.0-0 | Miniconda: gone | cuda/10.2 11.0 11.7 11.8 12.0 12.6 12.9 13.0 (default 13.0)"
rec "cuda-compat/13.0 13.3 | Apptainer/1.1.6 | PrgEnv-cray/8.7.0 (login default) | PrgEnv-nvidia (PrgEnv-nvhpc broken)"
rec "cray-python/3.9.13.1 3.10.10 3.11.7 3.12.12 (default 3.12.12) | EasyBuild/4.7.0 4.9.4 5.2.0 (default 5.2.0) | cpe default 26.03"
# module เป็น shell function จึงต้องเรียกผ่าน bash -lc
timeout 14 bash -lc 'module -t avail Miniforge3 Mamba Miniconda cuda cuda-compat Apptainer PrgEnv-cray PrgEnv-nvidia PrgEnv-nvhpc cray-python EasyBuild cpe libfabric 2>&1' </dev/null 2>&1 \
  | grep -E '^(Miniforge3|Mamba|Miniconda3?|cuda|cuda-compat|Apptainer|PrgEnv-[a-z]+|cray-python|EasyBuild|cpe|libfabric)(/|$)' \
  | sed 's/^/  live: /' | head -n 80
# ชื่อ "cpe" ไปตรงกับทุก module ที่ชื่อมี -cpeCray-/-cpeGNU- (หลายร้อยตัว) จึงกรองด้วยชื่อ module ตรง ๆ แบบด้านบน
[ "${PIPESTATUS[0]}" = 124 ] && echo "  live: n/a (module timed out)"

hdr "Balance  (verify: sbalance)"
rec "columns Account Descr Remaining(%) Allocation(SHr) Used(SHr) Remaining(SHr); sbalance -g: 3 SHr per GPU node-hour"
run 6 sbalance

hdr "Storage quota  (verify: myquota)"
rec "/home/<user> 100G, 600000 inodes | /project/<project-dir> 5T, 50000000 inodes"
run 6 myquota

hdr "Reservations (maintenance windows)  (verify: scontrol show res)"
rec "node-level MAINT reservations are common (4 between 2026-12-15 and 12-29); a job whose -t crosses one pends ReqNodeNotAvail"
run 4 scontrol show res

hdr "Not checked here"
echo "  GPU card, driver (recorded 580.65.06 / CUDA 13.0): nvidia-smi exists only inside a job (SKILL.md §2)."
echo "  Prices: https://thaisc.io/th/pricing · Update Notices: https://thaisc.atlassian.net/wiki/spaces/LANTA/pages/814153735"
echo "done."
