#!/bin/bash

LIGANDS=ligands.smi
N=$(grep -c . "$LIGANDS")

for i in $(seq 1 "$N"); do
    obabel -ismi "$LIGANDS" -omol2 -O "${i}.mol2" --gen3D -f "$i" -l "$i"
    obabel "${i}.mol2" -O "${i}.pdbqt"
    vina --config dock1.conf --receptor dock1.receptor.pdbqt --ligand "${i}.pdbqt" --out "${i}-docked.pdbqt"
    ENERGY=$(grep -m1 "REMARK VINA RESULT" "${i}-docked.pdbqt" | awk '{ print $4 }')
    echo "The score of molecule $i was $ENERGY" >> results
done
