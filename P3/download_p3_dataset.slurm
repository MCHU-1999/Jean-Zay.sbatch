#!/bin/bash
#SBATCH --job-name=p3_download
#SBATCH --partition=prepost
#SBATCH --account=aiv@cpu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --hint=nomultithread
#SBATCH --time=20:00:00                 # prepost maximum
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.out

# Submit from the repo root:
#   mkdir -p logs && sbatch scripts/download_dataset.slurm
# If it times out, just resubmit: completed files are skipped.

echo "--- Download p3 dataset --- Job ${SLURM_JOB_ID} on $(hostname), $(date)"

TARGET=${DATASET_ROOT:-$SCRATCH/datasets}/p3_dataset
mkdir -p "$TARGET"

module purge
module load anaconda-py3/2024.06
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate p3

curl -sS -m 15 -o /dev/null https://huggingface.co || { echo "ERROR: no internet on this node"; exit 1; }

srun python scripts/download_dataset.py --dataset-root "$TARGET" \
  && touch "$TARGET/.ready" \
  && echo "--- Finished OK: $(date) ---"