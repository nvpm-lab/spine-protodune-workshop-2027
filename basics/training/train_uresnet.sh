#!/bin/bash

#SBATCH --account=m5252
#SBATCH --qos=shared
#SBATCH --constraint=gpu

#SBATCH --job-name=train_uresnet
#SBATCH --output=batch_outputs/output-train_uresnet.txt 
#SBATCH --error=batch_outputs/output-train_uresnet.txt

#SBATCH --gpus=1
#SBATCH --cpus-per-gpu=6
#SBATCH --mem=16g
#SBATCH --time=0:10:00

srun -n 1 shifter --image ghcr.io/deeplearnphysics/spine:1.5.8 bash -c "spine -c /global/cfs/cdirs/m5252/dune/spine/train/example/uresnet.yaml"
