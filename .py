"""
File: plot_results.py

Author:      Sean S. Alimdjanov, B.Eng.

Created:     2026-12-02
Updated:     2026-12-06

Version:     v0.1.0

Brief:       Python script to plot results from the u* solver.

"""

from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np


def plot_reports(file_name: str) -> None:
    report = Path(file_name).read_text()
    faces, nodes = report.split("\nFace ", 1)[1].split("\nNode ", 1)

    _, x_u, velocity, mass_flow = np.loadtxt(
        faces.splitlines(), skiprows=1, unpack=True
    )
    _, x_p, pressure = np.loadtxt(nodes.splitlines(), skiprows=1, unpack=True)

    fig, axes = plt.subplots(3, 1, sharex=True, figsize=(8, 7), layout="constrained")
    for ax, x, y, label in [
        (axes[0], x_p, pressure / 1e6, "Prescribed Pressure [MPa]"),
        (axes[1], x_u, velocity, "Velocity [m/s]"),
        (axes[2], x_u, mass_flow, "Mass flow [kg/s]"),
    ]:
        ax.plot(x, y, "-o")
        ax.set_ylabel(label)
        ax.yaxis.set_major_formatter("{x:.5f}")
        ax.grid(alpha=0.3)

    fig.suptitle(f"SAFER-TH u* Solver\n From file: {file_name}")
    axes[-1].set_xlabel("Axial Position [m]")
    plt.show()


if __name__ == "__main__":
    f_name = input("SAFER output file name: ")
    plot_reports(f_name)
