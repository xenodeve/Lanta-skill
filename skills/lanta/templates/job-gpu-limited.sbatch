#!/bin/bash
# งาน GPU งานแรกบน partition gpu-limited ที่ "ฟรี": A100 1 ใบ นาน 10 นาที ส่งผ่าน free-sbatch ห้ามใช้ sbatch เปล่า ๆ
# แทน <project>, <project-dir>, <my-folder>, <short-name> ด้วยค่าจริง แล้วสร้างโฟลเดอร์เก็บ log ก่อน:
#   mkdir -p /project/<project-dir>/<my-folder>/runs
#SBATCH -A <project>
#SBATCH -p gpu-limited
#SBATCH -N 1
#SBATCH --gpus=1
#SBATCH -c 16
#SBATCH -t 00:10:00
#SBATCH -J <short-name>
#SBATCH -o /project/<project-dir>/<my-folder>/runs/%x-%j.out

# อธิบายบรรทัดข้างบน:
#   -p gpu-limited  ฟรี (billing 0 ณ 15 ธ.ค. 2026) นานสุด 1 วัน ถ้าใช้แบบเสีย SHr: gpu (5 วัน), gpu-devel (2 ชั่วโมง)
#   -c 16           ไม่เกิน 16 CPU ต่อ GPU บน partition ที่เสีย SHr ขอ CPU มากกว่านี้จะโดนคิดเงินเพิ่ม
#   -t              ใส่ทุกครั้ง ถ้าไม่ใส่ -t งานจะได้เวลา 6 ชั่วโมง

# โหลด module ทีละบรรทัด (module load ที่อยู่ใน pipe จะไม่มีผล)
module purge
module load gcc-native/13.2
module load cuda/13.0

hostname
nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv
echo "CUDA_VISIBLE_DEVICES=$CUDA_VISIBLE_DEVICES"
# ใส่งานของคุณตรงนี้ เครื่อง compute ไม่มีอินเทอร์เน็ต ทุกอย่างที่งานต้องใช้ต้องอยู่บน /project ก่อนแล้ว
# server ที่เปิดในงานนี้ให้ bind แค่ 127.0.0.1
