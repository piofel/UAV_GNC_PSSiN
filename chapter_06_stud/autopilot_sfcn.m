function autopilot_sfcn(block)
    setup(block);
%endfunction

function setup(block)

  % Register the number of ports.
  block.NumInputPorts  = 3;
  block.NumOutputPorts = 2;
  
  % Set up the port properties to be inherited or dynamic.
  block.SetPreCompInpPortInfoToDynamic;
  block.SetPreCompOutPortInfoToDynamic;

  % Override the input port properties.
  block.InputPort(1).DatatypeID  = 0;  % double
  block.InputPort(1).Complexity  = 'Real';
  block.InputPort(2).DatatypeID  = 0;  % double
  block.InputPort(2).Complexity  = 'Real';
  block.InputPort(3).DatatypeID  = 0;  % double
  block.InputPort(3).Complexity  = 'Real';
  
  % Override the output port properties.
  block.OutputPort(1).DatatypeID  = 0; % double
  block.OutputPort(1).Complexity  = 'Real';
  block.OutputPort(2).DatatypeID  = 0; % double
  block.OutputPort(2).Complexity  = 'Real';

  % Register the parameters.
  block.NumDialogPrms     = 1;
  block.DialogPrmsTunable = {'Nontunable'};
  
  % Set up the continuous states.
  block.NumContStates = 0;

  block.InputPort(1).Dimensions        = 19;
  block.InputPort(1).DirectFeedthrough = false;
  block.InputPort(2).Dimensions        = 4;
  block.InputPort(2).DirectFeedthrough = false;
  block.InputPort(3).Dimensions        = 1;
  block.InputPort(3).DirectFeedthrough = false;

  block.OutputPort(1).Dimensions       = 4;
  block.OutputPort(2).Dimensions       = 12;

  % Register the sample times.
  %  [positive_num offset] : Discrete sample time
  Ts = block.DialogPrm(1).Data(20);
  block.SampleTimes = [Ts 0];

  block.SimStateCompliance = 'DefaultSimState';

  % Register methods
  block.RegBlockMethod('PostPropagationSetup',    @DoPostPropSetup);
  block.RegBlockMethod('InitializeConditions',    @InitConditions);  
  block.RegBlockMethod('Outputs',                 @Output);  
  block.RegBlockMethod('Update',                  @Update);

%endfunction

function DoPostPropSetup(block)
  
    block.NumDworks = 0;

%endfunction

function InitConditions(block)

    xhat = block.InputPort(1).Data;
    commands = block.InputPort(2).Data;
    autopilot_param = block.DialogPrm(1).Data;
    pi_init_flag = 1;
    autopilot(xhat,commands,autopilot_param,pi_init_flag);

%endfunction

function Output(block)

    autopilot_param = block.DialogPrm(1).Data;
    commands = block.InputPort(2).Data;
    state_estimator_ready = block.InputPort(3).Data;
    if state_estimator_ready
        xhat = block.InputPort(1).Data;
        pi_init_flag = 0;
        [delta,x_command] = autopilot(xhat,commands,autopilot_param,pi_init_flag);
    else
        delta = [autopilot_param(28:30); autopilot_param(19)]; % u_trim for this case         
        x_command = zeros(12,1);
        x_command(4) = commands(1);  % Va_c
        x_command(3) = commands(2);  % h_c
        x_command(9) = commands(3);  % chi_c
    end
    block.OutputPort(1).Data = delta;
    block.OutputPort(2).Data = x_command;

%endfunction

function Update(block) %#ok<INUSD>
    
%endfunction
