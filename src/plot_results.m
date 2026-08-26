function plot_results(scenarios_data, baseline_data, output_dir)
% PLOT_RESULTS - Generates and saves all 7 publication-quality figures for Project 1.
%
% Inputs:
%   scenarios_data - Struct containing results for:
%                      .normal, .step_change, .disturbance, .shutdown
%   baseline_data  - Struct containing results for baseline (untuned) run
%   output_dir     - Path to save PNG figures (defaults to 'results/figures')

    if nargin < 3 || isempty(output_dir)
        output_dir = fullfile(fileparts(mfilename('fullpath')), '..', 'results', 'figures');
    end
    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
    end

    % Color Palette
    c_blue   = [0.00, 0.45, 0.74];
    c_orange = [0.85, 0.33, 0.10];
    c_yellow = [0.93, 0.69, 0.13];
    c_red    = [0.85, 0.15, 0.15];
    c_green  = [0.10, 0.65, 0.25];
    c_gray   = [0.45, 0.45, 0.45];
    c_purple = [0.49, 0.18, 0.56];

    %% -------------------------------------------------------------
    %% Figure 1: Normal Setpoint Tracking
    %% -------------------------------------------------------------
    f1 = figure('Name', 'Normal Setpoint Tracking', 'Color', 'w', 'Position', [100, 100, 800, 500], 'Visible', 'off');
    d = scenarios_data.normal;
    plot(d.t, d.T_sp, '--', 'Color', c_gray, 'LineWidth', 1.8, 'DisplayName', 'Setpoint (T_{sp})'); hold on;
    plot(d.t, d.T_noisy, 'Color', [c_orange 0.4], 'LineWidth', 0.8, 'DisplayName', 'Noisy Measurement (T_{noisy})');
    plot(d.t, d.T_filtered, 'Color', c_yellow, 'LineWidth', 1.5, 'DisplayName', 'Filtered Sensor (T_{filt})');
    plot(d.t, d.T_true, 'Color', c_blue, 'LineWidth', 2.2, 'DisplayName', 'True Plant Temp (T_{true})');
    grid on; box on;
    xlabel('Time [s]', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Temperature [^\circC]', 'FontSize', 11, 'FontWeight', 'bold');
    title('Thermal Plant Closed-Loop Setpoint Tracking (25^\circC \rightarrow 60^\circC)', 'FontSize', 13, 'FontWeight', 'bold');
    legend('Location', 'southeast', 'FontSize', 10);
    ylim([20, 70]);
    saveas(f1, fullfile(output_dir, 'fig1_normal_setpoint_tracking.png'));
    close(f1);

    %% -------------------------------------------------------------
    %% Figure 2: Setpoint Change Response
    %% -------------------------------------------------------------
    f2 = figure('Name', 'Setpoint Change Response', 'Color', 'w', 'Position', [100, 100, 800, 500], 'Visible', 'off');
    d = scenarios_data.step_change;
    plot(d.t, d.T_sp, '--k', 'LineWidth', 1.8, 'DisplayName', 'Setpoint Profile'); hold on;
    plot(d.t, d.T_filtered, 'Color', [c_orange 0.5], 'LineWidth', 1.0, 'DisplayName', 'Filtered Measurement');
    plot(d.t, d.T_true, 'Color', c_blue, 'LineWidth', 2.2, 'DisplayName', 'True Plant Temperature');
    xline(60, ':', 'Color', c_purple, 'LineWidth', 1.5, 'DisplayName', 'Setpoint Step Event (t=60s)');
    grid on; box on;
    xlabel('Time [s]', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Temperature [^\circC]', 'FontSize', 11, 'FontWeight', 'bold');
    title('Dynamic Setpoint Step Response (50^\circC \rightarrow 70^\circC at t=60s)', 'FontSize', 13, 'FontWeight', 'bold');
    legend('Location', 'southeast', 'FontSize', 10);
    ylim([20, 80]);
    saveas(f2, fullfile(output_dir, 'fig2_setpoint_change.png'));
    close(f2);

    %% -------------------------------------------------------------
    %% Figure 3: Disturbance Rejection Response
    %% -------------------------------------------------------------
    f3 = figure('Name', 'Disturbance Rejection', 'Color', 'w', 'Position', [100, 100, 800, 500], 'Visible', 'off');
    d = scenarios_data.disturbance;
    yyaxis left
    plot(d.t, d.T_sp, '--k', 'LineWidth', 1.5, 'DisplayName', 'Setpoint (60^\circC)'); hold on;
    plot(d.t, d.T_true, 'Color', c_blue, 'LineWidth', 2.2, 'DisplayName', 'Plant Temperature');
    ylabel('Temperature [^\circC]', 'FontSize', 11, 'FontWeight', 'bold');
    ylim([20, 70]);
    yyaxis right
    plot(d.t, d.Q_dist, 'Color', c_red, 'LineWidth', 1.8, 'LineStyle', '-.', 'DisplayName', 'Disturbance Q_{dist} [W]');
    ylabel('Disturbance Power [W]', 'FontSize', 11, 'FontWeight', 'bold');
    ylim([-35, 10]);
    grid on; box on;
    xlabel('Time [s]', 'FontSize', 11, 'FontWeight', 'bold');
    title('Thermal Disturbance Rejection Response (-25 W Load Step at t=60s)', 'FontSize', 13, 'FontWeight', 'bold');
    legend('Location', 'southeast', 'FontSize', 10);
    saveas(f3, fullfile(output_dir, 'fig3_disturbance_rejection.png'));
    close(f3);

    %% -------------------------------------------------------------
    %% Figure 4: Heater Control Command & Actuator Saturation
    %% -------------------------------------------------------------
    f4 = figure('Name', 'Heater Control Command', 'Color', 'w', 'Position', [100, 100, 800, 500], 'Visible', 'off');
    d = scenarios_data.normal;
    plot(d.t, d.u_pid, 'Color', c_orange, 'LineWidth', 1.8, 'DisplayName', 'PID Demand Signal u_{pid}(t)'); hold on;
    plot(d.t, d.u_safe, 'Color', c_blue, 'LineWidth', 1.5, 'LineStyle', '--', 'DisplayName', 'Actuator Command u_{safe}(t)');
    yline(d.params.P_max, ':r', 'LineWidth', 1.5, 'DisplayName', 'Actuator Upper Limit (100 W)');
    yline(d.params.P_min, ':k', 'LineWidth', 1.5, 'DisplayName', 'Actuator Lower Limit (0 W)');
    grid on; box on;
    xlabel('Time [s]', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Heater Power Command [W]', 'FontSize', 11, 'FontWeight', 'bold');
    title('Actuator Command Profile with Anti-Windup Clamping (0 - 100 W)', 'FontSize', 13, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 10);
    ylim([-10, 115]);
    saveas(f4, fullfile(output_dir, 'fig4_heater_control_command.png'));
    close(f4);

    %% -------------------------------------------------------------
    %% Figure 5: Overtemperature Alarm & Safety Shutdown
    %% -------------------------------------------------------------
    f5 = figure('Name', 'Overtemperature Alarm and Shutdown', 'Color', 'w', 'Position', [100, 100, 850, 700], 'Visible', 'off');
    d = scenarios_data.shutdown;
    
    subplot(3, 1, 1);
    plot(d.t, d.T_sp, '--k', 'LineWidth', 1.2, 'DisplayName', 'Setpoint'); hold on;
    plot(d.t, d.T_true, 'Color', c_blue, 'LineWidth', 2.0, 'DisplayName', 'True Temp');
    yline(d.params.T_warning, '--', 'Color', c_yellow, 'LineWidth', 1.5, 'DisplayName', 'Warning Limit (75^\circC)');
    yline(d.params.T_critical, '--', 'Color', c_red, 'LineWidth', 1.5, 'DisplayName', 'Critical Limit (85^\circC)');
    grid on; box on;
    ylabel('Temp [^\circC]', 'FontWeight', 'bold');
    title('High-Temperature Fault & Safety Interlock Override Execution', 'FontSize', 12, 'FontWeight', 'bold');
    legend('Location', 'northwest', 'FontSize', 8);
    ylim([20, 95]);

    subplot(3, 1, 2);
    plot(d.t, double(d.alarm_flag), 'Color', c_yellow, 'LineWidth', 1.8, 'DisplayName', 'Alarm Flag (Warning)'); hold on;
    plot(d.t, double(d.shutdown_flag), 'Color', c_red, 'LineWidth', 2.0, 'DisplayName', 'Shutdown Flag (Critical Trip)');
    grid on; box on;
    ylabel('Safety Flags', 'FontWeight', 'bold');
    ylim([-0.2, 1.3]);
    yticks([0, 1]);
    yticklabels({'CLEAR', 'ACTIVE'});
    legend('Location', 'northwest', 'FontSize', 8);

    subplot(3, 1, 3);
    plot(d.t, d.u_safe, 'Color', c_red, 'LineWidth', 2.0, 'DisplayName', 'Gated Heater Command u_{safe}(t)'); hold on;
    plot(d.t, d.Q_dist, 'Color', c_gray, 'LineWidth', 1.5, 'LineStyle', ':', 'DisplayName', 'External Thermal Disturbance');
    grid on; box on;
    xlabel('Time [s]', 'FontWeight', 'bold');
    ylabel('Power [W]', 'FontWeight', 'bold');
    legend('Location', 'northwest', 'FontSize', 8);
    ylim([-10, 110]);
    
    saveas(f5, fullfile(output_dir, 'fig5_overtemperature_alarm_shutdown.png'));
    close(f5);

    %% -------------------------------------------------------------
    %% Figure 6: Safety Shutdown Actuator Override Comparison
    %% -------------------------------------------------------------
    f6 = figure('Name', 'Safety Actuator Override Comparison', 'Color', 'w', 'Position', [100, 100, 800, 480], 'Visible', 'off');
    d = scenarios_data.shutdown;
    plot(d.t, d.u_pid, 'Color', [c_gray 0.7], 'LineWidth', 1.5, 'DisplayName', 'Ungated Controller Demand u_{pid}(t)'); hold on;
    plot(d.t, d.u_safe, 'Color', c_red, 'LineWidth', 2.2, 'DisplayName', 'Interlocked Safety Override u_{safe}(t)');
    xline(d.metrics.time_to_shutdown, '--r', 'LineWidth', 1.5, 'DisplayName', sprintf('Trip Event (t=%.1fs)', d.metrics.time_to_shutdown));
    grid on; box on;
    xlabel('Time [s]', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Heater Power [W]', 'FontSize', 11, 'FontWeight', 'bold');
    title('Actuator Priority Override: PID Demand vs Hard Safety Interlock', 'FontSize', 13, 'FontWeight', 'bold');
    legend('Location', 'northeast', 'FontSize', 10);
    ylim([-5, 105]);
    saveas(f6, fullfile(output_dir, 'fig6_safety_shutdown_comparison.png'));
    close(f6);

    %% -------------------------------------------------------------
    %% Figure 7: Baseline vs Tuned PID Step Response Comparison
    %% -------------------------------------------------------------
    f7 = figure('Name', 'Baseline vs Tuned PID Comparison', 'Color', 'w', 'Position', [100, 100, 800, 500], 'Visible', 'off');
    plot(baseline_data.t, baseline_data.T_sp, '--k', 'LineWidth', 1.5, 'DisplayName', 'Setpoint (60^\circC)'); hold on;
    plot(baseline_data.t, baseline_data.T_true, 'Color', c_red, 'LineWidth', 1.8, 'LineStyle', '-.', ...
        'DisplayName', sprintf('Baseline (Untuned: Kp=%.1f, Ki=%.2f, Overshoot=%.1f%%)', ...
        baseline_data.gains.Kp, baseline_data.gains.Ki, baseline_data.metrics.overshoot_pct));
    plot(scenarios_data.normal.t, scenarios_data.normal.T_true, 'Color', c_blue, 'LineWidth', 2.2, ...
        'DisplayName', sprintf('Tuned (pidtune: Kp=%.2f, Ki=%.3f, Kd=%.2f, Overshoot=%.1f%%)', ...
        scenarios_data.normal.gains.Kp, scenarios_data.normal.gains.Ki, scenarios_data.normal.gains.Kd, scenarios_data.normal.metrics.overshoot_pct));
    grid on; box on;
    xlabel('Time [s]', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Temperature [^\circC]', 'FontSize', 11, 'FontWeight', 'bold');
    title('Closed-Loop Performance Comparison: Baseline vs Tuned PID', 'FontSize', 13, 'FontWeight', 'bold');
    legend('Location', 'southeast', 'FontSize', 9.5);
    ylim([20, 85]);
    saveas(f7, fullfile(output_dir, 'fig7_baseline_vs_tuned_pid.png'));
    close(f7);

    fprintf('[plot_results] Successfully generated and saved all 7 figures to: %s\n', output_dir);
end
