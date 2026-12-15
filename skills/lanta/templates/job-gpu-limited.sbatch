#!/bin/bash
# A first GPU job on the FREE gpu-limited partition: 1 A100 for 10 minutes. Submit through free-sbatch, not bare sbatch.
# Replace <project>, <project-dir>, <my-folder>, <short-name>. Create the log folder first:
#   mkdir -p /project/<project-dir>/<my-folder>/runs
#SBATCH -A <project>
#SBATCH -p gpu-limited
#SBATCH -N 1
#SBATCH --gpus=1
#SBATCH -c 16
#SBATCH -t 00:10:00
#SBATCH -J <short-name>
#SBATCH -o /project/<project-dir>/<my-folder>/runs/%x-%j.out

# Notes on the lines above:
#   -p gpu-limited  free (billing 0 on 2026-12-15), 1 day max; paid alternatives: gpu (5 days), gpu-devel (2 hours)
#   -c 16           at most 16 CPUs per GPU: on paid partitions more CPUs raise the bill
#   -t              always set it: without -t a job gets 6 hours

# Load each module on its own line (a module load inside a pipe has no effect).
module purge
module load gcc-native/13.2
module load cuda/13.0

hostname
nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv
echo "CUDA_VISIBLE_DEVICES=$CUDA_VISIBLE_DEVICES"
# Your work goes here. The node has no internet: everything it needs must already be on /project.
# A server started here binds 127.0.0.1 only.
