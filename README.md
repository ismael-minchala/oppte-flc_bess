# OPPTE-FLC / BESS Inertial Control — Simulation Code

> **MATLAB/Simulink code to reproduce the results of:**
>
> B. Loza and L. I. Minchala, "Impact of inertial control on battery energy storage requirements in wind-integrated power systems," *IEEE Latin America Transactions*, 2026. (accepted for publication)

---

## Overview

This repository contains the MATLAB scripts and Simulink models used in the paper. The study compares three inertial control strategies for a DFIG wind turbine coordinated with a Battery Energy Storage System (BESS) under SOC-feedback control:

| Strategy | BESS power | Description |
|---|---|---|
| **OPPTE/BESS** | 230 kW | Extended Optimized Power Point Tracking |
| **TLIC/BESS** | 230 kW | Torque-Limit Inertial Control |
| **OPPTE-FLC/BESS** | 120 kW | OPPTE enhanced with Fuzzy Logic Controller |

Key finding: OPPTE-FLC increases peak active power injection by ~4.35 %, improves frequency nadir by 0.112 %, and reduces the required BESS power rating by ~50 % compared to the conventional approach.

---

## Repository Structure

```
.
├── README.md
├── BESS_sizing_Probst.m            # Analytical BESS sizing (Probst 2025 method)
├── SOC_FB_WindPowerSCRIPT.m        # SOC-FB controller parameter calculator
├── SOC_FB_WindPower.slx            # Base Simulink model (SOC-FB tuning)
├── Power_system_OPPTE_WP_BESS.slx  # Full system — OPPTE + wind farm + BESS
├── Power_system_TLIC_WP_BESS.slx   # Full system — TLIC  + wind farm + BESS
└── Power_system_OPPTE_FLC_WP_BESS.slx  # Full system — OPPTE-FLC + wind farm + BESS
```

---

## Requirements

| Software | Version |
|---|---|
| MATLAB | 2024b or later |
| Simulink | 2024b or later |
| Simscape Electrical | required (power system components) |
| Control System Toolbox | required |
| Fuzzy Logic Toolbox | required (OPPTE-FLC model only) |

> **Note:** The `.slx` models were created in MATLAB/Simulink 2024b. Opening them in an earlier version may produce warnings or require block library updates.

---

## Reproducing the Simulation Results (Figures 9–12, Table III)

Each Simulink model corresponds to one of the three inertial control scenarios. The simulation runs a 200-second wind regime with three load-step contingency events at t = 50 s (+20 %), t = 100 s (+15 %), and t = 150 s (+10 %) of the nominal load.

### Step 1 — Compute the SOC-FB controller parameters

Run `SOC_FB_WindPowerSCRIPT.m` to calculate the controller gains (T, A, B, alpha, Offset) before opening any Simulink model.

1. Open MATLAB and navigate to this folder.
2. Uncomment the `load()` block that matches the scenario you want to simulate:

```matlab
% For OPPTE-FLC:
load("Datos_FLC.mat")
Pt = P_FLC * 2.4e3;
time = time_FLC;

% For OPPTE:
load("Datos_OPPTE.mat")
Pt = P_OPPTE * 2.4e3;
time = time_OPPTE;

% For TLIC:
load("Datos_TLIC_BESS_240kW.mat");
Pt = P_activa_TLIC_240kW * 2.4e3;
time = time_TLIC_240kW;
```

3. Run the script. The workspace will contain the variables `T`, `A`, `B`, `alpha`, `M`, `Offset`, and the lookup-table vectors `Pt` and `time`.

> **Important:** The `.mat` data files (`Datos_FLC.mat`, `Datos_OPPTE.mat`, `Datos_TLIC_BESS_240kW.mat`) contain the active power profiles of each wind turbine control strategy, used to calibrate the SOC-FB filter. These are loaded into the Simulink model workspace via the `From Workspace` block.

### Step 2 — Run a Simulink model

Open the model corresponding to the desired scenario and click **Run**:

| Scenario | Model file |
|---|---|
| OPPTE + BESS (230 kW) | `Power_system_OPPTE_WP_BESS.slx` |
| TLIC + BESS (230 kW) | `Power_system_TLIC_WP_BESS.slx` |
| OPPTE-FLC + BESS (120 kW) | `Power_system_OPPTE_FLC_WP_BESS.slx` |

Each model outputs:
- Active power injected to the grid [kW]
- Grid frequency [Hz]
- ROCOF [pu/s]
- BESS SOC [%]
- BESS output power [kW]

### Step 3 — Run all three scenarios back-to-back

Repeat Steps 1–2 for each scenario to reproduce the full comparison shown in Table III and Figures 9–12 of the paper.

---

## Reproducing the Analytical BESS Sizing (Figure 6, Table II)

Run `BESS_sizing_Probst.m` as a standalone script (no additional data files required):

```matlab
run('BESS_sizing_Probst.m')
```

The script implements the first-principles probabilistic sizing method from:

> O. Probst, "Sizing of energy storage systems from first principles," *Journal of Renewable and Sustainable Energy*, vol. 17, no. 1, pp. 014102, 2025. DOI: [10.1063/5.0231955](https://doi.org/10.1063/5.0231955)

**Expected console output:**

```
=== PARAMETROS DEL SISTEMA ===
Parque eolico C_WF   : 2400 kW
Escala beta^-1       : 120 kW (5% de C_WF)
Nivel de confianza p : 0.99
Paso de tiempo Dt    : 0.0167 h (1 min)

=== CASO 1: OPPTE/BESS ===
Limite de rampa a            : 240.0 kW (10% C_WF)
Potencia nominal BESS (Pp)   : 229.4 kW
Capacidad de energia (Ep1)   : 592.73 kWh
Duracion de almacenamiento   : 155.17 min

=== CASO 2: OPPTE-FLC/BESS ===
Potencia BESS objetivo (Pp)  : 120.0 kW
Limite de rampa efectivo a   : 350.4 kW (14.6% C_WF)
Capacidad de energia (Ep1)   : 568.06 kWh
Duracion de almacenamiento   : 284.03 min

Reduccion potencia BESS: 47.7%
```

The script also generates a two-panel figure (`FigDim`) showing P_p and E_p^(1) as functions of the ramp limit (reproducing Figure 6 of the paper).

---

## Power System Parameters

| Parameter | Value |
|---|---|
| Wind farm capacity (C_WF) | 2400 kW (3 × 800 kW DFIG turbines) |
| Synchronous generation | 1950 kW |
| Nominal load | 2000 kW |
| BESS capacity — OPPTE/TLIC | 230 kW |
| BESS capacity — OPPTE-FLC | 120 kW |
| BESS energy — OPPTE/TLIC | 230 kWh |
| SOC offset margin (M) | 0.1 |
| Simulation duration | 200 s |
| Wind data source | [10] in the paper |

---

## Citation

If you use this code in your work, please cite:

```bibtex
@article{loza2026impact,
  author  = {Loza, Brian and Minchala, Luis I.},
  title   = {Impact of inertial control on battery energy storage requirements
             in wind-integrated power systems},
  journal = {IEEE Latin America Transactions},
  year    = {2026},
  note    = {Accepted for publication}
}
```

---

## Authors

**Brian Loza** — Ph.D. student, Universidad de Cuenca, Ecuador  
**Luis I. Minchala** — Supervisor, Universidad de Cuenca, Ecuador  
Contact: ismael.minchala@ucuenca.edu.ec

---

## License

This code is released for academic reproducibility purposes. If you adapt or extend it, please acknowledge the original paper.
