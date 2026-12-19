#!/bin/bash
#SBATCH --job-name=defensefinder
#SBATCH --output=results/logs/defensefinder_%A_%a.out
#SBATCH --error=results/logs/defensefinder_%A_%a.err
#SBATCH --time=04:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --array=1-1000%40

# ============================================================
# SLURM array job for DefenseFinder
# Processes one genome per array task
# ============================================================

set -u

# Activate environment (modify if needed)
# source ~/miniconda3/etc/profile.d/conda.sh
# conda activate defensefinder

# Paths
INPUT_DIR="data"
OUTPUT_DIR="results/defensefinder"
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
if [ -f "${SAMPLE_OUT}/defense_finder_systems.tsv" ] || [ -f "${SAMPLE_OUT}/${SAMPLE}_defense_finder_systems.tsv" ]; then
    echo "SKIP: ${SAMPLE} (results already exist)"
    exit 0
fi

# Run DefenseFinder
defense-finder run "$GENOME" \
    --out-dir "$SAMPLE_OUT" \
    --threads ${SLURM_CPUS_PER_TASK}

EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo "SUCCESS: ${SAMPLE}"
else
    echo "ERROR: ${SAMPLE} (exit code ${EXIT_CODE})"
fi

echo "End: $(date)"
