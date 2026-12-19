#!/bin/bash
#SBATCH --job-name=padloc
#SBATCH --output=results/logs/padloc_%A_%a.out
#SBATCH --error=results/logs/padloc_%A_%a.err
#SBATCH --time=06:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --array=1-1000%30

# ============================================================
# SLURM array job for PADLOC
# Processes one genome per array task
# ============================================================

set -u

# Activate environment (modify if needed)
# source ~/miniconda3/etc/profile.d/conda.sh
# conda activate padloc

# Paths
INPUT_DIR="data"
OUTPUT_DIR="results/padloc"
LOG_DIR="results/logs"
SAMPLE_LIST="samples_list.txt"

mkdir -p "$OUTPUT_DIR" "$LOG_DIR"

# Create sample list if it doesn't exist
if [ ! -f "$SAMPLE_LIST" ]; then
    ls "$INPUT_DIR"/*.fasta | xargs -n1 basename | sed 's/\.fasta$//' > "$SAMPLE_LIST"
fi

# Get sample for this array task
SAMPLE=$(sed -n "${SLURM_ARRAY_TASK_ID}p" "$SAMPLE_LIST")
GENOME="${INPUT_DIR}/${SAMPLE}.fasta"

if [ ! -f "$GENOME" ]; then
    echo "ERROR: Genome not found: $GENOME"
    exit 1
fi

echo "=============================================="
echo "Task ID:    ${SLURM_ARRAY_TASK_ID}"
echo "Sample:     ${SAMPLE}"
echo "Input:      ${GENOME}"
echo "Start:      $(date)"
echo "=============================================="

# Output directory for this sample
SAMPLE_OUT="${OUTPUT_DIR}/${SAMPLE}"
mkdir -p "$SAMPLE_OUT"

# Skip if already done
if ls "${SAMPLE_OUT}"/*padloc*.csv "${SAMPLE_OUT}"/*padloc*.tsv 2>/dev/null | grep -q .; then
    echo "SKIP: ${SAMPLE} (results already exist)"
    exit 0
fi

# Run PADLOC
padloc --faa "$GENOME" \
    --outdir "$SAMPLE_OUT" \
    --cpu ${SLURM_CPUS_PER_TASK}

EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo "SUCCESS: ${SAMPLE}"
else
    echo "ERROR: ${SAMPLE} (exit code ${EXIT_CODE})"
fi

echo "End: $(date)"
