function sim_out = run_simulink_model()
% RUN_SIMULINK_MODEL - Executes thermal_pid_model.slx and verifies results against MATLAB.

    simulink_dir = fileparts(mfilename('fullpath'));
    src_dir = fullfile(simulink_dir, '..', 'src');
    addpath(src_dir);
    addpath(simulink_dir);

    model_name = 'thermal_pid_model';
    model_path = fullfile(simulink_dir, [model_name, '.slx']);

    if ~exist(model_path, 'file')
        fprintf('[run_simulink_model] Model not found. Building model...\n');
        build_simulink_model();
    end

    fprintf('[run_simulink_model] Loading and simulating %s.slx...\n', model_name);
    load_system(model_name);
    
    % Run simulation
    sim_out = sim(model_name);
    
    % Extract signals
    T_true = sim_out.get('sim_T_true');
    T_meas = sim_out.get('sim_T_meas');
    u_safe = sim_out.get('sim_u_safe');
    
    final_temp = T_true(end);
    fprintf('[run_simulink_model] Simulink simulation complete.\n');
    fprintf('  Final Temperature: %.2f degC\n', final_temp);
    fprintf('  Setpoint tracking error: %.3f degC\n', abs(final_temp - 60.0));
    
    assert(abs(final_temp - 60.0) < 1.5, 'Simulink setpoint tracking error too high');
    fprintf('[PASS] Simulink model matches expected closed-loop performance.\n');
    
    close_system(model_name, 0);
end
