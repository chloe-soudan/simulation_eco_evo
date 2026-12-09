
#!/bin/bash
# chloe.soudan26@imperial.ac.uk
# Scientific computing and simulations for ecology and evolution 
# Part 1: running part1_panelb.R in HPC
#PBS -N panelb
#PBS -l select=1:ncpus=1:mem=4gb
#PBS -l walltime=12:00:00
#PBS -J 1-20
#PBS -j oe

cd $PBS_O_WORKDIR 

module spider R
module load R/4.4.1-gfbf-2023b

echo "R is about to run"

R --vanilla < $HOME/part1_panelb.R

echo "R has finished running"

mv part1b_simulation_results*.RDA $HOME/
