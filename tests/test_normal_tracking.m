function passed = test_normal_tracking()
% TEST_NORMAL_TRACKING - Validates standard closed-loop step response and steady-state accuracy.

    fprintf('  [TEST] Running test_normal_tracking...\n');
    addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
    
    params = initialize_parameters();
    sim_data = run_scenario('normal_tracking', params);
    
    % Assertions:
    % 1. Steady-state error should be less than 0.8 degC
    assert(sim_data.metrics.steady_state_error < 0.8, ...
        sprintf('Assertion failed: SSE (%.3f degC) exceeds 0.8 degC threshold', sim_data.metrics.steady_state_error));
    
    % 2. Final temperature should be near 60 degC (+/- 1.5 degC)
    final_temp = sim_data.T_true(end);
    assert(abs(final_temp - 60.0) < 1.5, ...
        sprintf('Assertion failed: Final temp (%.2f degC) is not near 60 degC', final_temp));
        
    % 3. No false alarms or shutdowns in normal operation
    assert(~any(sim_data.shutdown_flag), 'Assertion failed: False shutdown triggered in normal tracking');
    assert(~any(sim_data.alarm_flag), 'Assertion failed: False alarm triggered in normal tracking');
    
    fprintf('  [PASS] test_normal_tracking passed: SSE=%.3f degC, Final T=%.2f degC\n', ...
        sim_data.metrics.steady_state_error, final_temp);
    passed = true;
end
