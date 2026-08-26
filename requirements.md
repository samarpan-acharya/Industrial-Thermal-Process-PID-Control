# System Requirements: Industrial Thermal Process Monitoring & PID Control

## 1. Functional Requirements

### 1.1 Plant Modeling & Simulation
- **REQ-PLANT-01**: The system shall simulate a lumped first-order thermal process obeying the differential equation:
  $$C_{th} \frac{dT}{dt} = P_{heater}(t) - \frac{T(t) - T_{amb}}{R_{th}} + Q_{dist}(t)$$
- **REQ-PLANT-02**: The thermal capacitance $C_{th}$ shall be set to $50.0\text{ J/}^\circ\text{C}$ and thermal resistance $R_{th}$ to $2.0\text{ }^\circ\text{C/W}$, yielding an open-loop thermal time constant $\tau_{th} = 100.0\text{ s}$.
- **REQ-PLANT-03**: Ambient temperature $T_{amb}$ shall be $25.0^\circ\text{C}$ and initial temperature $T_{init} = 25.0^\circ\text{C}$.

### 1.2 Actuator & Saturation Constraints
- **REQ-ACT-01**: Actuator power output $P_{heater}$ shall be bounded to $[0.0\text{ W}, 100.0\text{ W}]$ to model unidirectional resistive heating.
- **REQ-ACT-02**: Saturated actuator commands shall be fed back to an anti-windup clamping algorithm to avoid integrator windup.

### 1.3 Controller Performance
- **REQ-CTRL-01**: The discrete PID controller shall operate at sample time $T_s = 0.1\text{ s}$ (10 Hz loop).
- **REQ-CTRL-02**: Closed-loop step tracking from $25.0^\circ\text{C} \to 60.0^\circ\text{C}$ shall achieve steady-state error $\le 0.5^\circ\text{C}$ and overshoot $\le 5\%$.
- **REQ-CTRL-03**: The controller shall attenuate external thermal disturbances (e.g. $-25\text{ W}$ load steps) and return within $\pm 1.5^\circ\text{C}$ of setpoint.

### 1.4 Sensor Noise & Filtering
- **REQ-SENS-01**: The sensor model shall inject zero-mean Gaussian noise with $\sigma = 0.25^\circ\text{C}$.
- **REQ-SENS-02**: An exponential moving average low-pass filter ($\alpha = 0.20$) shall attenuate high-frequency sensor noise.

### 1.5 Safety State Machine & Interlock Override
- **REQ-SAFE-01**: The safety system shall evaluate three discrete states:
  - `STATE_NORMAL` ($T < 75.0^\circ\text{C}$)
  - `STATE_WARNING` ($75.0^\circ\text{C} \le T < 85.0^\circ\text{C}$)
  - `STATE_SHUTDOWN` ($T \ge 85.0^\circ\text{C}$)
- **REQ-SAFE-02**: Upon entering `STATE_SHUTDOWN`, the safety interlock shall immediately force the heater command to $0.0\text{ W}$, completely overriding the PID controller demand.
- **REQ-SAFE-03**: The `STATE_SHUTDOWN` condition shall remain latched until an explicit system reset is commanded.

---

## 2. Verification & Traceability Matrix

| Requirement | Implementation Module | Verification Test Script | Status |
| :--- | :--- | :--- | :--- |
| **REQ-PLANT-01** | `src/thermal_plant.m` | `tests/test_normal_tracking.m` | VERIFIED |
| **REQ-ACT-01** | `src/pid_controller.m` | `tests/test_normal_tracking.m` | VERIFIED |
| **REQ-CTRL-02** | `src/pid_controller.m` | `tests/test_normal_tracking.m` | VERIFIED |
| **REQ-CTRL-03** | `src/pid_controller.m` | `tests/test_disturbance_rejection.m` | VERIFIED |
| **REQ-SENS-01** | `src/sensor_model.m` | `tests/test_normal_tracking.m` | VERIFIED |
| **REQ-SAFE-01** | `src/safety_logic.m` | `tests/test_overtemperature_shutdown.m` | VERIFIED |
| **REQ-SAFE-02** | `src/safety_logic.m` | `tests/test_overtemperature_shutdown.m` | VERIFIED |
| **REQ-SAFE-03** | `src/safety_logic.m` | `tests/test_overtemperature_shutdown.m` | VERIFIED |
