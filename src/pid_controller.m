function [u_sat, state, u_unsat, p_term, i_term, d_term] = pid_controller(error, Ts, state, gains, limits)
% PID_CONTROLLER - Discrete-time parallel PID controller with anti-windup clamping and filtered derivative.
%
% Algorithm:
%   Proportional:  P[k] = Kp * e[k]
%   Integral:      I[k] = I[k-1] + Ki * Ts * e[k]  (with anti-windup clamping)
%   Derivative:    D[k] = (Kd * N * (e[k] - e[k-1]) + state.D_prev) / (1 + N * Ts)
%   Total Unsat:   u_unsat[k] = P[k] + I[k] + D[k]
%   Saturation:    u_sat[k] = min(max(u_unsat[k], P_min), P_max)
%
% Inputs:
%   error  - Current control error e[k] = Setpoint - Measured [degC]
%   Ts     - Controller sample time [s]
%   state  - Controller internal state structure:
%              .integral (accumulated integral state)
%              .prev_error (previous error e[k-1])
%              .prev_derivative (previous filtered derivative D[k-1])
%   gains  - Structure with fields:
%              .Kp, .Ki, .Kd, .N
%   limits - [P_min, P_max] saturation limits [W]
%
% Outputs:
%   u_sat   - Saturated control command applied to plant [W]
%   state   - Updated controller state structure for next iteration
%   u_unsat - Raw unconstrained control output [W]
%   p_term  - Proportional contribution [W]
%   i_term  - Integral contribution [W]
%   d_term  - Derivative contribution [W]

    if isempty(state)
        state.integral = 0.0;
        state.prev_error = error;
        state.prev_derivative = 0.0;
    end

    Kp = gains.Kp;
    Ki = gains.Ki;
    Kd = gains.Kd;
    N  = gains.N;
    
    P_min = limits(1);
    P_max = limits(2);

    % 1. Proportional Term
    p_term = Kp * error;

    % 2. Filtered Derivative Term (Tustin / backward difference with 1st-order filter)
    de = error - state.prev_error;
    d_term = (Kd * N * de + state.prev_derivative) / (1 + N * Ts);

    % 3. Tentative Integral Accumulation
    tentative_integral = state.integral + Ki * Ts * error;
    i_term = tentative_integral;

    % 4. Unconstrained Control Action
    u_unsat = p_term + i_term + d_term;

    % 5. Actuator Saturation Clamping
    u_sat = min(max(u_unsat, P_min), P_max);

    % 6. Anti-Windup Clamping Logic:
    % Only accumulate integral if not saturating in the same direction as error
    is_saturated_high = (u_unsat > P_max) && (error > 0);
    is_saturated_low  = (u_unsat < P_min) && (error < 0);
    
    if is_saturated_high || is_saturated_low
        % Freeze integral accumulation to prevent windup
        i_term = state.integral;
    else
        state.integral = tentative_integral;
    end

    % Update state variables
    state.prev_error = error;
    state.prev_derivative = d_term;
end
