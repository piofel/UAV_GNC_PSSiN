function [delta,x_command] = autopilot(xhat,commands,autopilot_param,pi_init_flag)

    % pn       = xhat(1);  % inertial North position
    % pe       = xhat(2);  % inertial East position
    h        = xhat(3);  % altitude
    Va       = xhat(4);  % airspeed
    % alpha    = xhat(5);  % angle of attack
    beta     = xhat(6);  % side slip angle
    phi      = xhat(7);  % roll angle
    theta    = xhat(8);  % pitch angle
    chi      = xhat(9);  % course angle
    p        = xhat(10); % body frame roll rate
    q        = xhat(11); % body frame pitch rate
    % r        = xhat(12); % body frame yaw rate
    % Vg       = xhat(13); % ground speed
    % wn       = xhat(14); % wind North
    % we       = xhat(15); % wind East
    % psi      = xhat(16); % heading
    % bx       = xhat(17); % x-gyro bias
    % by       = xhat(18); % y-gyro bias
    % bz       = xhat(19); % z-gyro bias

    Va_c     = commands(1);  % commanded airspeed (m/s)
    h_c      = commands(2);  % commanded altitude (m)
    chi_c    = commands(3);  % commanded course (rad)

    %----------------------------------------------------------
    % lateral autopilot
    chi_ref = wrap(chi_c, chi);
    phi_c   = course_with_roll(chi_ref, chi,pi_init_flag, autopilot_param);
    delta_r = sideslip_with_rudder(beta, pi_init_flag, autopilot_param);
    delta_a = roll_with_aileron(phi_c, phi, p, autopilot_param);

    %----------------------------------------------------------
    % longitudinal autopilot
    delta_t = airspeed_with_throttle(Va_c, Va, pi_init_flag, autopilot_param);
    theta_c = altitude_with_pitch(h_c, h, pi_init_flag, autopilot_param);
    delta_e = pitch_with_elevator(theta_c, theta, q, autopilot_param);
    
    % control outputs
    delta = [delta_e; delta_a; delta_r; delta_t];
    % commanded (desired) states
    x_command = [...
            NaN;...     % 1    pn
            NaN;...     % 2    pe
            h_c;...     % 3    h
            Va_c;...    % 4    Va
            NaN;...     % 5    alpha
            NaN;...     % 6    beta
            phi_c;...   % 7    phi
            theta_c;... % 8    theta
            chi_c;...   % 9    chi
            NaN;...     % 10   p
            NaN;...     % 11   q
            NaN;...     % 12   r
        ];
end

% wraps chi_c, so that it is within +-pi of chi
function chi_c = wrap(chi_c, chi)
    while chi_c-chi > pi
        chi_c = chi_c - 2*pi;
    end
    while chi_c-chi < -pi
        chi_c = chi_c + 2*pi;
    end
end

function output = saturate(input, low_limit, up_limit)
    if low_limit > up_limit
        error("Lower limit must be less than the upper limit!");
    end
    if input <= low_limit
        output = low_limit;
    elseif input >= up_limit
        output = up_limit;
    else
        output = input;
    end
end

function u = pi_controller(y_c,y,init_flag,kp,ki,low_limit,up_limit,Ts)
    persistent integrator;
    persistent error_d1;
    if init_flag==1 % reset (initialize) persistent variables when flag==1
        integrator = 0;
        error_d1 = 0; % _d1 means delayed by one time step
    end
    error = y_c - y; % compute the current error
    integrator = integrator + (Ts/2)*(error + error_d1); % update integr.
    error_d1 = error; % update the error for next time through the loop
    u_unsat = kp*error + ki*integrator;
    u = saturate(u_unsat,low_limit,up_limit);
    if ki~=0
        % integrator anti−windup
        integrator = integrator + Ts/ki * (u - u_unsat);
    end
end

%--------------------------------------------------------------------
% course_with_roll
%   - regulate heading using the roll command
%--------------------------------------------------------------------
function phi_c_sat = ...
    course_with_roll(chi_c, chi, flag, autopilot_param)
    kp = NaN; % TODO  % course_kp
    ki = autopilot_param(4);  % course_ki
    Ts = autopilot_param(20);
    limit = autopilot_param(26);  % phi_max
    phi_c_sat = pi_controller(chi_c,chi,flag,kp,ki,-limit,limit,Ts);
end

%--------------------------------------------------------------------
% roll_with_aileron
%   - regulate roll using aileron
%--------------------------------------------------------------------
function delta_a = roll_with_aileron(phi_c, phi, p, autopilot_param)
    kp = autopilot_param(1);  % roll_kp
    kd = NaN; % TODO  % roll_kd
    delta_a_max = NaN; % TODO
    delta_a = kp*(phi_c-phi) - kd*p;
    delta_a = saturate(delta_a,-delta_a_max,delta_a_max);
end

%--------------------------------------------------------------------
% coordinated_turn_hold
%   - sideslip with rudder
%--------------------------------------------------------------------
function delta_r = sideslip_with_rudder(beta, flag, autopilot_param)
    kp = NaN; % TODO  % sideslip_kp
    ki = autopilot_param(6);  % sideslip_ki
    Ts = autopilot_param(20);
    delta_r_max = autopilot_param(24);
    delta_r = NaN; % TODO (użyć pi_controller, strona 105 w Beard&McLain 2012, tzn. w starym wydniu)
end

%--------------------------------------------------------------------
% pitch_with_elevator
%   - regulate pitch using elevator
%--------------------------------------------------------------------
function delta_e = pitch_with_elevator(theta_c,theta,q,autopilot_param)
    pitch_kp = autopilot_param(9);  % pitch_kp
    pitch_kd = NaN; % TODO  % pitch_kd
    delta_e_max = NaN; % TODO
    delta_e = % TODO controller
    delta_e = % TODO saturate delta_e
end

%--------------------------------------------------------------------
% altitude_with_pitch
%   - regulate altitude using pitch angle
%--------------------------------------------------------------------
function theta_c_sat = altitude_with_pitch(h_c,h,flag,autopilot_param)
    kp = NaN; % TODO  % altitude_kp
    ki = autopilot_param(13);  % altitude_ki
    Ts = NaN; % TODO
    limit = % TODO  % theta_max
    theta_c_sat = % TODO
end

%--------------------------------------------------------------------
% airspeed_with_throttle
%   - regulate airspeed using throttle
%--------------------------------------------------------------------
function delta_t_sat = airspeed_with_throttle(Va_c,Va,flag,autopilot_param)
    kp = autopilot_param(15);  % airspeed_throttle_kp
    ki = % TODO  % airspeed_throttle_ki
    delta_t_trim = autopilot_param(19);  % throttle trim value
    Ts = % TODO
    delta_t_max = autopilot_param(25);
    low_limit = -delta_t_trim;
    up_limit = delta_t_max - delta_t_trim;
    delta_t_sat = delta_t_trim + ....
        pi_controller(Va_c,Va,flag,kp,ki,low_limit,up_limit,Ts);
end
