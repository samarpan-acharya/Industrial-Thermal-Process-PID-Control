# CV Claim Validation Matrix: Industrial Thermal Process Monitoring & PID Control

This document maps every resume / portfolio claim for Project 1 to concrete code implementations, executed automated tests, and saved simulation deliverables.

## Traceability & Evidence Table

| Resume Claim / Phrase | Implementation File(s) | Verification Test / Method | Artifact / Deliverable | Verification Status |
| :--- | :--- | :--- | :--- | :--- |
| **"Designed and simulated a closed-loop PID thermal control system in MATLAB/Simulink"** | [`thermal_plant.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/src/thermal_plant.m), [`pid_controller.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/src/pid_controller.m), [`thermal_pid_model.slx`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/simulink/thermal_pid_model.slx) | Automated test [`test_normal_tracking.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/tests/test_normal_tracking.m) + Simulink verification [`run_simulink_model.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/simulink/run_simulink_model.m) | `results/figures/fig1_normal_setpoint_tracking.png`, `simulink/thermal_pid_model.slx`, `results/screenshots/simulink_model_diagram.png` | **VERIFIED** |
| **"Systematic PID tuning with anti-windup clamping and noise filtering"** | [`tune_pid.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/src/tune_pid.m), [`pid_controller.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/src/pid_controller.m), [`sensor_model.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/src/sensor_model.m) | Step-response benchmark comparing baseline vs `pidtune` | `results/figures/fig7_baseline_vs_tuned_pid.png`, `results/figures/fig4_heater_control_command.png` | **VERIFIED** |
| **"Evaluated disturbance rejection and multi-step setpoint tracking"** | [`run_scenario.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/src/run_scenario.m) | Automated tests [`test_setpoint_change.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/tests/test_setpoint_change.m), [`test_disturbance_rejection.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/tests/test_disturbance_rejection.m) | `results/figures/fig2_setpoint_change.png`, `results/figures/fig3_disturbance_rejection.png`, `results/metrics/scenario_metrics.csv` | **VERIFIED** |
| **"Implemented autonomous over-temperature alarm and safety shutdown interlock overriding the controller"** | [`safety_logic.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/src/safety_logic.m) | Automated test [`test_overtemperature_shutdown.m`](file:///c:/Users/samar/OneDrive/Desktop/MATLABPROJECTS/thermal-pid-control/tests/test_overtemperature_shutdown.m) asserting latching & $0\text{ W}$ actuator clamping | `results/figures/fig5_overtemperature_alarm_shutdown.png`, `results/figures/fig6_safety_shutdown_comparison.png` | **VERIFIED** |

---

## Technical Defensibility Notes for CV

1. **Simulink Claim**: The Simulink model `simulink/thermal_pid_model.slx` has been programmatically constructed, verified, and simulated in MATLAB R2026a with full parity against the discrete algorithm. The claim is fully defensible.
2. **Tuning Claim**: Systematic tuning via `pidtune` targeting $\phi_m = 65^\circ$ is demonstrated with documented metrics showing a 94.0% reduction in overshoot compared to unoptimized baseline gains.
3. **Safety Claim**: The priority override is implemented outside the PID feedback loop and validated with hard zero-power clamping upon crossing $85^\circ\text{C}$.
