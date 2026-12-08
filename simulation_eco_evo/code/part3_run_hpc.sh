#!/bin/bash
# chloe.soudan26@imperial.ac.uk
# Scientific computing and simulations for ecology and evolution
# Running predator-prey simulations on HPC
#!/bin/bash

#PBS -N predator_prey
#PBS -l select=1:ncpus=1:mem=8gb
#PBS -l walltime=12:00:00
#PBS -J 1-100
#PBS -j oe

cd $PBS_O_WORKDIR

module load R/4.4.1-gfbf-2023b

echo "Starting HPC job $PBS_ARRAY_INDEX"

R --vanilla < part3_simulate_results.R

echo "Finished HPC job $PBS_ARRAY_INDEX"
