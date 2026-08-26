# System Architecture: Industrial Thermal Process Monitoring & PID Control

## 1. High-Level Architecture Overview

The system architecture implements an industrial feedback control loop coupled with an independent safety supervisory layer. The design isolates the regulatory control law (PID) from the hardware safety interlock to ensure safety priority override under critical conditions.

```mermaid
flowchart LR
    SP[Setpoint Profile T_sp] -->|Error e| SUM1((+-))
    SUM1 --> PID[Discrete PID Controller with Anti-Windup]
    PID -->|u_pid| SAFE{Safety Interlock State Machine}
    SAFE -->|u_safe| SUM2((++))
    DIST[Disturbance Q_dist] --> SUM2
    SUM2 -->|P_net| PLANT[Lumped Thermal Plant C_th, R_th]
    PLANT -->|T_true| SENSOR[Sensor Model + Gaussian Noise]
    SENSOR -->|T_noisy| FILTER[1st Order IIR Filter alpha=0.20]
    FILTER -->|T_meas| SUM1
    FILTER -->|T_meas| SAFE
```

---

## 2. Mathematical Plant Formulation

The thermal chamber is modeled using the lumped first-order thermal network analogy:
$$C_{th} \frac{dT(t)}{dt} = P_{heater}(t) - \frac{T(t) - T_{amb}}{R_{th}} + Q_{dist}(t)$$

### Physical Parameter Definitions

| Parameter | Symbol | Nominal Value | Unit | Physical Justification |
| :--- | :--- | :--- | :--- | :--- |
| **Thermal Capacitance** | $C_{th}$ | $50.0$ | $\text{J}/^\circ\text{C}$ | Represents thermal mass (heat capacity) of the plant material. |
| **Thermal Resistance** | $R_{th}$ | $2.0$ | $^\circ\text{C}/\text{W}$ | Models boundary insulation and heat dissipation to ambient. |
| **Ambient Temperature** | $T_{amb}$ | $25.0$ | $^\circ\text{C}$ | Standard industrial room ambient baseline. |
| **Initial Temperature** | $T_{init}$ | $25.0$ | $^\circ\text{C}$ | Thermal plant starting at thermal equilibrium with ambient. |
| **Max Heater Power** | $P_{max}$ | $100.0$ | $\text{W}$ | Maximum electrical power capacity of heating element. |
| **Min Heater Power** | $P_{min}$ | $0.0$ | $\text{W}$ | Unidirectional heating actuator (cannot actively cool). |
| **Loop Sample Time** | $T_s$ | $0.1$ | $\text{s}$ | 10 Hz discrete update period, standard for thermal loops. |

---

## 3. Safety State Machine Architecture

The safety layer runs concurrently with the control loop and evaluates temperature against two threshold tiers:

```mermaid
stateDiagram-v2
    [*] --> STATE_NORMAL
    STATE_NORMAL --> STATE_WARNING: T >= 75°C
    STATE_WARNING --> STATE_NORMAL: T < 75°C
    STATE_WARNING --> STATE_SHUTDOWN: T >= 85°C
    STATE_NORMAL --> STATE_SHUTDOWN: T >= 85°C
    STATE_SHUTDOWN --> STATE_SHUTDOWN: Latched (u_safe = 0W)
    STATE_SHUTDOWN --> STATE_NORMAL: Explicit Reset Command
```

- **NORMAL State (0)**: $T < 75^\circ\text{C}$. Actuator receives $u_{safe} = u_{pid}$. Alarm flag = `false`, Shutdown flag = `false`.
- **WARNING State (1)**: $75^\circ\text{C} \le T < 85^\circ\text{C}$. Actuator receives $u_{safe} = u_{pid}$. Alarm flag = `true`, Shutdown flag = `false`.
- **SHUTDOWN State (2)**: $T \ge 85^\circ\text{C}$. Priority override forces $u_{safe} = 0.0\text{ W}$. Alarm flag = `true`, Shutdown flag = `true`. State latches permanently until external reset.
