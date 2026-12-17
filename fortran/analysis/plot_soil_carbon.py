
from pathlib import Path

import pandas as pd
import matplotlib.pyplot as plt

# Define file paths
output_dir = Path("fortran/outputs")
input_file = output_dir / "soil_carbon.csv"

# Import simulation results
df = pd.read_csv(input_file)

# Create figure with two panels
fig, axes = plt.subplots(1, 2, figsize=(12, 5))

# Iterate over temperature scenarios
for temperature, group in df.groupby("temperature"):

    label = f"{temperature:g}°C"

    # Plot numerical carbon stocks
    axes[0].plot(
        group["time"],
        group["carbon_numerical"],
        label=label
    )

    # Overlay the analytical solution; matching colours identify scenarios.
    axes[0].plot(
        group["time"],
        group["carbon_analytical"],
        color=axes[0].lines[-1].get_color(),
        linestyle="--",
        linewidth=1.0
    )

    # Plot relative numerical error
    axes[1].plot(
        group["time"],
        group["relative_error"],
        label=label
    )

# Configure carbon stock panel
axes[0].set_title("Soil carbon dynamics")
axes[0].set_xlabel("Simulation time (years)")
axes[0].set_ylabel("Soil carbon stock (illustrative units)")
axes[0].legend(title="Temperature", loc="best")
axes[0].text(0.02, 0.02, "Solid: Euler; dashed: analytical",
             transform=axes[0].transAxes, fontsize=9)

# Configure numerical error panel
axes[1].set_title("Numerical accuracy")
axes[1].set_xlabel("Simulation time (years)")
axes[1].set_ylabel("Relative error (%)")

axes[1].axhline(
    y=0.1,
    linestyle="--",
    color="grey",
    label="Final-time tolerance"
)

axes[1].legend()

# Save figure
fig.tight_layout()

fig.savefig(
    output_dir / "soil_carbon_simulation.png",
    dpi=300,
    bbox_inches="tight"
)

plt.show()
