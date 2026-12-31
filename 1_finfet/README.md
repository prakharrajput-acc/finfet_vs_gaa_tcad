# FinFET: how to run it

This step builds the FinFET in 3D and simulates it. It is the reference device of this project: the nanosheet device in `2_nanosheet` is compared with it. The channel is one thin, tall fin of silicon, and the gate covers it on three sides: left, right and top. I simulated one fin, because every fin is the same.

I used Sentaurus TCAD N-2017.09 on Linux.

## Steps

**1. Copy this folder into your Workbench project folder.** Work in the copy, so the original stays safe. These files must be in it:

| File | What it does and why it is needed |
| --- | --- |
| `sde_dvs.cmd` | Builds the device: shape, doping and mesh. Every size has its source next to it |
| `sdevice_des.cmd` | Runs the electrical simulation: physics models and voltage sweeps |
| `svisual_vis.tcl` | Plots the curves and reads the results from them |
| `gtree.dat` | The Workbench table. It connects the three tools (SDE, SDevice, SVisual) in one row and holds the gate work function (WF, 4.41 eV) |
| `sde_dvs.prf` | Runs SDE in the background. Without it, a window opens and has to be closed by hand |
| `sdevice_des.prf` | The Workbench settings for SDevice |
| `svisual_vis.prf` | Runs SVisual in the background, for the same reason as SDE |

**2. Run it.** Open a terminal in the copied folder and type:

```
touch .project
gsub -verbose -q local:default -e "1 + 3 + 4" $PWD
```

The first line makes an empty file that tells Workbench that this folder is a project. The second line runs the three steps one after another: 1 builds the device, 3 simulates it, and 4 reads the results.

**3. Look at the results:**

```
grep DOE n4_vis.out
```

The current curves are saved in `IdVgLin_n3_des.plt` (drain at 0.05 V) and `IdVgSat_n3_des.plt` (drain at 0.7 V).

## What you get

Your numbers should match mine:

| Result | Name in the output | Value |
| --- | --- | --- |
| Threshold voltage at low drain voltage, VtLin (mV) | `VtLin_mV` | 87.5 |
| Threshold voltage at high drain voltage, VtSat (mV) | `VtSat_mV` | 61.5 |
| Drain-induced barrier lowering, DIBL (mV/V) | `DIBL_mV_V` | 40.0 |
| Subthreshold swing at a drain voltage of 0.05 V, SS (mV/dec) | `SSlin` | 67.7 |
| Subthreshold swing at a drain voltage of 0.7 V, SS (mV/dec) | `SSsat` | 67.8 |
| Off-state leakage current, Ioff (nA/um) | `Ioff_nA` | 12.79 |
| On-state drive current, Ion (uA/um) | `Ion_uA` | 814.8 |
| On-state drive current of one fin (uA) | `IonFin_uA` | 75.77 |

Currents in uA/um and nA/um are divided by the effective gate width of the fin. The gate covers two sides of 43 nm and a top of 7 nm, so this width is 93 nm. The main README explains how each result is read and what it means.

## The mesh check: `finer_mesh`

The simulator divides the device into small elements. If the elements are too big, the result depends on the mesh and not only on the device. So I built the same FinFET again with smaller elements in the fin and in the silicon right below it, and compared the results. Nothing else in the file is different.

| Largest element | First mesh | Finer mesh |
| --- | --- | --- |
| In the fin, along the current | 2 nm | 1 nm |
| In the fin, across it | 1.75 nm | 1.2 nm |
| In the fin, from bottom to top | 4 nm | 2.5 nm |

| Result | First mesh | Finer mesh |
| --- | --- | --- |
| Threshold voltage, VtLin / VtSat (mV) | 87.5 / 61.5 | 87.5 / 61.5 |
| Drain-induced barrier lowering, DIBL (mV/V) | 40.0 | 40.0 |
| Subthreshold swing, SS, at 0.05 V / 0.7 V (mV/dec) | 67.7 / 67.8 | 67.2 / 67.7 |
| Off-state leakage current, Ioff (nA/um) | 12.79 | 12.74 |
| On-state drive current, Ion (uA/um) | 814.8 | 814.9 |

All results changed by less than 1%, but the simulation took about twice as long. So I kept the first mesh.

To repeat this check, make a second copy of this folder, replace its `sde_dvs.cmd` with the one from `finer_mesh`, and run it in the same way. I did this check with my earlier solver settings. They don't change the result: with the first mesh, the FinFET gave the same numbers with the earlier settings and with the ones in this folder.

## All values of the device

| Value | Used here | Where it comes from |
| --- | --- | --- |
| Fin width | 7 nm | Leti |
| Fin height | 43 nm | Leti |
| Fin pitch, the width of the model | 25 nm | Leti |
| Gate length | 16 nm | Leti |
| Gate oxide thickness (SiO2) | 0.67 nm | Leti (EOT) |
| Spacer width (nitride) | 4.2 nm | Leti |
| Source and drain length, each side | 12 nm | MDPI |
| Source and drain doping (arsenic) | 2e20 cm-3 | MDPI |
| Channel doping (boron) | 1e16 cm-3 | MDPI |
| Doping of the silicon below the fin (boron) | 2e18 cm-3 | MDPI |
| Gate work function | 4.41 eV | MDPI |
| Contact resistance of source and drain | 1e-9 ohm cm2 | Lee et al. |
| Fade of the source and drain doping | 3 nm | Assumed |
| Width of the source and drain blocks | 17 nm, 5 nm wider than the fin on each side | Assumed |
| Gate metal above the fin | 20 nm | Assumed |
| Depth of the isolation oxide (STI) | 50 nm | Assumed |
| Silicon kept below the STI | 30 nm | Assumed |

Voltages in the simulation:

| Voltage | Value |
| --- | --- |
| Drain | 0.05 V and 0.7 V, one curve for each |
| Gate | From -0.2 V to 0.7 V |
| Source and substrate | 0 V |

*Leti*, *MDPI* and *Lee et al.* are references 1, 2 and 3 in the main README. *Assumed* means that I chose the value myself. EOT, the equivalent oxide thickness, means that the thin SiO2 layer stands for the high-k gate oxide of a real chip.
