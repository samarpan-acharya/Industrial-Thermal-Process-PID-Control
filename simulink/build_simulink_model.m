function model_path = build_simulink_model()
% BUILD_SIMULINK_MODEL - Programmatically constructs and configures thermal_pid_model.slx
% Headless-compatible using standard Simulink blocks.

    fprintf('[build_simulink_model] Starting Simulink model build...\n');
    simulink_dir = fileparts(mfilename('fullpath'));
    src_dir = fullfile(simulink_dir, '..', 'src');
    addpath(src_dir);
    
    params = initialize_parameters();
    model_name = 'thermal_pid_model';
    model_path = fullfile(simulink_dir, [model_name, '.slx']);
    
    % Close system if already loaded
    if bdIsLoaded(model_name)
        close_system(model_name, 0);
    end
    
    % Create new model headlessly
    fprintf('[build_simulink_model] Initializing new system: %s...\n', model_name);
    new_system(model_name);
    load_system(model_name);
    
    % Configure solver parameters
    set_param(model_name, 'SolverType', 'Fixed-step');
    set_param(model_name, 'Solver', 'ode4');
    set_param(model_name, 'FixedStep', num2str(params.Ts));
    set_param(model_name, 'StopTime', num2str(params.T_sim));

    fprintf('[build_simulink_model] Adding Simulink blocks...\n');
    
    % 1. Setpoint Block
    add_block('simulink/Sources/Step', [model_name, '/Setpoint'], ...
        'Position', [30, 100, 70, 130], ...
        'Time', '0', 'Before', num2str(params.T_init), 'After', '60.0', 'SampleTime', num2str(params.Ts));

    % 2. Error Sum Block (+ -)
    add_block('simulink/Math Operations/Sum', [model_name, '/Sum_Error'], ...
        'Position', [100, 105, 125, 130], ...
        'Inputs', '+-');

    % 3. Discrete PID Controller Block
    add_block('simulink/Continuous/PID Controller', [model_name, '/PID_Controller'], ...
        'Position', [155, 95, 205, 140], ...
        'Controller', 'PID', ...
        'TimeDomain', 'Discrete-time', ...
        'SampleTime', num2str(params.Ts), ...
        'P', num2str(params.Kp), ...
        'I', num2str(params.Ki), ...
        'D', num2str(params.Kd), ...
        'N', num2str(params.N), ...
        'LimitOutput', 'on', ...
        'UpperSaturationLimit', num2str(params.P_max), ...
        'LowerSaturationLimit', num2str(params.P_min), ...
        'AntiWindupMode', 'clamping');

    % 4. Safety Logic Components (Native Simulink Blocks)
    add_block('simulink/Sources/Constant', [model_name, '/T_crit_const'], ...
        'Position', [155, 220, 195, 240], 'Value', num2str(params.T_critical));

    add_block('simulink/Logic and Bit Operations/Relational Operator', [model_name, '/Rel_Crit'], ...
        'Position', [220, 205, 250, 235], 'Operator', '>=');

    add_block('simulink/Discrete/Memory', [model_name, '/Latch_Memory'], ...
        'Position', [220, 260, 250, 280], 'X0', '0');

    add_block('simulink/Logic and Bit Operations/Logical Operator', [model_name, '/Latch_OR'], ...
        'Position', [280, 215, 310, 245], 'Operator', 'OR', 'Inputs', '2');

    add_block('simulink/Sources/Constant', [model_name, '/Zero_Power'], ...
        'Position', [280, 140, 310, 160], 'Value', '0');

    add_block('simulink/Signal Routing/Switch', [model_name, '/Safety_Switch'], ...
        'Position', [345, 95, 375, 145], 'Criteria', 'u2 > Threshold', 'Threshold', '0.5');

    % 5. Disturbance Source
    add_block('simulink/Sources/Step', [model_name, '/Disturbance_Q'], ...
        'Position', [345, 25, 385, 55], ...
        'Time', '60', 'Before', '0', 'After', '0', 'SampleTime', num2str(params.Ts));

    % 6. Net Power Sum (+ +)
    add_block('simulink/Math Operations/Sum', [model_name, '/Sum_Power'], ...
        'Position', [420, 100, 445, 135], 'Inputs', '++');

    % 7. Net Heat Sum (+ -)
    add_block('simulink/Math Operations/Sum', [model_name, '/Sum_NetHeat'], ...
        'Position', [480, 105, 505, 140], 'Inputs', '+-');

    % 8. 1/C_th Gain
    add_block('simulink/Math Operations/Gain', [model_name, '/Gain_InvCth'], ...
        'Position', [530, 110, 570, 140], 'Gain', num2str(1 / params.C_th));

    % 9. Integrator
    add_block('simulink/Continuous/Integrator', [model_name, '/Thermal_Integrator'], ...
        'Position', [600, 110, 630, 140], 'InitialCondition', num2str(params.T_init));

    % 10. Ambient Temp Constant
    add_block('simulink/Sources/Constant', [model_name, '/T_ambient'], ...
        'Position', [600, 210, 640, 235], 'Value', num2str(params.T_amb));

    % 11. Delta T Sum (+ -)
    add_block('simulink/Math Operations/Sum', [model_name, '/Sum_DeltaT'], ...
        'Position', [670, 155, 695, 185], 'Inputs', '+-');

    % 12. 1/R_th Gain
    add_block('simulink/Math Operations/Gain', [model_name, '/Gain_InvRth'], ...
        'Position', [570, 155, 610, 185], 'Gain', num2str(1 / params.R_th));

    % 13. Sensor Noise
    add_block('simulink/Sources/Random Number', [model_name, '/Sensor_Noise'], ...
        'Position', [670, 55, 700, 80], ...
        'Mean', '0', 'Variance', num2str(params.noise_sigma^2), 'SampleTime', num2str(params.Ts));

    % 14. Sensor Sum (+ +)
    add_block('simulink/Math Operations/Sum', [model_name, '/Sum_Sensor'], ...
        'Position', [730, 105, 755, 135], 'Inputs', '++');

    % 15. Discrete Filter
    add_block('simulink/Discrete/Discrete Filter', [model_name, '/Sensor_Filter'], ...
        'Position', [780, 105, 840, 135], ...
        'Numerator', num2str(params.filter_alpha), ...
        'Denominator', sprintf('[1 %s]', num2str(-(1 - params.filter_alpha))), ...
        'SampleTime', num2str(params.Ts));

    % 16. To Workspace Loggers
    add_block('simulink/Sinks/To Workspace', [model_name, '/Log_T_true'], ...
        'Position', [700, 15, 760, 35], ...
        'VariableName', 'sim_T_true', 'SaveFormat', 'Array', 'SampleTime', num2str(params.Ts));
        
    add_block('simulink/Sinks/To Workspace', [model_name, '/Log_T_meas'], ...
        'Position', [875, 75, 935, 95], ...
        'VariableName', 'sim_T_meas', 'SaveFormat', 'Array', 'SampleTime', num2str(params.Ts));

    add_block('simulink/Sinks/To Workspace', [model_name, '/Log_u_safe'], ...
        'Position', [420, 55, 480, 75], ...
        'VariableName', 'sim_u_safe', 'SaveFormat', 'Array', 'SampleTime', num2str(params.Ts));

    fprintf('[build_simulink_model] Connecting lines...\n');

    % Wire Connections
    add_line(model_name, 'Setpoint/1', 'Sum_Error/1');
    add_line(model_name, 'Sum_Error/1', 'PID_Controller/1');
    
    % Safety Switch inputs: port 1 = Zero_Power (when true), port 2 = Latch_OR, port 3 = PID output (normal)
    add_line(model_name, 'Zero_Power/1', 'Safety_Switch/1');
    add_line(model_name, 'Latch_OR/1', 'Safety_Switch/2');
    add_line(model_name, 'PID_Controller/1', 'Safety_Switch/3');
    
    % Latch feedback loop
    add_line(model_name, 'T_crit_const/1', 'Rel_Crit/2');
    add_line(model_name, 'Rel_Crit/1', 'Latch_OR/1');
    add_line(model_name, 'Latch_Memory/1', 'Latch_OR/2');
    add_line(model_name, 'Latch_OR/1', 'Latch_Memory/1');

    % Actuator to plant path
    add_line(model_name, 'Disturbance_Q/1', 'Sum_Power/1');
    add_line(model_name, 'Safety_Switch/1', 'Sum_Power/2');
    add_line(model_name, 'Safety_Switch/1', 'Log_u_safe/1');
    
    add_line(model_name, 'Sum_Power/1', 'Sum_NetHeat/1');
    add_line(model_name, 'Sum_NetHeat/1', 'Gain_InvCth/1');
    add_line(model_name, 'Gain_InvCth/1', 'Thermal_Integrator/1');
    
    % Feedback branch from Integrator (T_true)
    add_line(model_name, 'Thermal_Integrator/1', 'Log_T_true/1');
    add_line(model_name, 'Thermal_Integrator/1', 'Sum_DeltaT/1');
    add_line(model_name, 'Thermal_Integrator/1', 'Sum_Sensor/2');
    
    add_line(model_name, 'T_ambient/1', 'Sum_DeltaT/2');
    add_line(model_name, 'Sum_DeltaT/1', 'Gain_InvRth/1');
    add_line(model_name, 'Gain_InvRth/1', 'Sum_NetHeat/2');
    
    % Sensor measurement branch
    add_line(model_name, 'Sensor_Noise/1', 'Sum_Sensor/1');
    add_line(model_name, 'Sum_Sensor/1', 'Sensor_Filter/1');
    add_line(model_name, 'Sensor_Filter/1', 'Log_T_meas/1');
    
    % Feedback loop closure
    add_line(model_name, 'Sensor_Filter/1', 'Sum_Error/2');
    add_line(model_name, 'Sensor_Filter/1', 'Rel_Crit/1');

    % Save and close model
    fprintf('[build_simulink_model] Saving model to: %s...\n', model_path);
    save_system(model_name, model_path);
    fprintf('[build_simulink_model] Successfully saved: %s\n', model_path);
    
    % Export screenshot / diagram image
    screenshots_dir = fullfile(simulink_dir, '..', 'results', 'screenshots');
    if ~exist(screenshots_dir, 'dir'), mkdir(screenshots_dir); end
    img_path = fullfile(screenshots_dir, 'simulink_model_diagram.png');
    
    try
        print(['-s', model_name], '-dpng', img_path);
        fprintf('[build_simulink_model] Exported model screenshot to: %s\n', img_path);
    catch ME
        fprintf('[build_simulink_model] Screenshot notice: %s\n', ME.message);
    end
    
    close_system(model_name, 0);
end
