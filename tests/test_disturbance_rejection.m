function passed = test_disturbance_rejection()
% TEST_DISTURBANCE_REJECTION - Validates closed-loop thermal regulation under external heat loss step.

    fprintf('  [TEST] Running test_disturbance_rejection...\n');
    addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
    
    params = initialize_parameters();
    sim_data = run_scenario('disturbance_rejection', params);
    
    % Assertions:
    % 1. Prior to disturbance (t=59s), temp is near 60 degC
    idx_59 = find(sim_data.t >= 59, 1, 'first');
    temp_at_59 = sim_data.T_true(idx_59);
    assert(abs(temp_at_59 - 60.0) < 1.5, ...
        sprintf('Assertion failed: Nominal temp at t=59s (%.2f degC) was not steady at 60 degC', temp_at_59));

    % 2. Post-disturbance final temp returns to 60 degC (+/- 1.5 degC)
    final_temp = sim_data.T_true(end);
    assert(abs(final_temp - 60.0) < 1.5, ...
        sprintf('Assertion failed: Final temp under disturbance (%.2f degC) did not reject load step', final_temp));

    % 3. Steady-state error should remain below 1.0 degC
    assert(sim_data.metrics.steady_state_error < 1.0, ...
        sprintf('Assertion failed: Disturbance SSE (%.3f degC) exceeds 1.0 degC', sim_data.metrics.steady_state_error));

    fprintf('  [PASS] test_disturbance_rejection passed: Final T=%.2f degC, SSE=%.3f degC\n', ...
        final_temp, sim_data.metrics.steady_state_error);
    passed = true;
end
