<p align="center">
  <img src="OcarinaDocker.png" alt="OcarinaDocker" width="250">
</p>

# OcarinaDocker

Molecular docking virtual screening with **Open Babel** + **AutoDock Vina**.

Starting from a file of SMILES codes, OcarinaDocker generates the 3D structures,
converts them to PDBQT, docks each ligand against a receptor and presents the
results in a table sorted by score.

There are two interfaces, which share the same configuration and the same
output files:

| Interface | File | When to use |
|---|---|---|
| Graphical | `ocarinadocker-gui.py` | desktop use, following progress, re-sorting the table |
| Terminal | `ocarinadocker.sh` | headless servers, SSH, automation |

---

## Requirements

- **Open Babel 3** (`obabel`) — Open Babel 2 (`babel`) also works
- **AutoDock Vina** (`vina`) — tested with version 1.2.7
- **Bash 4+** for the terminal interface
- **Python 3** with **Tkinter** for the graphical interface

**Open Babel and AutoDock Vina are not included in this repository.** They are
independent projects that must be downloaded and installed separately, and
their own licenses apply to their use:

| Program | License | Website |
|---|---|---|
| Open Babel | GNU GPL v2 | <https://openbabel.org> |
| AutoDock Vina | Apache 2.0 | <https://vina.scripps.edu> |

### Installing on Linux

**Debian / Ubuntu (apt):**

```bash
sudo apt update
sudo apt install openbabel autodock-vina python3-tk
```

The distribution packages may lag behind the latest releases.

**Conda (any distribution):**

```bash
conda install -c conda-forge openbabel vina
```

**AutoDock Vina precompiled binary** (to get the latest version):

1. Download the Linux executable from the
   [releases page](https://github.com/ccsb-scripps/AutoDock-Vina/releases)
   (e.g. `vina_1.2.7_linux_x86_64`).
2. Make it executable and put it in a directory on your `PATH`:

   ```bash
   chmod +x vina_1.2.7_linux_x86_64
   sudo mv vina_1.2.7_linux_x86_64 /usr/local/bin/vina
   ```

3. Point the *Vina (dir)* field to `/usr/local/bin`.

### Checking the installation

To check what is installed:

```bash
obabel -V
vina --version
python3 -c "import tkinter; print('tkinter ok')"
```

On Debian/Ubuntu, if Tkinter is missing: `sudo apt install python3-tk`

---

## Quick start

```bash
# graphical interface
./ocarinadocker-gui.py

# terminal interface (menu)
./ocarinadocker.sh
```

On the first run, the example files in the directory are detected
automatically (`ligands.smi`, `dock1.receptor.pdbqt`, `dock1.conf`). Check the
fields, adjust the number of parallel processes and run.

---

## Graphical interface

<p align="center">
  <img src="OcarinaDocker1-0.png" alt="OcarinaDocker 1.0 graphical interface" width="800">
</p>

*OcarinaDocker 1.0 after screening the 100 example ligands in `ligands.smi`
against `dock1.receptor.pdbqt`, with 16 parallel processes (124 s on a 24-core
machine).*

The window has three parts:

- **Configuration** — the six fields described in
  [Configuration](#configuration), each with a *Browse...* button, plus the
  number of parallel processes.
- **Action bar** — *Run screening*, *Stop*, *Export CSV*, a progress bar and a
  status line (`processing 18/100`, `finished: 100/100 ok in 124s`).
- **Results / Log tabs** — the ranked table of ligands, and a per-ligand log.

Details:

- **`OK` / `!` markers** next to each field check in real time whether the
  binary is executable and whether the file exists. The screening will not
  start while any field shows `!`.
- **The table fills live**, one row per molecule as its docking finishes — no
  need to wait for the whole batch.
- **Column headers are clickable** to re-sort (score, Δ, name, index, SMILES);
  clicking again reverses the order. The `Rank` column always reflects the
  position by score, even when the table is sorted by another column.
- **The `Δ last-best` column** shows the spread of scores between the
  best and the last pose of each ligand (see
  [Score delta between poses](#score-delta-between-poses)).
- **The three best poses** are highlighted in green; failures in red and at
  the end of the ordering.
- **The Stop button** terminates the running Vina processes (interrupted in
  under 1 s, leaving no orphan processes). Ligands already completed remain in
  the table and in `scores.tsv`.
- **Reopening the window reloads** `scores.tsv` from the output directory and
  shows the table from the previous screening.
- **The Log tab** shows one line per ligand. The full detail (Open Babel and
  Vina output) is in `VS/<n>.log`.

---

## Terminal interface

```
=====================================================
  OcarinaDocker 1.0 - virtual screening (Open Babel + Vina)
=====================================================

  1) Open Babel (dir)   [ok]  /usr/bin
  2) Vina (dir)         [ok]  /usr/bin
  3) SMILES file        [ok]  .../ligands.smi
  4) Receptor .pdbqt    [ok]  .../dock1.receptor.pdbqt
  5) Vina config        [ok]  .../dock1.conf
  6) Output directory         .../VS
  7) Parallel processes       1

  r) Run the virtual screening
  t) Show results table
  e) Export results to CSV
  q) Quit
```

The results table looks like this:

```
#      LIGAND                          SCORE     DELTA    RANK
--------------------------------------------------------------
2      flavone_X                      -9.464     2.871       1
4      chalcone_Y                     -8.687     1.954       2
1      artemisinin_like               -8.105     2.410       3
5      lig_5                          -7.924     0.836       4
3      bad_molecule                       NA        NA       5

total: 5  |  ok: 4  |  failed: 1  |  best score: -9.464 kcal/mol
```

### Non-interactive use

Useful in scripts and remote sessions, using the already saved configuration:

```bash
./ocarinadocker.sh --run      # run the screening
./ocarinadocker.sh --table    # show the results table
./ocarinadocker.sh --csv      # export results.csv
./ocarinadocker.sh --help     # help
```

---

## Configuration

The six configurable fields:

| Field | Description |
|---|---|
| Open Babel (dir) | directory of the executables (`obabel` or `babel`) |
| Vina (dir) | directory of the `vina` executable |
| SMILES file | list of molecules to test |
| Receptor | protein already prepared as `.pdbqt` |
| Vina config | search box and docking parameters |
| Output directory | where results and intermediate files go |

Both interfaces write to **`.ocarinadocker.conf`** in the project directory.
Settings made in the GUI apply to the terminal and vice versa. The file is
plain text:

```sh
BABEL_DIR="/usr/bin"
VINA_DIR="/usr/bin"
SMILES="/path/ligands.smi"
RECEPTOR="/path/receptor.pdbqt"
VINA_CONF="/path/dock1.conf"
OUTPUT_DIR="/path/VS"
JOBS="4"
```

Config files from older versions (with the `CONF_VINA` and `SAIDA` keys) are
still read; they are rewritten with the new keys the next time they are saved.

### SMILES file

One ligand per line. The name in the second column is optional; without it,
the molecule is named `lig_<n>` according to its position in the list:

```
CN1CCN(CC1)C(=O)c1ccc(cc1)c1cc(=O)c2ccccc2o1    flavone_X
OC1=CC(O)=C(C=C1)C(=O)\C=C\C1=CC=CC(O)=C1O      chalcone_Y
Oc1ccc(cc1)c1cc2cc(O)cc(C#N)c2o1
```

### Vina configuration

Defines the search box on the receptor. The project's `dock1.conf`:

```
center_x = 117.00
center_y = -16.00
center_z = 68.00
size_x = 18.00
size_y = 18.00
size_z = 18.00

energy_range = 3
exhaustiveness = 8
num_modes = 10
```

---

## What happens to each ligand

1. `obabel -ismi ... -omol2 --gen3D` — generates the 3D structure
2. `obabel ... -opdbqt -p 7.4` — converts to PDBQT, protonating at pH 7.4
3. `vina --config ... --receptor ... --ligand ...` — runs the docking
4. The score is read from the `REMARK VINA RESULT` line of the best pose,
   and the delta from the scores of the best and the last pose

### Score delta between poses

Vina writes up to `num_modes` poses per ligand, ordered from best to worst. The
**delta** column is the score of the last pose minus the score of the best
pose (in kcal/mol, always ≥ 0):

```
delta = score(last pose) - score(best pose)
```

`energy_range` in the Vina config (3 kcal/mol in `dock1.conf`) is the
*maximum* difference Vina allows between the best and the worst pose it
writes, so the delta is never larger than that. It is often smaller: if Vina
finds fewer distinct poses than `num_modes`, or the poses it finds are close in
energy, the spread shrinks. A small delta means the poses found have similar
scores; a delta close to `energy_range` means the scores are spread out.

If any step fails, the ligand is recorded as `NA` / `failed` and the screening
**continues** with the rest — one invalid SMILES does not bring down the batch.

---

## Output files

In the output directory (`VS/` by default):

| File | Contents |
|---|---|
| `scores.tsv` | results as TSV: index, name, score, SMILES, delta |
| `results.csv` | export sorted by score, with rank and delta columns |
| `<n>-docked.pdbqt` | docking poses, for inspection in PyMOL/Chimera |
| `<n>.log` | full Open Babel and Vina output for that ligand |
| `<n>.smi`, `<n>.mol2`, `<n>.pdbqt` | preparation intermediates |

`scores.tsv` uses the same format in both interfaces: a screening run in the
GUI can be read by `./ocarinadocker.sh --table` without conversion, and vice versa.
Files from earlier versions, without the delta column, still load; their
delta shows as `NA`.

---

## Performance

Each ligand is independent, so parallelism scales almost linearly. With 24
cores, use somewhere between 12 and 20 processes. As a reference, the 100
example ligands in `ligands.smi` take about 2 minutes (124 s) with 16
processes on a 24-core machine.

In the GUI, the spinbox arrows stop at the machine's core count. On a shared
server, leave some headroom for other users.

---

## Troubleshooting

**`babel: command not found`**
Open Babel 3 installs only `obabel`. Both interfaces detect which of the two
exists in the given directory and use whichever is available — just point the
field to the right directory.

**Many ligands with `NA` / `failed`**
Open the ligand's `VS/<n>.log`. The most common causes are malformed SMILES
and a ligand outside the search box defined in the `.conf`.

**The GUI does not open**
It needs a graphical environment. Over remote access, use `ssh -X`, or run the
terminal interface, which does not depend on `DISPLAY`.

**Scores out of order in the table**
Already handled: sorting forces `LC_ALL=C` so the decimal point is interpreted
regardless of locale. In locales with a decimal comma (such as `pt_BR`),
numeric `sort` would otherwise place `-8.105` above `-8.695`.

---

## Project files

```
ocarinadocker.sh          terminal interface
ocarinadocker-gui.py      graphical interface (Tkinter)
ocarinadocker-legacy.sh   original version of the script, preserved
.ocarinadocker.conf       saved configuration (created on first use)

ligands.smi               example with 100 ligands
dock1.conf                docking search box
dock1.receptor.pdbqt      prepared receptor
dock1.ligand.pdbqt        reference ligand
VS/                       default output directory
```

### About the original version

`ocarinadocker-legacy.sh` is the initial script, kept for reference. It looped
over a `seq 1 954` hard-coded in the script, with a fixed receptor and
configuration, and used `babel` (Open Babel 2). The current interfaces read
the number of molecules from the file itself, make those paths configurable
and record failures instead of writing an empty score.

One difference in results to keep in mind: the PDBQT conversion step now
passes `-p 7.4`, protonating molecules at physiological pH. Scores obtained
with the original version may differ slightly because of this.

---

## License

OcarinaDocker is free and unencumbered software released into the public
domain under [The Unlicense](LICENSE). Anyone may copy, modify, use and
distribute it, for any purpose, without restriction.

---

<p align="center">
  Developed by <a href="https://evomol-lab.imd.ufrn.br">EvoMol-Lab</a><br>
  <a href="https://evomol-lab.imd.ufrn.br">
    <img src="EvoMol.png" alt="EvoMol-Lab" width="150">
  </a>
</p>
