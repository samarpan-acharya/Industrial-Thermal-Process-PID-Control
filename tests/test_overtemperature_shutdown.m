function passed = test_overtemperature_shutdown()
% TEST_OVERTEMPERATURE_SHUTDOWN - Validates state-machine transitions and hard heater cut-off.

    fprintf('  [TEST] Running test_overtemperature_shutdown...\n');
    addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
    
    params = initialize_parameters();
    sim_data = run_scenario('overtemperature_shutdown', params);
    
    % Assertions:
    % 1. Alarm must be triggered before or at shutdown time
    assert(~isnan(sim_data.metrics.time_to_alarm), 'Assertion failed: Warning alarm never triggered');
    assert(~isnan(sim_data.metrics.time_to_shutdown), 'Assertion failed: Safety shutdown never tripped');
    assert(sim_data.metrics.time_to_alarm <= sim_data.metrics.time_to_shutdown, ...
        'Assertion failed: Alarm did not precede or coincide with shutdown');

    % 2. Following shutdown trip, actuator command u_safe MUST be strictly 0
    idx_trip = find(sim_data.shutdown_flag, 1, 'first');
    post_trip_commands = sim_data.u_safe(idx_trip:end);
    assert(all(post_trip_commands == 0.0), ...
        'Assertion failed: Actuator command was non-zero after safety shutdown trip');

    % 3. Safety state must remain latched at 2 (SHUTDOWN)
    post_trip_states = sim_data.safety_state(idx_trip:end);
    assert(all(post_trip_states == 2), ...
        'Assertion failed: Safety state machine failed to latch in SHUTDOWN');

    fprintf('  [PASS] test_overtemperature_shutdown passed: Alarm at t=%.1fs, Trip at t=%.1fs, Heater forced to 0W\n', ...
        sim_data.metrics.time_to_alarm, sim_data.metrics.time_to_shutdown);
    passed = true;
end
