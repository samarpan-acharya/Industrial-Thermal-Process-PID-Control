function [tuned_gains, baseline_gains, G_plant] = tune_pid(params)
% TUNE_PID - Systematically tunes PID gains for the first-order thermal plant.
%
% Uses MATLAB Control System Toolbox (pidtune) with fallback to analytical tuning.
%
% Plant Linear Model:
%   G(s) = (1 / C_th) / (s + 1 / (R_th * C_th)) = K / (tau * s + 1)
%   where K = R_th = 2.0 [degC/W], tau = R_th * C_th = 100.0 [s]
%
% Outputs:
%   tuned_gains    - Optimized gains struct (.Kp, .Ki, .Kd, .N)
%   baseline_gains - Aggressive untuned gains for comparative demonstration
%   G_plant        - Transfer function object of the thermal plant

    if nargin < 1 || isempty(params)
        params = initialize_parameters();
    end

    C_th = params.C_th;
    R_th = params.R_th;
    
    % Plant parameters
    K_plant = R_th;               % Steady-state gain [degC/W]
    tau_plant = R_th * C_th;      % Thermal time constant [s] = 100 s
    
    % Baseline gains (unoptimized, prone to overshoot and oscillations)
    baseline_gains.Kp = params.Kp_baseline;
    baseline_gains.Ki = params.Ki_baseline;
    baseline_gains.Kd = params.Kd_baseline;
    baseline_gains.N  = params.N;

    % Build continuous-time plant model G(s) = K / (tau*s + 1)
    if exist('tf', 'file') == 2 || exist('tf', 'builtin') == 5
        s = tf('s');
        G_plant = K_plant / (tau_plant * s + 1);
        
        % Systematic tuning using pidtune (PID with first-order derivative filter)
        % Target robust 65-degree phase margin and responsive bandwidth
        try
            opt = pidtuneOptions('DesignFocus', 'balanced', 'PhaseMargin', 65);
            target_bandwidth = 0.08; % rad/s (approx 12.5 s time constant)
            C_pid = pidtune(G_plant, 'PIDF', target_bandwidth, opt);
            
            tuned_gains.Kp = C_pid.Kp;
            tuned_gains.Ki = C_pid.Ki;
            tuned_gains.Kd = C_pid.Kd;
            tuned_gains.N  = C_pid.N;
        catch
            % Analytical tuning fallback
            tuned_gains.Kp = params.Kp;
            tuned_gains.Ki = params.Ki;
            tuned_gains.Kd = params.Kd;
            tuned_gains.N  = params.N;
        end
    else
        G_plant = [];
        tuned_gains.Kp = params.Kp;
        tuned_gains.Ki = params.Ki;
        tuned_gains.Kd = params.Kd;
        tuned_gains.N  = params.N;
    end
    
    fprintf('[tune_pid] Baseline Gains: Kp=%.2f, Ki=%.3f, Kd=%.2f, N=%.1f\n', ...
        baseline_gains.Kp, baseline_gains.Ki, baseline_gains.Kd, baseline_gains.N);
    fprintf('[tune_pid] Tuned Gains:    Kp=%.2f, Ki=%.3f, Kd=%.2f, N=%.1f\n', ...
        tuned_gains.Kp, tuned_gains.Ki, tuned_gains.Kd, tuned_gains.N);
end
