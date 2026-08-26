function all_results = run_all()
% RUN_ALL - Master entry point for Industrial Thermal Process Monitoring & PID Control.
%
% Workflow:
%   1. Initializes parameters & tunes PID controller.
%   2. Runs 4 operational scenarios:
%        - Normal Setpoint Tracking (25 degC -> 60 degC)
%        - Mid-Run Dynamic Setpoint Step (50 degC -> 70 degC)
%        - Thermal Disturbance Rejection (-25 W heat loss)
%        - Abnormal High-Temperature Safety Interlock & Shutdown (+65 W injection)
%   3. Runs Baseline (Untuned) comparison run.
%   4. Calculates honest performance metrics from simulation vectors.
%   5. Exports results/metrics/scenario_metrics.csv.
%   6. Generates 7 publication-quality PNG figures in results/figures/.

    fprintf('========================================================================\n');
    fprintf('  Project 1: Industrial Thermal Process Monitoring & PID Control\n');
    fprintf('  Running all simulation scenarios...\n');
    fprintf('========================================================================\n\n');

    % Add src to path
    src_dir = fileparts(mfilename('fullpath'));
    addpath(src_dir);

    % Define output directories
    project_root = fullfile(src_dir, '..');
    metrics_dir  = fullfile(project_root, 'results', 'metrics');
    figures_dir  = fullfile(project_root, 'results', 'figures');
    
    if ~exist(metrics_dir, 'dir'), mkdir(metrics_dir); end
    if ~exist(figures_dir, 'dir'), mkdir(figures_dir); end

    % Initialize parameters
    params = initialize_parameters();
    
    % Systematic PID Tuning
    [tuned_gains, baseline_gains, ~] = tune_pid(params);
    params.Kp = tuned_gains.Kp;
    params.Ki = tuned_gains.Ki;
    params.Kd = tuned_gains.Kd;
    params.N  = tuned_gains.N;

    % Run Scenarios
    fprintf('\n-> Executing Scenario 1: Normal Setpoint Tracking...\n');
    scenarios.normal = run_scenario('normal_tracking', params);

    fprintf('-> Executing Scenario 2: Dynamic Setpoint Change...\n');
    scenarios.step_change = run_scenario('setpoint_change', params);

    fprintf('-> Executing Scenario 3: Thermal Disturbance Rejection...\n');
    scenarios.disturbance = run_scenario('disturbance_rejection', params);

    fprintf('-> Executing Scenario 4: Overtemperature Safety Interlock & Shutdown...\n');
    scenarios.shutdown = run_scenario('overtemperature_shutdown', params);

    fprintf('-> Executing Baseline Comparison Run (Untuned PID)...\n');
    baseline_run = run_scenario('baseline_comparison', params, baseline_gains);

    % Save Metrics CSV
    metrics_csv_path = fullfile(metrics_dir, 'scenario_metrics.csv');
    fid = fopen(metrics_csv_path, 'w');
    fprintf(fid, 'Scenario,RiseTime_s,SettlingTime_s,Overshoot_pct,SteadyStateError_degC,MaxTemp_degC,TimeToAlarm_s,TimeToShutdown_s\n');
    
    scenario_list = {'normal', 'step_change', 'disturbance', 'shutdown'};
    scenario_labels = {'Normal Tracking', 'Setpoint Change', 'Disturbance Rejection', 'Overtemperature Shutdown'};
    
    fprintf('\n------------------------------------------------------------------------------------------------------------------------\n');
    fprintf('%-26s | %-12s | %-14s | %-13s | %-12s | %-11s | %-12s | %-14s\n', ...
        'Scenario', 'RiseTime [s]', 'SettlingTime [s]', 'Overshoot [%]', 'SSE [degC]', 'Max T [degC]', 'Alarm [s]', 'Shutdown [s]');
    fprintf('------------------------------------------------------------------------------------------------------------------------\n');
    
    for i = 1:length(scenario_list)
        s_key = scenario_list{i};
        s_lbl = scenario_labels{i};
        m = scenarios.(s_key).metrics;
        
        fprintf(fid, '%s,%.3f,%.3f,%.3f,%.4f,%.3f,%.3f,%.3f\n', ...
            s_lbl, m.rise_time, m.settling_time, m.overshoot_pct, m.steady_state_error, ...
            m.max_temp, m.time_to_alarm, m.time_to_shutdown);
            
        fprintf('%-26s | %12.2f | %14.2f | %13.2f | %12.4f | %11.2f | %12.1f | %14.1f\n', ...
            s_lbl, m.rise_time, m.settling_time, m.overshoot_pct, m.steady_state_error, ...
            m.max_temp, m.time_to_alarm, m.time_to_shutdown);
    end
    fclose(fid);
    fprintf('------------------------------------------------------------------------------------------------------------------------\n');
    fprintf('Saved scenario metrics to: %s\n\n', metrics_csv_path);

    % Save MAT file
    mat_path = fullfile(metrics_dir, 'scenario_data.mat');
    all_results.scenarios = scenarios;
    all_results.baseline  = baseline_run;
    all_results.params    = params;
    save(mat_path, 'all_results');

    % Generate and save all 7 figures
    fprintf('-> Generating publication-quality figures...\n');
    plot_results(scenarios, baseline_run, figures_dir);

    fprintf('\n[SUCCESS] Project 1 execution completed successfully.\n\n');
end
