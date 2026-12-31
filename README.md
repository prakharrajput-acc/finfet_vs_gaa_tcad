# FinFET vs gate-all-around: a 3D TCAD comparison

In this project I built two transistors in 3D in Sentaurus TCAD and compared them: a FinFET and a gate-all-around (GAA) transistor. The FinFET has been the standard transistor in advanced chips for years. Now the industry is moving to gate-all-around. I wanted to see in numbers what this change brings, and where the gain comes from.

Gate-all-around means that the gate wraps around the channel on all sides. The channel can have different shapes. I used flat sheets, called nanosheets, so I call this device the nanosheet device on this page.

To make the comparison fair, I gave both devices the same gate length, gate oxide, doping, supply voltage and physics models. Both are nMOS transistors with a gate length of 16 nm, and I compared them on the same chip area. So the main difference between them is the shape of the channel.

The project has three parts:

1. **Build:** I drew both devices in 3D, with sizes and doping from published papers.
2. **Simulate:** I swept the gate voltage of each device and recorded the current.
3. **Compare:** I read the key results from the curves, such as leakage, drive current and how well the gate controls the channel. Then I compared the drive current at the same leakage.

**Main result:** on the same chip area and at the same leakage, the gate-all-around transistor gives 26% more on-state drive current. Most of this gain comes from fitting more channel into the same area. Its gate also controls the channel better.

## Why move from FinFET to gate-all-around?

A transistor is a switch. The gate opens and closes the channel, the path for the current between source and drain. When the gate is very short, the drain starts to pull on the channel too. The gate then loses some of its control, and the transistor leaks when it should be off. These problems are called short-channel effects.

The way to fight them is to put the gate around more of the channel:

- **FinFET:** the channel is a thin, tall fin of silicon. The gate covers three sides: left, right and top. The bottom of the fin is still connected to the silicon below.
- **Gate-all-around (GAA):** the channel is a stack of thin, flat sheets of silicon, called nanosheets. The gate covers all four sides of every sheet.

There is a second advantage. Current flows along the silicon surface that the gate covers, so more covered surface means more current. The length of this surface around the channel is called the **effective gate width (Weff)**. Stacked sheets fit more of it into the same chip area than fins do.

## The values I used

The main sizes come from a paper by CEA-Leti (reference 1), which compares a FinFET and a nanosheet device of the same height and on the same area. The doping comes from a second paper (reference 2).

| Value | FinFET | Nanosheet | Same? |
| --- | --- | --- | --- |
| Gate length | 16 nm | 16 nm | Same |
| Gate oxide thickness | 0.67 nm | 0.67 nm | Same |
| Spacer width | 4.2 nm | 4.2 nm | Same |
| Source and drain length, each side | 12 nm | 12 nm | Same |
| Source and drain doping | 2e20 cm-3 | 2e20 cm-3 | Same |
| Channel doping | 1e16 cm-3 | 1e16 cm-3 | Same |
| Gate work function | 4.41 eV | 4.41 eV | Same |
| Supply voltage | 0.7 V | 0.7 V | Same |
| Channel | 1 fin | 3 stacked sheets | Different |
| Width of the fin or sheet | 7 nm | 32 nm | Different |
| Height of the fin or sheet | 43 nm | 6.3 nm for each sheet | Different |
| Sides covered by the gate | 3 | 4 | Different |
| Effective gate width, Weff | 93 nm for one fin | 229.8 nm for the stack | Different |

The physics models, the solver settings and the element sizes of the mesh are also the same.

I simulated one fin, because every fin is the same. One nanosheet stack takes the same chip area as **two fins**, so I multiply the FinFET current by two when I compare them on the same area.

A few values are not in the papers, so I assumed them. The READMEs in `1_finfet` and `2_nanosheet` list every value and where it comes from.

## The devices

I drew both devices with Sentaurus Structure Editor. The FinFET is on the left and the gate-all-around device is on the right.

<table border="1">
<tr>
<th align="center">FinFET</th>
<th align="center">Gate-all-around (nanosheet)</th>
</tr>
<tr>
<td align="center"><img src="images/finfet_svisual_tilted_full.png" alt="FinFET in Sentaurus Visual" width="620"><br><b>FinFET: full device</b></td>
<td align="center"><img src="images/nanosheet_svisual_full.png" alt="Nanosheet device in Sentaurus Visual" width="620"><br><b>Gate-all-around: full device</b></td>
</tr>
<tr>
<td align="center"><img src="images/finfet_svisual_fin_no_gate_clean.png" alt="The fin, with the gate hidden" width="620"><br><b>FinFET: gate hidden, one fin</b></td>
<td align="center"><img src="images/nanosheet_svisual_sheets_no_gate.png" alt="The three sheets, with the gate hidden" width="620"><br><b>Gate-all-around: gate hidden, three sheets</b></td>
</tr>
</table>

The top row shows the full devices. In the bottom row the gate, spacers and gate oxide are hidden, so you can see the channel. The colours show the doping: red is the source and drain, and light blue is the almost undoped channel.

### Mesh

The simulator divides the device into small elements and solves the equations at their corner points. This is the mesh. It must be fine where things change quickly, such as next to the gate oxide and where the doping fades. It can be coarse in the silicon far below.

<table border="1">
<tr>
<th align="center">FinFET</th>
<th align="center">Gate-all-around (nanosheet)</th>
</tr>
<tr>
<td align="center"><img src="images/finfet_mesh_combined.png" alt="Mesh of the FinFET" width="620"><br><b>FinFET: mesh</b></td>
<td align="center"><img src="images/nanosheet_mesh_combined.png" alt="Mesh of the nanosheet device" width="620"><br><b>Gate-all-around: mesh</b></td>
</tr>
</table>

For each device, the top picture shows the whole device in 3D. C1 and C2 are two cuts through it: C1 goes across the channel, under the gate, and C2 goes along the current, from source to drain. In cut C1 you can see the main difference: one tall fin on the left, and three flat sheets on the right.

I also ran the FinFET with a finer mesh, and all results changed by less than 1%. The details are in the README of `1_finfet`.

### Physics models

Both devices use the same models with their default values:

- **Quantum correction** (`eQuantumPotential`): in such a thin channel, the electrons stay a little away from the oxide. The normal equations miss this.
- **Mobility** (`PhuMob`, `Enormal`, `HighFieldSaturation`): electrons slow down because of doping, because of the oxide surface, and because they reach a top speed in a strong electric field.
- **Fermi statistics and bandgap narrowing** (`Fermi`, `OldSlotboom`): needed because the source and drain are doped so heavily.

I solved only for electrons, because they carry the current in an nMOS transistor.

## Results

### Side by side, as simulated

For each device I swept the gate voltage from -0.2 V to 0.7 V twice: once with a low drain voltage (0.05 V) and once with the full 0.7 V. All results are read from these curves.

<img src="images/1_id_vg_curves.png" alt="Current against gate voltage for both devices" width="1150">

| Result | FinFET | Nanosheet | Better |
| --- | --- | --- | --- |
| Threshold voltage at low drain voltage, VtLin (mV) | 87.5 | 99.7 | - |
| Threshold voltage at high drain voltage, VtSat (mV) | 61.5 | 81.2 | - |
| Drain-induced barrier lowering, DIBL (mV/V) | 40.0 | 28.5 | Nanosheet |
| Subthreshold swing at 0.7 V, SS (mV/dec) | 67.8 | 65.4 | Nanosheet |
| Off-state leakage current, Ioff (nA/um) | 12.79 | 5.92 | Nanosheet |
| On-state drive current, Ion (uA/um) | 814.8 | 789.4 | See the next part |

Currents here are divided by the effective gate width of each device. What each result means:

- **Threshold voltage (Vt)** is the gate voltage where the transistor turns on. I read it where the current reaches 1e-7 A/um, so use it to compare these two devices with each other, not with other papers.
- **DIBL** shows how much the drain disturbs the channel. It is the drop in threshold voltage from the low to the high drain voltage, divided by the 0.65 V between them. It is 29% lower in the nanosheet device, because its gate surrounds the channel.
- **Subthreshold swing (SS)** is the gate voltage needed to change the current ten times while the transistor is turning on. I read it between 1 and 10 nA/um. Lower means a sharper switch. The ideal value at room temperature is about 60 mV/dec, and the nanosheet device is closer to it.
- **Off-state leakage current (Ioff)** is the current that still flows at a gate voltage of 0 V, with the drain at 0.7 V. It is less than half in the nanosheet device.
- **On-state drive current (Ion)** is the current when the transistor is fully on, with the gate and the drain at 0.7 V. Here the FinFET looks slightly better, but it also leaks more than twice as much. That makes this line an unfair comparison.

### Comparing at the same leakage

As simulated, the two devices do not leak the same. On the same chip area, the FinFET leaks 2.38 nA and the nanosheet device leaks 1.36 nA. A transistor that leaks more also gives more current when it is on, so comparing them directly is not fair.

**What I changed:** only the gate voltage at which the FinFET turns on. Its shape, size and doping stay the same, and I did not touch the nanosheet device.

**How I changed it:** I moved the whole FinFET curve 16.5 mV to the right, until its leakage at a gate voltage of 0 V was also 1.36 nA. On a real chip, this is done by choosing a gate metal with a different work function, here about 4.43 eV instead of 4.41 eV. This moves the curve and keeps its shape almost the same, so I did not run a new simulation.

**Why this is fair:** both devices now leak the same when they are off. The difference that is left at 0.7 V comes from the devices themselves: how much channel they have and how well the gate controls it.

<img src="images/2_equal_leakage.png" alt="On-current at the same chip area and the same leakage" width="1150">

**What it shows:** even when both leak the same, the nanosheet device gives more current. At a gate voltage of 0.7 V it gives 181.4 uA and the FinFET gives 144.4 uA, so the gain is about 26%. The dashed line in step 2 is the FinFET before I moved its curve.

The table also gives the comparison for each um of gate width. There the two leakages are a little further apart, so I moved the FinFET curve by 22.8 mV.

| On-state drive current at the same leakage | FinFET | Nanosheet | Gain | FinFET curve moved by |
| --- | --- | --- | --- | --- |
| Same chip area: 2 fins against 1 stack (uA) | 144.4 | 181.4 | **+25.6%** | 16.5 mV |
| For each um of gate width (uA/um) | 761.9 | 789.4 | +3.6% | 22.8 mV |

This graph puts the key numbers side by side:

<img src="images/3_key_numbers.png" alt="Key numbers side by side" width="1150">

**Where does the gain come from?** Mostly from extra width. Two fins have an effective gate width of 186 nm and one stack has 229.8 nm, which is 23.5% more in the same area. For each um of gate width, the nanosheet device is only 3.6% better. I put this smaller part down to its better gate control: starting from the same leakage, a sharper switch gets further on by 0.7 V.

So the nanosheet device wins in two ways: it fits more channel into the same area, and it controls that channel better.

### Do the results make sense?

I compared the trends with published work:

- The Leti paper gives about 24% more effective width for the same sizes. I get 23.5%.
- In the Leti paper, DIBL falls from about 58 mV/V for the FinFET to about 46 mV/V for a 32 nm wide sheet (I read these from a graph). My values are lower for both devices, but the direction is the same.
- Intel measured a swing of about 70 mV/dec on its 10 nm FinFETs, which have 7 nm wide fins like mine (reference 5). My FinFET gives 67.8 mV/dec.
- Samsung measured 31% more current than a FinFET and a swing of 65 mV/dec for its gate-all-around transistors (reference 4). These are different devices, so this is only a rough check, but my 26% and 65.4 mV/dec are in the same range.

## What is in each folder

| Folder | What is inside | What you need |
| --- | --- | --- |
| `1_finfet` | The Sentaurus files of the FinFET. `finer_mesh` holds the file for the mesh check | Sentaurus TCAD |
| `2_nanosheet` | The Sentaurus files of the gate-all-around nanosheet device | Sentaurus TCAD |
| `3_results` | The current curves, the result tables and the script that draws the graphs | Python 3 |
| `images` | All pictures on this page | - |

`1_finfet` and `2_nanosheet` have their own READMEs. They explain how to set up and run the simulation, what each file does and what you get at the end.

In `3_results`, the files ending in `_lin.txt` and `_sat.txt` are the current curves at a drain voltage of 0.05 V and 0.7 V. `finfet_results.txt` and `nanosheet_results.txt` hold the results that Sentaurus read from these curves, and `finfet_finer_mesh.txt` holds the results of the mesh check.

## How to make the graphs

You don't need Sentaurus for this, because my curves are already in `3_results`. Open a terminal in the project folder and type:

```
python -m pip install numpy matplotlib
cd 3_results
python plot_comparison.py
```

The script reads the four curves, prints all the numbers of the comparison and saves the three graphs in `images`. If you ran the simulations yourself, you can use your own curves. Copy `IdVgLin_n3_des.plt` and `IdVgSat_n3_des.plt` from each project and give them the names of my curve files.

## Good to know

- This is a comparison of two simulated devices. The currents are not calibrated to a real chip. There is no strain in the silicon, while real FinFETs, such as Intel's (reference 5), use it to raise the current. So trust the difference between my two devices more than the current of each one.
- The equal-leakage result comes from moving the FinFET curve, not from a new simulation with a different work function.
- I checked the finer mesh on the FinFET only. The nanosheet device uses the same element sizes, but I did not repeat the check on it.
- In the nanosheet device, the gate also sits on the silicon base below the sheets, with a thin oxide in between. Some leakage can flow there. It is included in the total, but I did not measure it separately.
- The shapes are simplified: square corners, plain SiO2 as the gate oxide, and simple blocks for the source and drain.
- The doping is placed directly in the device. The making of the transistor is not simulated.
- I compared current, not speed. Speed also depends on the capacitance, which I did not simulate.

## References

1. Barraud et al., CEA-Leti: "Performance and Design Considerations for Gate-All-Around Stacked-NanoWires FETs", IEDM 2017, [doi 10.1109/IEDM.2017.8268473](https://doi.org/10.1109/IEDM.2017.8268473). The sizes of both devices and the supply voltage come from this paper. I also compared the gain in width and the DIBL with it.
2. Ma et al.: [Investigation of Source/Drain Height Variation and Its Impacts on FinFET and GAA Nanosheet FET](https://www.mdpi.com/2079-9292/14/6/1091), Electronics 2025, 14(6), 1091. The doping, the source and drain length and the gate work function come from this paper.
3. Lee et al.: [Sensitivity of Inner Spacer Thickness Variations for Sub-3-nm Node Silicon Nanosheet Field-Effect Transistors](https://pmc.ncbi.nlm.nih.gov/articles/PMC9565639), Nanomaterials 2022, 12(19), 3349. The contact resistance comes from this paper. It was also a guide for the physics models.
4. Bae et al., Samsung: "3nm GAA Technology featuring Multi-Bridge-Channel FET for Low Power and High Performance Applications", IEDM 2018. Used only to check that my results are in a realistic range.
5. Auth et al., Intel: "A 10nm High Performance and Low-Power CMOS Technology Featuring 3rd Generation FinFET Transistors, Self-Aligned Quad Patterning, Contact over Active Gate and Cobalt Local Interconnects", IEDM 2017. Used to check that the swing of my FinFET is realistic.
6. Hung et al.: [Hierarchical Transport Modeling for Path-Finding DTCO](https://in4.iue.tuwien.ac.at/pdfs/sispad2024/SISPAD_2024_40.pdf), SISPAD 2024. Used as a second guide for the physics models.
