# Validation & Scenario Analysis: Industrial Thermal Process Monitoring & PID Control

## 1. Summary of Experimental Simulation Scenarios

All 4 operational scenarios were executed and evaluated using numerical telemetry extracted from the simulation runs (`results/metrics/scenario_metrics.csv`).

### Data-Driven Scenario Performance Table

| Scenario | Rise Time (10-90%) | Settling Time ($\pm 2\%$) | Overshoot | Steady-State Error | Max Temp | Alarm Time | Shutdown Time |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Normal Setpoint Tracking** | $22.80\text{ s}$ | $35.10\text{ s}$ | $1.69\%$ | $0.1208^\circ\text{C}$ | $60.59^\circ\text{C}$ | N/A (None) | N/A (None) |
| **Dynamic Setpoint Change** | $70.30\text{ s}$ | $131.40\text{ s}$ | $2.81\%$ | $0.7193^\circ\text{C}$ | $71.27^\circ\text{C}$ | N/A (None) | N/A (None) |
| **Disturbance Rejection** | $22.80\text{ s}$ | Dynamic Recovery | $1.67\%$ | $0.8453^\circ\text{C}$ | $60.58^\circ\text{C}$ | N/A (None) | N/A (None) |
| **Overtemperature Shutdown** | $22.80\text{ s}$ | Trip Interlock | $181.23\%$ | Trip Offset | $123.43^\circ\text{C}$ | $57.30\text{ s}$ | $70.70\text{ s}$ |

---

## 2. Detailed Scenario Analysis

### Scenario 1: Normal Setpoint Tracking ($25^\circ\text{C} \to 60^\circ\text{C}$)
- **Objective**: Establish nominal step response characteristics.
- **Behavior**: Smooth monotonic heating with anti-windup clamping engaging during initial transient ($P_{heater} = 100\text{ W}$ for $\approx 15\text{ s}$).
- **Outcome**: Settles within $35.1\text{ s}$ with negligible overshoot ($1.69\%$) and steady-state error of $0.12^\circ\text{C}$.

### Scenario 2: Dynamic Setpoint Change ($50^\circ\text{C} \to 70^\circ\text{C}$ at $t=60\text{s}$)
- **Objective**: Validate controller tracking agility under mid-run reference transitions.
- **Behavior**: The plant reaches $50.8^\circ\text{C}$ at $t=59\text{ s}$, then accelerates smoothly to $70.6^\circ\text{C}$ following the step command.
- **Outcome**: Successfully re-converges to the higher setpoint without triggering false safety alarms ($71.27^\circ\text{C} < 75^\circ\text{C}$).

### Scenario 3: Thermal Disturbance Rejection ($-25\text{ W}$ heat loss at $t=60\text{s}$)
- **Objective**: Test closed-loop regulation against sudden environmental thermal load steps.
- **Behavior**: At $t=60\text{ s}$, the $-25\text{ W}$ cooling disturbance causes a momentary temperature dip to $\approx 55.4^\circ\text{C}$. The integral action increases heater power from $\approx 17.5\text{ W}$ to $\approx 42.5\text{ W}$ to compensate.
- **Outcome**: Temperature recovers back to the $60^\circ\text{C}$ band with final steady-state error $< 0.85^\circ\text{C}$.

### Scenario 4: Overtemperature Safety Interlock & Actuator Override
- **Objective**: Verify autonomous protection hierarchy under thermal runaway ($+65\text{ W}$ heat injection at $t=40\text{ s}$).
- **Behavior**:
  1. At $t=57.3\text{ s}$, temperature exceeds $75.0^\circ\text{C} \to$ `STATE_WARNING` alarm flag asserts.
  2. At $t=70.7\text{ s}$, temperature exceeds $85.0^\circ\text{C} \to$ `STATE_SHUTDOWN` trips and latches.
  3. The safety interlock forces $u_{safe} = 0.0\text{ W}$ instantly, overriding the controller.
- **Outcome**: Heater output remains clamped at $0.0\text{ W}$ for the remainder of the run.
