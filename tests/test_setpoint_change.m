function passed = test_setpoint_change()
% TEST_SETPOINT_CHANGE - Validates dynamic re-convergence upon mid-simulation setpoint step.

    fprintf('  [TEST] Running test_setpoint_change...\n');
    addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
    
    params = initialize_parameters();
    sim_data = run_scenario('setpoint_change', params);
    
    % Assertions:
    % 1. Pre-step temperature at t=59s should be near 50 degC
    idx_59 = find(sim_data.t >= 59, 1, 'first');
    temp_at_59 = sim_data.T_true(idx_59);
    assert(abs(temp_at_59 - 50.0) < 1.5, ...
        sprintf('Assertion failed: Temp at t=59s (%.2f degC) did not reach 50 degC setpoint', temp_at_59));

    % 2. Post-step final temperature should be near 70 degC
    final_temp = sim_data.T_true(end);
    assert(abs(final_temp - 70.0) < 1.5, ...
        sprintf('Assertion failed: Final temp (%.2f degC) did not reach 70 degC setpoint', final_temp));
        
    % 3. No shutdown should be triggered (70 degC is below 85 degC critical limit)
    assert(~any(sim_data.shutdown_flag), 'Assertion failed: Unintended shutdown during setpoint step');
    
    fprintf('  [PASS] test_setpoint_change passed: Pre-step T=%.2f degC, Final T=%.2f degC\n', ...
        temp_at_59, final_temp);
    passed = true;
end
