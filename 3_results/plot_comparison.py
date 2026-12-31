# ---------- FinFET against gate-all-around nanosheet: comparison plots (Python 3) ----------
# Reads the four Id-Vg curves saved by Sentaurus Device and draws three pictures.
#
#   python -m pip install numpy matplotlib
#   python plot_comparison.py
#
# Files it reads, from the same folder as this script:
#   finfet_lin.txt, finfet_sat.txt         one fin,         drain at 0.05 V and 0.7 V
#   nanosheet_lin.txt, nanosheet_sat.txt   one 3-sheet stack, drain at 0.05 V and 0.7 V
#
# Files it writes, in the images folder:
#   1_id_vg_curves.png       both devices as simulated, current per um of gate width
#   2_equal_leakage.png      both devices on the same chip area, set to the same leakage
#   3_key_numbers.png        swing, DIBL and on-current side by side
import os

import numpy as np
import matplotlib
matplotlib.use("Agg")                    # save plots to files, open no windows
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D

FOLDER = os.path.dirname(os.path.abspath(__file__))
IMAGES = os.path.join(FOLDER, "..", "images")

VDD, VD_LOW = 0.7, 0.05                  # drain voltages (V)
W_FIN = 0.093                            # gate width of one fin (um): 2 x 43 nm side + 7 nm top
W_STACK = 0.2298                         # gate width of 3 sheets (um): 3 x 2 x (32 + 6.3 nm)
FINS_PER_STACK = 2                       # two fins fill the same chip area as one stack
I_VT = 1e-7                              # current (A/um) that defines the threshold voltage
os.makedirs(IMAGES, exist_ok=True)


# ---------- 1. Read the curves ----------
def read_curve(name):
    # Each point holds 33 numbers. Number 1 is the gate voltage, 31 the drain current (from 0).
    with open(os.path.join(FOLDER, name + ".txt")) as f:
        numbers = f.read().split("Data {")[1].split("}")[0].split()
    points = np.array(numbers, dtype=float).reshape(-1, 33)
    vg, first = np.unique(points[:, 1], return_index=True)
    return vg, points[first, 31]


def current_at(curve, vg):               # straight line on a log-current plot
    return np.exp(np.interp(vg, curve[0], np.log(curve[1])))


def voltage_at(curve, current):
    return np.interp(np.log(current), np.log(curve[1]), curve[0])


fin_lin, fin_sat = read_curve("finfet_lin"), read_curve("finfet_sat")
sheet_lin, sheet_sat = read_curve("nanosheet_lin"), read_curve("nanosheet_sat")


# ---------- 2. Key numbers of each device ----------
def key_numbers(lin, sat, width):
    lin, sat = (lin[0], lin[1] / width), (sat[0], sat[1] / width)
    vt_lin, vt_sat = voltage_at(lin, I_VT), voltage_at(sat, I_VT)
    return {
        "Vt_lin": 1e3 * vt_lin, "Vt_sat": 1e3 * vt_sat,
        "DIBL": 1e3 * (vt_lin - vt_sat) / (VDD - VD_LOW),
        "SS": 1e3 * (voltage_at(sat, 1e-8) - voltage_at(sat, 1e-9)),
        "Ioff": 1e9 * current_at(sat, 0.0), "Ion": 1e6 * current_at(sat, VDD),
    }


fin, sheet = key_numbers(fin_lin, fin_sat, W_FIN), key_numbers(sheet_lin, sheet_sat, W_STACK)
print("%-28s %10s %10s" % ("As simulated", "FinFET", "Nanosheet"))
for key, unit in (("Vt_lin", "mV"), ("Vt_sat", "mV"), ("DIBL", "mV/V"), ("SS", "mV/decade"),
                  ("Ioff", "nA/um"), ("Ion", "uA/um")):
    print("%-28s %10.2f %10.2f" % (key + " (" + unit + ")", fin[key], sheet[key]))


# ---------- 3. Same leakage for both devices ----------
# The FinFET leaks more. Its curve is slid to a higher gate voltage until both leak the same.
# On a real chip a different gate metal (work function) does this. No new simulation is needed.
def equal_leakage(fin_scale, sheet_scale):
    leakage = current_at(sheet_sat, 0.0) * sheet_scale
    slide = -voltage_at(fin_sat, leakage / fin_scale)
    fin_on = current_at(fin_sat, VDD - slide) * fin_scale
    sheet_on = current_at(sheet_sat, VDD) * sheet_scale
    return leakage, slide, fin_on, sheet_on


area = equal_leakage(FINS_PER_STACK, 1)
per_um = equal_leakage(1 / W_FIN, 1 / W_STACK)
for name, unit, r in (("Same chip area", "uA", area), ("Per um of gate width", "uA/um", per_um)):
    print("\n%s, same leakage: FinFET curve slid %.1f mV" % (name, 1e3 * r[1]))
    print("  on-current: FinFET %.1f, nanosheet %.1f %s (%+.1f%%)"
          % (1e6 * r[2], 1e6 * r[3], unit, 100 * (r[3] / r[2] - 1)))

# ---------- 4. Plots ----------
BLUE, ORANGE, INK, GREY, GRID = "#257de0", "#f47230", "#191919", "#555555", "#e4e4e4"
plt.rcParams.update({
    "font.family": "DejaVu Sans",         # comes with matplotlib, so it looks the same on every PC
    "font.size": 10.5, "text.color": INK, "axes.labelcolor": INK, "axes.edgecolor": "#9a9a9a",
    "xtick.color": GREY, "ytick.color": GREY, "axes.grid": True, "axes.axisbelow": True,
    "grid.color": GRID, "grid.linewidth": 0.6, "lines.linewidth": 2.2,
    "axes.spines.top": False, "axes.spines.right": False,
})
FIN_NAME, SHEET_NAME = "FinFET", "Gate-all-around nanosheet"


def new_figure(title, description, columns, size, wspace, right=0.975):
    fig = plt.figure(figsize=size)
    fig.text(0.045, 0.965, title, fontsize=16, fontweight="bold", va="top")
    fig.text(0.045, 0.895, description, fontsize=11, color=GREY, va="top", linespacing=1.45)
    axes = fig.subplots(1, columns, gridspec_kw=dict(left=0.075, right=right, top=0.70,
                                                     bottom=0.19, wspace=wspace))
    return fig, axes


def heading(ax, text, line):
    ax.text(0, 1.095, text, transform=ax.transAxes, fontsize=11.5, fontweight="bold")
    ax.text(0, 1.03, line, transform=ax.transAxes, fontsize=9.5, color=GREY)


def legend_below(fig, handles):
    fig.legend(handles=handles, loc="lower center", ncol=len(handles), frameon=False,
               fontsize=10.5, bbox_to_anchor=(0.52, 0.015), handlelength=2.6, columnspacing=2.4)


def line(colour, style, label, width=2.2):
    return Line2D([], [], color=colour, linestyle=style, linewidth=width, label=label)


def save(fig, name):
    fig.savefig(os.path.join(IMAGES, name), dpi=160, facecolor="white")
    print("Wrote " + name)


print()

# Plot 1: Id-Vg curves as simulated
fig, axes = new_figure(
    "Drain current against gate voltage: FinFET and gate-all-around nanosheet",
    "Sentaurus TCAD, nMOS, gate length 16 nm, same gate metal (work function 4.41 eV) for both.\n"
    "Current is divided by the gate width, so the two devices can be compared directly.",
    2, (13, 7), 0.2)
for ax, scale in zip(axes, (1.0, 1e6)):
    for curve, width, colour, style in (
            (fin_sat, W_FIN, ORANGE, "-"), (sheet_sat, W_STACK, BLUE, "-"),
            (fin_lin, W_FIN, ORANGE, "--"), (sheet_lin, W_STACK, BLUE, "--")):
        ax.plot(curve[0], curve[1] / width * scale, color=colour, linestyle=style)
    ax.set_xlabel("Gate voltage (V)")
axes[0].set_yscale("log")
axes[0].set_xlim(-0.2, 0.7)
axes[0].set_ylabel("Drain current (A/\u00b5m)")
heading(axes[0], "(a) Log scale", "Shows the leakage and how sharply each device turns on")
axes[1].set_xlim(0, 0.7)
axes[1].set_ylim(0, 900)
axes[1].set_ylabel("Drain current (\u00b5A/\u00b5m)")
heading(axes[1], "(b) Linear scale", "Shows the on-current")
legend_below(fig, [line(ORANGE, "-", FIN_NAME + ", drain 0.7 V"),
                   line(ORANGE, "--", FIN_NAME + ", drain 0.05 V"),
                   line(BLUE, "-", SHEET_NAME + ", drain 0.7 V"),
                   line(BLUE, "--", SHEET_NAME + ", drain 0.05 V")])
save(fig, "1_id_vg_curves.png")

# Plot 2: same chip area, same leakage, shown in three steps
leakage, shift, fin_on, sheet_on = area
fin_leak = current_at(fin_sat, 0.0) * FINS_PER_STACK
FIN_AREA, SHEET_AREA = "FinFET (2 fins)", "Gate-all-around nanosheet (1 stack)"
fig, axes = new_figure(
    "Same chip area, same leakage: the nanosheet gives %.0f%% more on-current"
    % (100 * (sheet_on / fin_on - 1)),
    "Two fins take the same chip area as one nanosheet stack. Drain at 0.7 V.\n"
    "Leakage is the current at a gate voltage of 0 V, when the transistor should be off. "
    "On-current is the current at 0.7 V.",
    3, (15, 7.2), 0.3, right=0.925)        # leaves room for the two values at the right edge
ring = dict(marker="o", linestyle="", markersize=9, markeredgecolor="white", markeredgewidth=1.5,
            clip_on=False, zorder=5)
for ax in axes[:2]:                        # steps 1 and 2: close to 0 V, log scale, in nA
    ax.axvline(0, color="#9a9a9a", linewidth=1)
    ax.set_yscale("log")
    ax.set_xlim(-0.05, 0.10)
    ax.set_ylim(0.1, 100)
    ax.set_xticks([-0.05, 0, 0.05, 0.10])
    ax.set_yticks([0.1, 1, 10, 100], ["0.1", "1", "10", "100"])
    ax.set_xlabel("Gate voltage (V)")
    ax.set_ylabel("Drain current (nA), log scale")
fin_nA, sheet_nA = fin_sat[1] * FINS_PER_STACK * 1e9, sheet_sat[1] * 1e9

axes[0].plot(fin_sat[0], fin_nA, color=ORANGE)
axes[0].plot(sheet_sat[0], sheet_nA, color=BLUE)
axes[0].plot(0, 1e9 * fin_leak, color=ORANGE, **ring)
axes[0].plot(0, 1e9 * leakage, color=BLUE, **ring)
axes[0].annotate("FinFET leaks\n%.2f nA" % (1e9 * fin_leak), (0, 1e9 * fin_leak),
                 xytext=(-0.045, 14), va="center",
                 arrowprops=dict(arrowstyle="-", color=GREY, shrinkB=6))
axes[0].annotate("Nanosheet leaks\n%.2f nA" % (1e9 * leakage), (0, 1e9 * leakage),
                 xytext=(0.025, 0.45), va="center",
                 arrowprops=dict(arrowstyle="-", color=GREY, shrinkB=6))
heading(axes[0], "Step 1: as simulated", "The FinFET leaks more, so it is not a fair start")

axes[1].plot(fin_sat[0], fin_nA, color=ORANGE, linestyle="--", linewidth=1.4)
axes[1].plot(fin_sat[0] + shift, fin_nA, color=ORANGE, linewidth=4.5)
axes[1].plot(sheet_sat[0], sheet_nA, color=BLUE, linewidth=1.8)
axes[1].plot(0, 1e9 * leakage, color=INK, **ring)
axes[1].annotate("Now both leak\n%.2f nA" % (1e9 * leakage), (0, 1e9 * leakage),
                 xytext=(0.025, 0.45), va="center",
                 arrowprops=dict(arrowstyle="-", color=GREY, shrinkB=6))
level = 30e-9                              # height (A) at which the arrow is drawn
before = voltage_at(fin_sat, level / FINS_PER_STACK)
axes[1].annotate("", (before + shift, 1e9 * level), xytext=(before, 1e9 * level),
                 arrowprops=dict(arrowstyle="-|>", color=INK, linewidth=1.6, shrinkA=0, shrinkB=0),
                 zorder=6)
axes[1].text(before - 0.010, 1.6e9 * level, "FinFET curve\nmoved %.1f mV\nto the right" % (1e3 * shift),
             ha="right", va="center")
heading(axes[1], "Step 2: make the leakage equal", "Like choosing another gate metal for the FinFET")

axes[2].plot(fin_sat[0] + shift, fin_sat[1] * FINS_PER_STACK * 1e6, color=ORANGE)
axes[2].plot(sheet_sat[0], sheet_sat[1] * 1e6, color=BLUE)
axes[2].set_xlim(0, 0.7)
axes[2].set_ylim(0, 200)
axes[2].set_xlabel("Gate voltage (V)")
axes[2].set_ylabel("Drain current (\u00b5A), linear scale")
for on, colour in ((fin_on, ORANGE), (sheet_on, BLUE)):
    axes[2].plot(VDD, 1e6 * on, color=colour, **ring)
    axes[2].annotate("%.1f \u00b5A" % (1e6 * on), (VDD, 1e6 * on), xytext=(9, 0),
                     textcoords="offset points", va="center", fontweight="bold")
heading(axes[2], "Step 3: compare the on-current",
        "Same leakage, but the nanosheet gives %.0f%% more" % (100 * (sheet_on / fin_on - 1)))
legend_below(fig, [line(ORANGE, "-", FIN_AREA), line(BLUE, "-", SHEET_AREA),
                   line(ORANGE, "--", "FinFET before it was moved (step 2 only)", 1.4)])
save(fig, "2_equal_leakage.png")

# Plot 3: key numbers
fig, axes = new_figure(
    "FinFET and gate-all-around nanosheet: key numbers",
    "Swing and DIBL are as simulated; 60 mV per decade is the ideal swing at room temperature. "
    "On-currents are at the\n"
    "same leakage (FinFET curve slid %.1f mV in c, %.1f mV in d). "
    "The gain in c is mostly from more gate width in the same area."
    % (1e3 * area[1], 1e3 * per_um[1]),
    4, (14, 6.6), 0.42)
panels = (
    ("(a) Subthreshold swing", "Lower is better. Drain at 0.7 V", "mV per decade",
     fin["SS"], sheet["SS"], 80),
    ("(b) DIBL", "Lower is better", "mV/V", fin["DIBL"], sheet["DIBL"], 50),
    ("(c) On-current, same area", "Higher is better", "\u00b5A",
     1e6 * area[2], 1e6 * area[3], 210),
    ("(d) On-current per width", "Higher is better", "\u00b5A/\u00b5m",
     1e6 * per_um[2], 1e6 * per_um[3], 920),
)
for ax, (title, note, unit, fin_value, sheet_value, top) in zip(axes, panels):
    ax.bar([0, 1], [fin_value, sheet_value], width=0.5, color=[ORANGE, BLUE])
    for x, value in enumerate((fin_value, sheet_value)):
        ax.text(x, value + 0.015 * top, "%.1f" % value, ha="center", va="bottom",
                fontweight="bold")
    ax.set_xlim(-0.55, 1.55)
    ax.set_ylim(0, top)
    ax.set_ylabel(unit)
    ax.set_xticks([0, 1], ["FinFET", "Nanosheet"])
    ax.tick_params(axis="x", length=0, labelcolor=INK)
    ax.grid(axis="x", visible=False)
    change = 100 * (sheet_value / fin_value - 1)
    ax.text(0.5, -0.17, "Nanosheet: %+.1f%%" % change, transform=ax.transAxes, ha="center",
            color=GREY)
    heading(ax, title, note)
axes[0].axhline(60, color=GREY, linestyle="--", linewidth=1.1)
axes[0].text(0.5, 58.5, "60:\nideal", ha="center", va="top", fontsize=9, color=GREY)
save(fig, "3_key_numbers.png")
