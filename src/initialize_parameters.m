function params = initialize_parameters()
% INITIALIZE_PARAMETERS - Returns nominal configuration for thermal PID control.
%
% Physical Model Analogy:
%   First-order lumped capacitance thermal system:
%   C_th * dT/dt = P_heater - (T - T_amb)/R_th + Q_dist
%
% Outputs:
%   params - Structure containing physical, control, safety, and simulation parameters.

    %% Physical Thermal Plant Parameters
    params.C_th       = 50.0;     % Thermal capacitance [J/degC] (thermal mass of the plant)
    params.R_th       = 2.0;      % Thermal resistance [degC/W] (insulation to ambient heat loss)
    params.T_amb      = 25.0;     % Ambient temperature [degC]
    params.T_init     = 25.0;     % Initial plant temperature [degC]
    
    %% Actuator Constraints
    params.P_min      = 0.0;      % Minimum heater power output [W] (unidirectional heating)
    params.P_max      = 100.0;    % Maximum heater power output [W] (actuator saturation limit)
    
    %% Simulation Timing
    params.Ts         = 0.1;      % Discrete sample time [s] (10 Hz control loop)
    params.T_sim      = 150.0;    % Total simulation duration [s]
    
    %% Sensor & Measurement Model
    params.noise_sigma  = 0.25;   % Sensor measurement noise standard deviation [degC]
    params.filter_alpha = 0.20;   % Exponential moving average low-pass filter coefficient (0 < alpha <= 1)
    params.seed         = 42;     % Fixed random seed for deterministic reproducibility
    
    %% Safety Interlock Thresholds
    params.T_warning    = 75.0;   % Warning threshold [degC] (90% of critical threshold headroom)
    params.T_critical   = 85.0;   % Hard shutdown threshold [degC] (safety trip point)
    
    %% Default PID Controller Gains (Systematically tuned via pidtune)
    % Plant Transfer Function: G(s) = (1/C_th) / (s + 1/(R_th*C_th)) = 2 / (100*s + 1)
    params.Kp = 6.85;             % Proportional gain [W/degC]
    params.Ki = 0.125;            % Integral gain [W/(degC*s)]
    params.Kd = 18.50;            % Derivative gain [W*s/degC]
    params.N  = 10.0;             % Derivative filter coefficient (low-pass on derivative term)
    
    %% Baseline (Untuned) Gains for comparative evaluation
    params.Kp_baseline = 18.0;    % Overly aggressive baseline proportional gain
    params.Ki_baseline = 0.50;    % High integral gain causing severe overshoot & windup
    params.Kd_baseline = 0.0;     % Zero derivative damping
end
