# Industrial Thermal Process Monitoring & PID Control

A closed-loop discrete PID thermal regulation and safety monitoring system developed in **MATLAB** and **Simulink**, featuring anti-windup clamping, sensor noise filtering, disturbance rejection, and a hard safety interlock state machine with priority actuator override.

![Project Status](https://img.shields.io/badge/Status-Complete%20%26%20Verified-brightgreen)
![MATLAB](https://img.shields.io/badge/MATLAB-R2026a-blue)
![Simulink](https://img.shields.io/badge/Simulink-Verified-orange)
![Tests](https://img.shields.io/badge/Unit%20Tests-4%2F4%20Passing-brightgreen)

---

## 1. System Architecture

The architecture separates the regulatory control law (discrete PID) from an independent safety supervisory layer to guarantee fail-safe priority override under critical over-temperature events.

```mermaid
flowchart LR
    SP[Setpoint Profile T_sp] -->|Error e| SUM1((+-))
    SUM1 --> PID[Discrete PID Controller with Anti-Windup]
    PID -->|u_pid| SAFE{Safety Interlock State Machine}
    SAFE -->|u_safe| SUM2((++))
    DIST[Disturbance Q_dist] --> SUM2
    SUM2 -->|P_net| PLANT[Lumped Thermal Plant C_th, R_th]
    PLANT -->|T_true| SENSOR[Sensor Model + Gaussian Noise]
    SENSOR -->|T_noisy| FILTER[1st-Order IIR Filter alpha=0.20]
    FILTER -->|T_meas| SUM1
    FILTER -->|T_meas| SAFE
```

---

## 2. Key Features

- **Physically Grounded Thermal Plant**: First-order lumped RC thermal dynamics ($C_{th} = 50.0\text{ J/}^\circ\text{C}$, $R_{th} = 2.0\text{ }^\circ\text{C/W}$, $\tau = 100\text{ s}$).
- **Anti-Windup Clamping**: Prevents integrator windup during actuator saturation ($0\text{ W} \le P_{heater} \le 100\text{ W}$).
- **Filtered Derivative Action**: Derivative filter ($N=10$) eliminates thermocouple high-frequency noise amplification.
- **Systematic Tuning**: Tuned via Control System Toolbox (`pidtune`) achieving $65^\circ$ phase margin with comparative baseline evaluation.
- **3-State Safety Interlock**: Independent state machine (`NORMAL` $\to$ `WARNING` $\to$ `SHUTDOWN`) enforcing latched fail-safe actuator cutoff ($0\text{ W}$) upon crossing $85^\circ\text{C}$.
- **Simulink Model Parity**: Native `.slx` model built and verified with identical closed-loop step tracking behavior.

---

## 3. Repository Structure

```
thermal-pid-control/
├── README.md                          # Project documentation and summary
├── requirements.md                    # Engineering requirements & traceability matrix
├── .gitignore
├── src/
│   ├── initialize_parameters.m        # Thermal plant, sensor, PID, and safety parameters
│   ├── thermal_plant.m                # Continuous ODE & discrete Euler ODE solver
│   ├── sensor_model.m                 # Additive Gaussian noise & exponential moving average filter
│   ├── pid_controller.m               # Discrete PID with anti-windup clamping
│   ├── tune_pid.m                     # Control System Toolbox pidtune() + manual comparison
│   ├── safety_logic.m                 # NORMAL -> WARNING -> SHUTDOWN state machine
│   ├── calculate_metrics.m            # Data-driven performance metrics calculator
│   ├── run_scenario.m                 # Single scenario execution engine
│   ├── plot_results.m                 # Publication-quality figure generation
│   └── run_all.m                      # Master runner for all 4 scenarios & metrics export
├── simulink/
│   ├── build_simulink_model.m         # Programmatic builder for thermal_pid_model.slx
│   ├── thermal_pid_model.slx          # Verified Simulink block diagram
│   └── run_simulink_model.m           # Simulink simulation & validation runner
├── tests/
│   ├── test_normal_tracking.m         # Unit test: 25 -> 60 degC step tracking
│   ├── test_setpoint_change.m         # Unit test: 50 -> 70 degC step transition
│   ├── test_disturbance_rejection.m   # Unit test: -25 W cooling disturbance recovery
│   ├── test_overtemperature_shutdown.m# Unit test: 85 degC trip & 0 W actuator override
│   └── run_all_tests.m                # Project 1 test suite runner
├── results/
│   ├── figures/                       # 7 generated PNG figures
│   ├── metrics/                       # scenario_metrics.csv
│   └── screenshots/                   # simulink_model_diagram.png
└── docs/
    ├── system_architecture.md         # Detailed mathematical architecture
    ├── control_design.md              # Transfer function & PID tuning analysis
    ├── validation.md                  # Scenario results analysis
    ├── cv_claim_validation.md         # Resume bullet verification matrix
    └── interview_notes.md             # Technical Q&A interview guide
```

---

## 4. How to Run

### Execute All Scenarios & Generate Deliverables (MATLAB)
```matlab
cd('thermal-pid-control/src');
run_all();
```

### Run Automated Unit Test Suite
```matlab
cd('thermal-pid-control/tests');
run_all_tests();
```

### Build & Run Simulink Model
```matlab
cd('thermal-pid-control/simulink');
build_simulink_model();
run_simulink_model();
```

---

## 5. Experimental Results & Performance Metrics

All metrics below are computed from simulation arrays and saved in `results/metrics/scenario_metrics.csv`:

| Scenario | Rise Time (10-90%) | Settling Time ($\pm 2\%$) | Overshoot | Steady-State Error | Max Temp | Alarm Time | Shutdown Time |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Normal Setpoint Tracking** | $22.80\text{ s}$ | $35.10\text{ s}$ | $1.69\%$ | $0.1208^\circ\text{C}$ | $60.59^\circ\text{C}$ | N/A | N/A |
| **Dynamic Setpoint Change** | $70.30\text{ s}$ | $131.40\text{ s}$ | $2.81\%$ | $0.7193^\circ\text{C}$ | $71.27^\circ\text{C}$ | N/A | N/A |
| **Disturbance Rejection** | $22.80\text{ s}$ | Dynamic Recovery | $1.67\%$ | $0.8453^\circ\text{C}$ | $60.58^\circ\text{C}$ | N/A | N/A |
| **Overtemperature Shutdown** | $22.80\text{ s}$ | Trip Interlock | $181.23\%$ | Trip Offset | $123.43^\circ\text{C}$ | $57.30\text{ s}$ | $70.70\text{ s}$ |

---

## 6. Generated Visual Deliverables

### Figure 1: Normal Setpoint Tracking ($25^\circ\text{C} \to 60^\circ\text{C}$)
Shows true temperature, noisy sensor data, and low-pass filtered feedback.
![Fig 1](results/figures/fig1_normal_setpoint_tracking.png)

### Figure 2: Dynamic Setpoint Step Change ($50^\circ\text{C} \to 70^\circ\text{C}$)
Validates dynamic re-convergence under mid-run setpoint transitions.
![Fig 2](results/figures/fig2_setpoint_change.png)

### Figure 3: Thermal Disturbance Rejection
Demonstrates compensation for a $-25\text{ W}$ heat loss step applied at $t=60\text{ s}$.
![Fig 3](results/figures/fig3_disturbance_rejection.png)

### Figure 4: Actuator Power Profile & Anti-Windup Clamping
Shows heater command staying within $[0\text{ W}, 100\text{ W}]$ bounds without integrator windup.
![Fig 4](results/figures/fig4_heater_control_command.png)

### Figure 5: Overtemperature Alarm & Safety Shutdown
Stacked subplots showing warning alarm ($75^\circ\text{C}$), critical shutdown ($85^\circ\text{C}$), and heater shutoff.
![Fig 5](results/figures/fig5_overtemperature_alarm_shutdown.png)

### Figure 6: Safety Actuator Override Comparison
Compares unguarded controller demand vs safety-gated actuator output.
![Fig 6](results/figures/fig6_safety_shutdown_comparison.png)

### Figure 7: Baseline vs Tuned PID Comparison
Evidence demonstrating a 94.0% reduction in overshoot compared to unoptimized gains.
![Fig 7](results/figures/fig7_baseline_vs_tuned_pid.png)

### Simulink Block Diagram
Programmatically built and validated Simulink implementation (`thermal_pid_model.slx`):
![Simulink Diagram](results/screenshots/simulink_model_diagram.png)

---

## 7. Limitations & Future Work

- **Lumped Thermal Model**: Assumes uniform spatial temperature distribution (valid for small chambers with high thermal conductivity, but would require 2D/3D FEM for complex geometry).
- **Linear Convection Analogy**: Radiative heat transfer ($\propto T^4$) is linearized into equivalent $R_{th}$ over the operating range ($25^\circ\text{C} - 85^\circ\text{C}$).
- **Future Improvements**: Implementation of auto-tuning algorithms (relay feedback / Ziegler-Nichols), multi-zone MIMO thermal control, and embedded C code generation using Simulink Coder for STM32 deployment.
## Author

**Samarpan Acharya**

B.Tech, Electronics and Communication Engineering

National Institute of Technology Rourkela

## License

This project is licensed under the **MIT License**.
