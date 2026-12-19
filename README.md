# High-Throughput Genomic Pipeline (HPC) 🧬💻

![Language](https://img.shields.io/badge/Language-Bash-blue)
![Platform](https://img.shields.io/badge/Platform-Linux%20%2F%20HPC-orange)
![Field](https://img.shields.io/badge/Field-Bioinformatics%20%2F%20Genomics-green)

## 📌 Project Overview

This repository contains custom automated command-line workflows developed to process a massive dataset of **35,000+ Non-Tuberculous Mycobacteria (NTM) genomes**. The pipeline is fully optimized for execution on the University of Southampton's *IridisX* High-Performance Computing (HPC) cluster using **SLURM array jobs**.

The primary objective of these scripts is to conduct large-scale, parallelized profiling of:

- **Antimicrobial Resistance (AMR)**: Identifying horizontally acquired resistance genes via AMRFinderPlus.
- **Mobilome & Phage-Defense Systems**: Mapping prophage regions and bacterial defense mechanisms using Phigaro, PADLOC, and DefenseFinder.

## 📂 Repository Structure

All automated batch scripts are located in the `scripts/` directory:

- `scripts/run_phigaro_slurm.sh` : SLURM array job for prophage prediction across all FASTA assemblies.
- `scripts/run_amrfinder_slurm.sh` : SLURM array job for automated AMR gene and point mutation profiling.
- `scripts/run_padloc_slurm.sh` : SLURM array job for systematic phage-defense system mapping.
- `scripts/run_defensefinder_slurm.sh` : SLURM array job for high-throughput anti-phage defense system identification.

## 🚀 Execution Guide (SLURM Workflow)

All scripts are designed as **SLURM array jobs**. Each array task processes one genome. Below is an example using the DefenseFinder script (the same logic applies to the other tools).

### 1. Prepare the sample list

```bash
ls data/*.fasta | xargs -n1 basename | sed 's/\.fasta$//' > samples_list.txt

### 2. Activate the corresponding Conda environment

# DefenseFinder
conda activate defensefinder

# AMRFinderPlus
conda activate amrfinder

# PADLOC
conda activate padloc

# Phigaro
conda activate phigaro

### 3. Submit the SLURM array job

# DefenseFinder
sbatch --array=1-$(wc -l < samples_list.txt)%40 scripts/run_defensefinder_slurm.sh

# AMRFinderPlus
sbatch --array=1-$(wc -l < samples_list.txt)%50 scripts/run_amrfinder_slurm.sh

# PADLOC
sbatch --array=1-$(wc -l < samples_list.txt)%30 scripts/run_padloc_slurm.sh

# Phigaro
sbatch --array=1-$(wc -l < samples_list.txt)%40 scripts/run_phigaro_slurm.sh

#Adjust the % number (maximum concurrent tasks) according to your cluster's limits and the tool's resource usage.

### 4. Monitor job status

# Check overall queue
squeue -u $USER

# Check progress of a specific job
sacct -j <JOB_ID> --format=JobID,State,ExitCode,Elapsed

# Tail a specific task log (example for DefenseFinder)
tail -f results/logs/defensefinder_<JOB_ID>_<TASK_ID>.out

### 5. Check results

# DefenseFinder
find results/defensefinder -name "*defense*" | wc -l

# AMRFinderPlus
find results/amrfinder -name "*.tsv" | wc -l

# PADLOC
find results/padloc -name "*padloc*" | wc -l

# Phigaro
find results/phigaro -name "*phigaro*" | wc -l

#⚠️ Disclaimer: Due to data privacy and clinical confidentiality, this repository only contains the computational pipeline scripts. Raw genomic data (.fasta) and patient-associated metadata from the university research project are strictly omitted.
