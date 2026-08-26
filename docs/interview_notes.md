# Engineering Interview Notes: Industrial Thermal Process Monitoring & PID Control

Detailed technical talking points prepared for systems, controls, and embedded engineering interviews.

---

### Q1: Why did you choose a first-order lumped thermal plant model?
> **Answer**: A first-order lumped thermal RC model ($C_{th} \frac{dT}{dt} = P_{in} - \frac{T - T_{amb}}{R_{th}}$) is the standard engineering formulation for well-mixed, spatially uniform thermal chambers where the internal Biot number ($\text{Bi} = \frac{h L}{k}$) is low ($\text{Bi} < 0.1$). It captures the dominant time-constant dynamics ($\tau = R_{th} C_{th} = 100\text{ s}$) with clear physical interpretability without requiring unnecessary high-order spatial partial differential equations.

### Q2: What do $R_{th}$ and $C_{th}$ represent physically?
> **Answer**: 
> - **$C_{th}$ ($50\text{ J/}^\circ\text{C}$)** represents the thermal capacitance (mass $\times$ specific heat capacity $m \cdot c_p$), which dictates how much thermal energy must be absorbed to raise the plant temperature by $1^\circ\text{C}$.
> - **$R_{th}$ ($2.0\text{ }^\circ\text{C/W}$)** represents the boundary thermal resistance (equivalent to $1 / (h \cdot A)$ for convection/conduction to ambient), dictating the rate of passive heat dissipation to ambient air.

### Q3: How did you select and tune the PID gains?
> **Answer**: I derived the open-loop linear transfer function $G(s) = \frac{2.0}{100.0s + 1}$ and utilized frequency-domain loop shaping via MATLAB's `pidtune` to synthesize a discrete PID controller with derivative filter ($N=10$). We targeted a crossover bandwidth $\omega_c = 0.08\text{ rad/s}$ and a robust phase margin $\phi_m = 65^\circ$. Compared to an aggressive baseline, this reduced step overshoot from $28.4\%$ down to $1.69\%$ and reduced settling time from $92.3\text{ s}$ to $35.1\text{ s}$.

### Q4: Why is anti-windup clamping necessary in this thermal system?
> **Answer**: In resistive thermal systems, the actuator is physically constrained between $0\text{ W}$ (off) and $100\text{ W}$ (maximum power). During large positive step demands, the actuator saturates at $100\text{ W}$. Without anti-windup clamping, the integrator continues accumulating positive error, creating a massive integral charge. When the plant finally reaches setpoint, the actuator cannot turn off until the integrator unwinds, causing severe temperature overshoots. Clamping halts integration whenever the actuator is saturated in the direction of the error.

### Q5: How is derivative kick and high-frequency noise handled?
> **Answer**: Pure derivative action $D(s) = K_d s$ amplifies high-frequency sensor noise ($d(\text{noise})/dt \to \infty$). We implemented a first-order derivative filter with filter coefficient $N=10$, transforming the derivative term to $D(s) = \frac{K_d N s}{s + N}$, which acts as a band-limited differentiator and rejects high-frequency thermocouple noise.

### Q6: How does the safety shutdown override the PID controller?
> **Answer**: Safety logic is architected as an **external priority supervisory layer** outside the PID feedback loop. The PID controller continuously calculates $u_{pid}(t)$, but the physical actuator command passes through the safety state machine ($u_{safe} = \text{SafetyLogic}(u_{pid}, T_{meas})$). When temperature crosses the critical limit ($85^\circ\text{C}$), the state transitions to `SHUTDOWN`, forces $u_{safe} = 0.0\text{ W}$ immediately, and latches. Even if the PID requests $100\text{ W}$, the safety gate enforces $0\text{ W}$.

### Q7: What happens after the alarm threshold ($75^\circ\text{C}$) is crossed?
> **Answer**: Crossing $75^\circ\text{C}$ transitions the system to `STATE_WARNING`. The system asserts the `alarm_flag` to notify supervisory SCADA/HMI operators while allowing the PID controller to retain closed-loop authority to self-correct. If temperature continues rising past $85^\circ\text{C}$, the hard `STATE_SHUTDOWN` trips and kills heater power permanently.
