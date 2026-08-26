function [heater_cmd_safe, state, alarm_flag, shutdown_flag] = safety_logic(T_current, heater_cmd_pid, current_state, T_warning, T_critical, reset_flag)
% SAFETY_LOGIC - Independent hardware protection and safety interlock state machine.
%
% States:
%   0 - NORMAL:    Temperature is within safe operating range (< T_warning).
%   1 - WARNING:   Temperature exceeds warning threshold (T_warning <= T < T_critical).
%   2 - SHUTDOWN:  Temperature exceeds critical limit (T >= T_critical). Hard override latched.
%
% Interlock Behavior:
%   When in SHUTDOWN state, the safety interlock forcibly clamps heater power to 0 W,
%   overriding any PID controller demand. The shutdown remains latched until explicitly reset.
%
% Inputs:
%   T_current       - Current temperature (measured/true) [degC]
%   heater_cmd_pid  - Actuator command requested by the PID controller [W]
%   current_state   - Previous safety state (0: NORMAL, 1: WARNING, 2: SHUTDOWN)
%   T_warning       - Warning threshold temperature [degC]
%   T_critical      - Critical safety trip threshold [degC]
%   reset_flag      - Boolean flag to manually clear a latched shutdown
%
% Outputs:
%   heater_cmd_safe - Final commanded heater power after safety gating [W]
%   state           - Updated state (0, 1, or 2)
%   alarm_flag      - Boolean alarm indicator (true if WARNING or SHUTDOWN)
%   shutdown_flag   - Boolean trip indicator (true if SHUTDOWN)

    if nargin < 3 || isempty(current_state)
        current_state = 0;
    end
    if nargin < 4 || isempty(T_warning)
        T_warning = 75.0;
    end
    if nargin < 5 || isempty(T_critical)
        T_critical = 85.0;
    end
    if nargin < 6 || isempty(reset_flag)
        reset_flag = false;
    end

    % State Constants
    STATE_NORMAL   = 0;
    STATE_WARNING  = 1;
    STATE_SHUTDOWN = 2;

    % Handle manual reset from SHUTDOWN
    if reset_flag && current_state == STATE_SHUTDOWN && T_current < T_critical
        current_state = STATE_NORMAL;
    end

    % State Transition Logic
    if current_state == STATE_SHUTDOWN
        % Latch in SHUTDOWN until explicit reset
        state = STATE_SHUTDOWN;
    elseif T_current >= T_critical
        % Trip critical shutdown
        state = STATE_SHUTDOWN;
    elseif T_current >= T_warning
        % Warning condition
        state = STATE_WARNING;
    else
        % Normal condition
        state = STATE_NORMAL;
    end

    % Actuator Safety Gating (Priority Override)
    if state == STATE_SHUTDOWN
        heater_cmd_safe = 0.0;    % Hard shutoff of heating element
        alarm_flag = true;
        shutdown_flag = true;
    elseif state == STATE_WARNING
        heater_cmd_safe = heater_cmd_pid; % Pass through PID command, but flag alarm
        alarm_flag = true;
        shutdown_flag = false;
    else
        heater_cmd_safe = heater_cmd_pid;
        alarm_flag = false;
        shutdown_flag = false;
    end
end
