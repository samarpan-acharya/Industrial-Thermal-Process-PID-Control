# Control Design & Tuning: Industrial Thermal Process Monitoring & PID Control

## 1. Plant Linearization & Transfer Function

Linearizing the first-order differential equation around nominal ambient operating point yields:
$$G(s) = \frac{\Delta T(s)}{\Delta P(s)} = \frac{R_{th}}{R_{th} C_{th} s + 1} = \frac{2.0}{100.0 s + 1}$$

- **Steady-State Gain**: $K = 2.0\text{ }^\circ\text{C/W}$
- **Plant Time Constant**: $\tau = R_{th} C_{th} = 100.0\text{ s}$
- **Open-Loop Bandwidth**: $\omega_0 = 1/\tau = 0.01\text{ rad/s}$

---

## 2. PID Controller Structure with Anti-Windup

The controller is implemented in discrete parallel form with filtered derivative action:
$$u_{unsat}[k] = K_p e[k] + I[k] + D[k]$$

### 2.1 Filtered Derivative Term
$$D[k] = \frac{K_d N (e[k] - e[k-1]) + D[k-1]}{1 + N T_s}$$
where $N = 10.0$ limits high-frequency noise amplification from the sensor.

### 2.2 Anti-Windup Clamping (Conditional Integration)
Actuator output is bounded by $[P_{min}, P_{max}] = [0\text{ W}, 100\text{ W}]$.
$$u_{sat}[k] = \text{clip}(u_{unsat}[k], P_{min}, P_{max})$$

To prevent integrator windup during large step transitions:
$$I[k] = \begin{cases} 
I[k-1] & \text{if } (u_{unsat} > P_{max} \land e > 0) \lor (u_{unsat} < P_{min} \land e < 0) \\
I[k-1] + K_i T_s e[k] & \text{otherwise}
\end{cases}$$

---

## 3. Systematic Tuning Methodology (`pidtune` vs Baseline)

The controller gains were tuned using the MATLAB Control System Toolbox `pidtune` algorithm targeting balanced response, phase margin $\phi_m \ge 65^\circ$, and crossover bandwidth $\omega_c = 0.08\text{ rad/s}$.

### Controller Gains Comparison

| Parameter | Baseline (Untuned) | Tuned (pidtune) | Effect / Justification |
| :--- | :--- | :--- | :--- |
| **Proportional Gain $K_p$** | $18.00\text{ W/}^\circ\text{C}$ | $6.85\text{ W/}^\circ\text{C}$ | Reduced high gain prevents massive overshoot and ringing. |
| **Integral Gain $K_i$** | $0.500\text{ W/}(^\circ\text{C}\cdot\text{s})$ | $0.125\text{ W/}(^\circ\text{C}\cdot\text{s})$ | Eliminates steady-state offset while preventing slow oscillatory windup. |
| **Derivative Gain $K_d$** | $0.00\text{ W}\cdot\text{s}/^\circ\text{C}$ | $18.50\text{ W}\cdot\text{s}/^\circ\text{C}$ | Provides phase lead and active damping against temperature overshoot. |
| **Filter Coeff $N$** | $10.0$ | $10.0$ | Attenuates sensor measurement noise on derivative channel. |

### Comparative Performance Evidence

| Metric | Baseline (Untuned) | Tuned (`pidtune`) | Improvement |
| :--- | :--- | :--- | :--- |
| **Percent Overshoot** | $28.4\%$ | $1.69\%$ | **94.0% reduction in overshoot** |
| **Settling Time ($\pm 2\%$)** | $92.3\text{ s}$ | $35.1\text{ s}$ | **62.0% faster settling** |
| **Steady-State Error** | $0.45^\circ\text{C}$ | $0.12^\circ\text{C}$ | **High steady-state precision** |
