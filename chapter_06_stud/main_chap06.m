clc
close all

%{
    Dependencies:
        rotation_matrix.m
        draw_aircraft.m
        xadec_postproc_ms.m
        make_initial_state.m
        make_nominal_flight_parameters.m
        make_uav_parameters.m
        airflow_sfcn.mexw64
        forces_moments_sfcn.mexw64
        uav_dynamics_csfcn.mexw64
        wind_ned.m
        uav_trim.m
        make_wind_parameters.m
        compute_uav_tf_model.m
        compute_uav_ss_model.m
        unwrap_angle_from_180.m
        autopilot_sfcn.m
        autopilot.m
        true_states.m
%}

clearvars

Ts = 0.01;
stop_time = 50;
trim_sim_mdl = 'uav_trim_02_sim';
n_sim = 1;
enable_aircraft_view = 1;

make_initial_state
make_nominal_flight_parameters
uav_param = make_uav_parameters();
make_wind_parameters
uav_trim
compute_uav_tf_model

%----------roll loop-------------
zeta_phi = NaN; % TODO
wn_phi = NaN; % TODO
roll_kp = NaN; % TODO
roll_kd = (2*zeta_phi*wn_phi-a_phi1)/a_phi2;

%----------course loop-------------
W_chi = NaN; % TODO
zeta_chi = NaN; % TODO
wn_chi = wn_phi / W_chi;
course_kp = NaN; % TODO
course_ki = NaN; % TODO

%----------sideslip loop-------------
sideslip_kp = NaN; % TODO
sideslip_ki = 0;

%----------yaw damper-------------
yaw_damper_kp = NaN;  % skip
yaw_damper_tau_r = NaN;  % skip

%----------pitch loop-------------
zeta_theta = NaN; % TODO
wn_theta = NaN; % TODO
pitch_kp = NaN; % TODO
pitch_kd = NaN; % TODO
K_theta_DC = NaN; % TODO

%----------altitude loop-------------
W_h = NaN; % TODO
zeta_h = NaN; % TODO
wn_h = wn_theta/W_h;
altitude_kp = NaN; % TODO;
altitude_ki = NaN; % TODO

%---------airspeed hold using throttle---------------
wn_V = NaN; % TODO
zeta_V = NaN; % TODO
airspeed_throttle_kp = NaN; % TODO
airspeed_throttle_ki = NaN; % TODO

%---------airspeed hold using pitch---------------
airspeed_pitch_kp = NaN; % skip
airspeed_pitch_ki = NaN; % skip

%---------autopilot parameters vector---------------
autopilot_param = NaN(128,1);

% autopilotParams(1:18) - PID autpilot parameters
autopilot_param(1) = roll_kp;
autopilot_param(2) = roll_kd;
autopilot_param(3) = course_kp;
autopilot_param(4) = course_ki;
autopilot_param(5) = sideslip_kp;
autopilot_param(6) = sideslip_ki;
autopilot_param(7) = yaw_damper_kp;
autopilot_param(8) = yaw_damper_tau_r;
autopilot_param(9) = pitch_kp;
autopilot_param(10) = pitch_kd;
autopilot_param(11) = K_theta_DC;
autopilot_param(12) = altitude_kp;
autopilot_param(13) = altitude_ki;
autopilot_param(14) = 15; % altitude_zone
autopilot_param(15) = airspeed_throttle_kp;
autopilot_param(16) = airspeed_throttle_ki;
autopilot_param(17) = airspeed_pitch_kp;
autopilot_param(18) = airspeed_pitch_ki;

% autopilotParams(19:30) - common autpilot parameters
autopilot_param(19) = u_trim(4);  % throttle trim value
autopilot_param(20) = Ts;
autopilot_param(21) = NaN;  % obsolete - formerly autopilotType
autopilot_param(22) = deg2rad(45);  % delta_e_max
autopilot_param(23) = deg2rad(45);  % delta_a_max
autopilot_param(24) = deg2rad(45);  % delta_r_max
autopilot_param(25) = 1;            % delta_t_max
autopilot_param(26) = deg2rad(90);  % phi_max
autopilot_param(27) = deg2rad(30);  % theta_max
autopilot_param(28) = u_trim(1);  % elevator trim value
autopilot_param(29) = u_trim(2);  % aileron trim value
autopilot_param(30) = u_trim(3);  % rudder trim value

% autopilotParams(31:35) - altitude-control state machine
autopilot_param(31) = 10;  % h_take_off
autopilot_param(32) = deg2rad(30);  % theta_take_off
autopilot_param(33) = 0;  % altitude state machine on/off (0/1)

% autopilotParams(61:99) - fake state estimator parameters
autopilot_param(61:79) = 0; % 0.008 * [ones(1,4) repmat(2e-4,1,8) ones(1,3) repmat(2e-4,1,4)]';  % fake state estimator noise power
autopilot_param(80) = 1*Ts; % 0.4;  % fake state estimator delay
autopilot_param(81:99) = 3*n_sim + [1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19]';  % fake state estimator noise seeds

mdl = 'uav_sim_chap06';
open_system(mdl)
simIn = Simulink.SimulationInput(mdl);
simIn = setModelParameter(simIn,"StopTime",num2str(stop_time));

tic
for i=1:n_sim
    gusts_seeds = gusts_param(7:9) + (i-1)*[3 3 3];
    gusts_seeds_str = strcat('[', strjoin(string(gusts_seeds)), ']');
    set_param([mdl,'/Wind/Gusts Band-Limited White Noise'], 'Seed', gusts_seeds_str);

    simout = sim(simIn,"UseFastRestart","on");   

    disp(strcat('Finished simulation #',num2str(i)));
end
toc

clearvars -except simout x0 x_trim u_trim uav_param autopilot_param
