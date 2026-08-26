function [T_next, dT_dt] = thermal_plant(T_curr, P_heater, T_amb, R_th, C_th, Q_dist, Ts)
% THERMAL_PLANT - Simulates the dynamic response of a first-order lumped thermal plant.
%
% Governing Differential Equation:
%   C_th * (dT/dt) = P_heater(t) - (T(t) - T_amb)/R_th + Q_dist(t)
%
% Inputs:
%   T_curr   - Current plant temperature [degC]
%   P_heater - Heat power applied by the actuator [W]
%   T_amb    - Ambient surrounding temperature [degC]
%   R_th     - Thermal resistance to ambient [degC/W]
%   C_th     - Thermal capacitance [J/degC]
%   Q_dist   - External thermal disturbance power [W]
%   Ts       - Discrete integration time step [s]
%
% Outputs:
%   T_next   - State temperature at next time step (k+1) [degC]
%   dT_dt    - Instantaneous continuous-time rate of temperature change [degC/s]

    if nargin < 6 || isempty(Q_dist)
        Q_dist = 0.0;
    end
    if nargin < 7 || isempty(Ts)
        Ts = 0.1;
    end

    % Instantaneous heat transfer rates:
    % Q_in = P_heater + Q_dist (total thermal power entering plant)
    % Q_loss = (T_curr - T_amb) / R_th (conductive/convective heat loss to ambient)
    Q_loss = (T_curr - T_amb) / R_th;
    Q_net = P_heater + Q_dist - Q_loss;
    
    % Temperature derivative
    dT_dt = Q_net / C_th;
    
    % Discrete state update using forward Euler integration (exact for small Ts)
    T_next = T_curr + Ts * dT_dt;
end
