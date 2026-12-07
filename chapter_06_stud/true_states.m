function xhat = true_states(x,wind_ned,airflow,chihat_prev)
%
% fake state estimation for mavsim
%   - this function will be replaced with a state estimator in a later
%   chapter.
%
% Outputs are:
%   pnhat    - estimated North position 
%   pehat    - estimated East position
%   hhat     - estimated altitude
%   Vahat    - estimated airspeed
%   alphahat - estimated angle of attack
%   betahat  - estimated sideslip angle
%   phihat   - estimated roll angle
%   thetahat - estimated pitch angel
%   chihat   - estimated course
%   phat     - estimated roll rate
%   qhat     - estimated pitch rate
%   rhat     - estimated yaw rate
%   Vghat    - estimated ground speed
%   wnhat    - estimate of North wind
%   wehat    - estimate of East wind
%   psihat   - estimate of heading angle
%   bxhat    - estimate of x-gyro bias
%   byhat    - estimate of y-gyro bias
%   bzhat    - estimate of z-gyro bias
% 

    % process inputs
    pn       = x(1);  % inertial North position
    pe       = x(2);  % inertial East position
    h        = NaN; % TODO % altitude
    phi      = x(7);  % roll angle
    theta    = x(8);  % pitch angle
    psi      = x(9);  % yaw angle
    p        = x(10); % body frame roll rate
    q        = NaN; % TODO % body frame pitch rate
    r        = x(12); % body frame yaw rate

    Va       = airflow(1);  % airspeed
    alpha    = airflow(2);  % angle of attack
    beta     = NaN; % TODO  % sideslip angle
    
    wn       = wind_ned(1);  % wind North
    we       = NaN; % TODO  % wind East
    
    % estimate states (using real state data)
    pnhat    = pn;
    pehat    = pe;
    hhat     = h;
    Vahat    = Va;
    alphahat = alpha;
    betahat  = beta;
    phihat   = phi;
    thetahat = theta;
    chihat   = NaN; % TODO (obliczyć na podstawie Va, psi, wn i we)
    chihat = unwrap_angle(chihat, chihat_prev);
    phat     = p;
    qhat     = q;
    rhat     = r;
    Vghat    = NaN; % TODO
    wnhat    = wn;
    wehat    = we;
    psihat   = psi;
    bxhat    = 0;
    byhat    = 0;
    bzhat    = 0;
    
    xhat = [...
        pnhat;...       % 1
        pehat;...       % 2
        hhat;...        % 3
        Vahat;...       % 4
        alphahat;...    % 5
        betahat;...     % 6
        phihat;...      % 7
        thetahat;...    % 8
        chihat;...      % 9
        phat;...        % 10
        qhat;...        % 11
        rhat;...        % 12
        Vghat;...       % 13
        wnhat;...       % 14
        wehat;...       % 15
        psihat;...      % 16
        bxhat;...       % 17
        byhat;...       % 18
        bzhat;...       % 19
        ];
    
end
