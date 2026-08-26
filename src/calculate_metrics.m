function metrics = calculate_metrics(t, T_true, T_setpoint, alarm_flags, shutdown_flags)
% CALCULATE_METRICS - Computes honest, data-driven closed-loop performance metrics.
%
% Computes:
%   - Rise Time (10% to 90% of initial step transition)
%   - Settling Time (within +/- 2% error envelope of final setpoint)
%   - Percent Overshoot (%)
%   - Steady-State Error (SSE) [degC]
%   - Maximum Temperature reached [degC]
%   - Time to Alarm [s] (NaN if no alarm triggered)
%   - Time to Shutdown [s] (NaN if no shutdown triggered)

    T_init = T_true(1);
    T_final_sp = T_setpoint(end);
    step_amplitude = abs(T_final_sp - T_init);
    
    %% 1. Maximum Temperature
    metrics.max_temp = max(T_true);
    
    %% 2. Percent Overshoot
    if step_amplitude > 1e-3
        overshoot_val = max(0, metrics.max_temp - max(T_setpoint));
        metrics.overshoot_pct = (overshoot_val / step_amplitude) * 100;
    else
        metrics.overshoot_pct = 0.0;
    end
    
    %% 3. Rise Time (10% to 90% of first step)
    if step_amplitude > 1e-3
        target_10 = T_init + 0.10 * (T_final_sp - T_init);
        target_90 = T_init + 0.90 * (T_final_sp - T_init);
        
        idx_10 = find(T_true >= target_10, 1, 'first');
        idx_90 = find(T_true >= target_90, 1, 'first');
        
        if ~isempty(idx_10) && ~isempty(idx_90) && (idx_90 >= idx_10)
            metrics.rise_time = t(idx_90) - t(idx_10);
        else
            metrics.rise_time = NaN;
        end
    else
        metrics.rise_time = 0.0;
    end

    %% 4. Settling Time (+/- 2% of final setpoint or step amplitude)
    settling_band = max(0.02 * step_amplitude, 0.5); % At least 0.5 degC tolerance
    error_signal = abs(T_true - T_setpoint);
    outside_band = find(error_signal > settling_band);
    
    if isempty(outside_band)
        metrics.settling_time = 0.0;
    elseif outside_band(end) < length(t)
        metrics.settling_time = t(outside_band(end) + 1);
    else
        metrics.settling_time = NaN; % Did not settle within simulation window
    end

    %% 5. Steady-State Error (SSE) over the last 10% of simulation window
    n_tail = max(10, round(0.10 * length(t)));
    tail_errors = error_signal(end-n_tail+1 : end);
    metrics.steady_state_error = mean(tail_errors);

    %% 6. Time to Alarm & Shutdown
    idx_alarm = find(alarm_flags, 1, 'first');
    if ~isempty(idx_alarm)
        metrics.time_to_alarm = t(idx_alarm);
    else
        metrics.time_to_alarm = NaN;
    end
    
    idx_shutdown = find(shutdown_flags, 1, 'first');
    if ~isempty(idx_shutdown)
        metrics.time_to_shutdown = t(idx_shutdown);
    else
        metrics.time_to_shutdown = NaN;
    end
end
