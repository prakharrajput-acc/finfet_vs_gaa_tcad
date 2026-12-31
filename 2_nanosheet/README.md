# Gate-all-around nanosheet device: how to run it

This step builds the gate-all-around transistor in 3D and simulates it. The channel is a stack of three thin, flat sheets of silicon, called nanosheets, and the gate covers all four sides of every sheet. The stack is as tall as the fin in `1_finfet` and takes the same chip area as two of those fins. The gate length, gate oxide, doping, voltages, physics models and solver settings are the same as for the FinFET, so the two can be compared.

I used Sentaurus TCAD N-2017.09 on Linux.

## Steps

**1. Copy this folder into your Workbench project folder.** Work in the copy, so the original stays safe. Keep it separate from the FinFET project, because the files have the same names but are different inside. These files must be in it:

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

The simulation step took 51 minutes on my computer, with 4 processor threads and 6 GB of memory.

**3. Look at the results:**

```
grep DOE n4_vis.out
```

The current curves are saved in `IdVgLin_n3_des.plt` (drain at 0.05 V) and `IdVgSat_n3_des.plt` (drain at 0.7 V).

## What you get

Your numbers should match mine:

| Result | Name in the output | Value |
| --- | --- | --- |
| Threshold voltage at low drain voltage, VtLin (mV) | `VtLin_mV` | 99.7 |
| Threshold voltage at high drain voltage, VtSat (mV) | `VtSat_mV` | 81.2 |
| Drain-induced barrier lowering, DIBL (mV/V) | `DIBL_mV_V` | 28.5 |
| Subthreshold swing at a drain voltage of 0.05 V, SS (mV/dec) | `SSlin` | 65.6 |
| Subthreshold swing at a drain voltage of 0.7 V, SS (mV/dec) | `SSsat` | 65.4 |
| Off-state leakage current, Ioff (nA/um) | `Ioff_nA` | 5.92 |
| On-state drive current, Ion (uA/um) | `Ion_uA` | 789.4 |
| On-state drive current of the whole stack (uA) | `IonStack_uA` | 181.39 |

Currents in uA/um and nA/um are divided by the effective gate width of the stack. The gate goes all the way around each sheet, 2 x (32 + 6.3) nm, so three sheets have a width of 229.8 nm. The main README explains how each result is read and compares the two devices.

## The solver settings

This device is harder to simulate than the FinFET. My first run stopped making progress at a gate voltage of 0.69 V. I then made the solver more exact, used smaller voltage steps above 0.5 V, and steadied the mobility calculation in places with almost no electrons. After that, both curves ran up to 0.7 V. The physics models stayed the same.

To keep the comparison fair, I ran the FinFET again with these new settings. Its results did not change.

## All values of the device

| Value | Used here | Where it comes from |
| --- | --- | --- |
| Number of sheets | 3 | Leti |
| Sheet width | 32 nm | Leti |
| Sheet thickness | 6.3 nm | Leti |
| Gap between the sheets | 8 nm | Leti |
| Gap below the lowest sheet | 8 nm | Assumed |
| Width of the model | 50 nm, two fin pitches | Assumed |
| Oxide between the gate and the silicon base below the sheets | 0.67 nm | Assumed |
| Gate length | 16 nm | Leti |
| Gate oxide thickness (SiO2) | 0.67 nm | Leti (EOT) |
| Spacer width (nitride) | 4.2 nm | Leti |
| Source and drain length, each side | 12 nm | MDPI |
| Source and drain doping (arsenic) | 2e20 cm-3 | MDPI |
| Channel doping (boron) | 1e16 cm-3 | MDPI |
| Doping of the silicon below the sheets (boron) | 2e18 cm-3 | MDPI |
| Gate work function | 4.41 eV | MDPI |
| Contact resistance of source and drain | 1e-9 ohm cm2 | Lee et al. |
| Fade of the source and drain doping | 3 nm | Assumed |
| Width of the source and drain blocks | 42 nm, 5 nm wider than the sheets on each side | Assumed |
| Gate metal above the top sheet | 20 nm | Assumed |
| Depth of the isolation oxide (STI) | 50 nm | Assumed |
| Silicon kept below the STI | 30 nm | Assumed |

Voltages in the simulation:

| Voltage | Value |
| --- | --- |
| Drain | 0.05 V and 0.7 V, one curve for each |
| Gate | From -0.2 V to 0.7 V |
| Source and substrate | 0 V |

*Leti*, *MDPI* and *Lee et al.* are references 1, 2 and 3 in the main README. *Assumed* means that I chose the value myself. EOT, the equivalent oxide thickness, means that the thin SiO2 layer stands for the high-k gate oxide of a real chip.
