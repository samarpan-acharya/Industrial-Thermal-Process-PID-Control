function all_passed = run_all_tests()
% RUN_ALL_TESTS - Test runner for thermal-pid-control unit test suite.

    fprintf('========================================================================\n');
    fprintf('  Project 1: Running Thermal PID Control Unit Test Suite\n');
    fprintf('========================================================================\n\n');

    tests_dir = fileparts(mfilename('fullpath'));
    addpath(tests_dir);
    addpath(fullfile(tests_dir, '..', 'src'));

    test_functions = {
        @test_normal_tracking;
        @test_setpoint_change;
        @test_disturbance_rejection;
        @test_overtemperature_shutdown;
    };

    test_names = {
        'test_normal_tracking';
        'test_setpoint_change';
        'test_disturbance_rejection';
        'test_overtemperature_shutdown';
    };

    n_tests = length(test_functions);
    results = false(n_tests, 1);

    for i = 1:n_tests
        try
            results(i) = test_functions{i}();
        catch ME
            fprintf('  [FAIL] %s failed with error: %s\n', test_names{i}, ME.message);
            results(i) = false;
        end
    end

    all_passed = all(results);
    fprintf('\n------------------------------------------------------------------------\n');
    fprintf('Test Summary: %d / %d Tests Passed (%.1f%%)\n', ...
        sum(results), n_tests, (sum(results)/n_tests)*100);
    fprintf('------------------------------------------------------------------------\n\n');
    
    if ~all_passed
        error('One or more unit tests in thermal-pid-control failed.');
    end
end
