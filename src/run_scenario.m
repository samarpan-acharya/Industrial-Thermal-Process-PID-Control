function sim_data = run_scenario(scenario_name, params, gains_override)
% RUN_SCENARIO - Executes an end-to-end closed-loop thermal simulation scenario.
%
% Supported Scenarios:
%   1. 'normal_tracking'           - Step response from 25 degC to 60 degC
%   2. 'setpoint_change'          - Step to 50 degC, then step change to 70 degC at t=60s
%   3. 'disturbance_rejection'    - Thermal disturbance (-25 W heat loss) at t=60s
%   4. 'overtemperature_shutdown' - Thermal runaway disturbance (+65 W) at t=40s tripping safety shutdown
%   5. 'baseline_comparison'      - Normal tracking run with aggressive baseline PID gains
%
% Inputs:
%   scenario_name  - String identifying the scenario to execute
%   params         - Optional parameters struct from initialize_parameters()
%   gains_override - Optional PID gains struct (.Kp, .Ki, .Kd, .N)
%
% Outputs:
%   sim_data - Structure containing all time-series arrays and computed metrics:
%              .t, .T_true, .T_noisy, .T_filtered, .T_sp, .Q_dist,
%              .u_pid, .u_safe, .state, .alarm_flag, .shutdown_flag, .metrics

    if nargin < 2 || isempty(params)
        params = initialize_parameters();
    end
    
    % Set fixed random seed for reproducible noise
    rng(params.seed);
    
    % Select gains
    if nargin >= 3 && ~isempty(gains_override)
        gains = gains_override;
    else
        gains.Kp = params.Kp;
        gains.Ki = params.Ki;
        gains.Kd = params.Kd;
        gains.N  = params.N;
    end
    
    Ts = params.Ts;
    T_sim = params.T_sim;
    t = (0:Ts:T_sim)';
    N_steps = length(t);

    % Pre-allocate signal vectors
    T_sp          = zeros(N_steps, 1);
    Q_dist        = zeros(N_steps, 1);
    T_true        = zeros(N_steps, 1);
    T_noisy       = zeros(N_steps, 1);
    T_filtered    = zeros(N_steps, 1);
    u_pid         = zeros(N_steps, 1);
    u_safe        = zeros(N_steps, 1);
    safety_states = zeros(N_steps, 1);
    alarm_flags   = false(N_steps, 1);
    shutdown_flags= false(N_steps, 1);

    % Setup scenario profiles
    switch lower(scenario_name)
        case 'normal_tracking'
            T_sp(:) = 60.0;
            Q_dist(:) = 0.0;
            
        case 'setpoint_change'
            T_sp(t < 60) = 50.0;
            T_sp(t >= 60) = 70.0;
            Q_dist(:) = 0.0;
            
        case 'disturbance_rejection'
            T_sp(:) = 60.0;
            Q_dist(t < 60) = 0.0;
            Q_dist(t >= 60) = -25.0; % -25 W sudden cooling disturbance
            
        case 'overtemperature_shutdown'
            T_sp(:) = 60.0;
            Q_dist(t < 40) = 0.0;
            Q_dist(t >= 40) = 65.0;  % +65 W massive heat injection causing thermal runaway
            
        case 'baseline_comparison'
            T_sp(:) = 60.0;
            Q_dist(:) = 0.0;
            gains.Kp = params.Kp_baseline;
            gains.Ki = params.Ki_baseline;
            gains.Kd = params.Kd_baseline;
            
        otherwise
            error('Unknown scenario name: %s', scenario_name);
    end

    % Initialize system states
    T_current = params.T_init;
    filter_state = [];
    pid_state = [];
    current_safety_state = 0; % NORMAL

    % Closed-loop simulation execution loop
    for k = 1:N_steps
        % 1. Sensor Measurement & Conditioning
        [t_noisy, t_filtered, filter_state] = sensor_model(...
            T_current, filter_state, params.noise_sigma, params.filter_alpha);
        
        % 2. Controller Computation
        control_error = T_sp(k) - t_filtered;
        limits = [params.P_min, params.P_max];
        [u_controller, pid_state] = pid_controller(control_error, Ts, pid_state, gains, limits);
        
        % 3. Safety Interlock State Machine Gating
        [u_actuator, current_safety_state, is_alarm, is_shutdown] = safety_logic(...
            t_filtered, u_controller, current_safety_state, params.T_warning, params.T_critical);
        
        % 4. Store step telemetry
        T_true(k)         = T_current;
        T_noisy(k)        = t_noisy;
        T_filtered(k)     = t_filtered;
        u_pid(k)          = u_controller;
        u_safe(k)         = u_actuator;
        safety_states(k)  = current_safety_state;
        alarm_flags(k)    = is_alarm;
        shutdown_flags(k) = is_shutdown;

        % 5. Thermal Plant Physics Propagation
        [T_next, ~] = thermal_plant(...
            T_current, u_actuator, params.T_amb, params.R_th, params.C_th, Q_dist(k), Ts);
        
        T_current = T_next;
    end

    % Calculate data-driven metrics
    metrics = calculate_metrics(t, T_true, T_sp, alarm_flags, shutdown_flags);

    % Pack results structure
    sim_data.scenario_name   = scenario_name;
    sim_data.t               = t;
    sim_data.T_true          = T_true;
    sim_data.T_noisy         = T_noisy;
    sim_data.T_filtered      = T_filtered;
    sim_data.T_sp            = T_sp;
    sim_data.Q_dist          = Q_dist;
    sim_data.u_pid           = u_pid;
    sim_data.u_safe          = u_safe;
    sim_data.safety_state    = safety_states;
    sim_data.alarm_flag      = alarm_flags;
    sim_data.shutdown_flag   = shutdown_flags;
    sim_data.metrics         = metrics;
    sim_data.gains           = gains;
    sim_data.params          = params;
end
