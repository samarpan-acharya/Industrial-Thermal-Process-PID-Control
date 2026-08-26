function [T_noisy, T_filtered, filter_state] = sensor_model(T_true, filter_state, sigma, alpha)
% SENSOR_MODEL - Simulates a noisy thermal measurement sensor and conditioning filter.
%
% Models thermocouple/RTD thermal noise and discrete first-order low-pass filtering.
%
% Inputs:
%   T_true       - Ground truth plant temperature [degC]
%   filter_state - Previous filtered temperature state [degC] (pass [] on init)
%   sigma        - Measurement noise standard deviation [degC]
%   alpha        - Low-pass filter smoothing coefficient (0 < alpha <= 1)
%
% Outputs:
%   T_noisy      - Raw instantaneous noisy temperature measurement [degC]
%   T_filtered   - Low-pass filtered temperature measurement [degC]
%   filter_state - Updated filter state for next time step [degC]

    if nargin < 3 || isempty(sigma)
        sigma = 0.25;
    end
    if nargin < 4 || isempty(alpha)
        alpha = 0.20;
    end

    % Add zero-mean Gaussian measurement noise
    noise = sigma * randn();
    T_noisy = T_true + noise;
    
    % Initialize filter state on first sample
    if isempty(filter_state) || isnan(filter_state)
        filter_state = T_noisy;
    end
    
    % Exponential moving average (first-order discrete IIR low-pass filter)
    T_filtered = alpha * T_noisy + (1 - alpha) * filter_state;
    filter_state = T_filtered;
end
