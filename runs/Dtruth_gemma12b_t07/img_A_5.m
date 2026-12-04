% MATLAB script to create Simulink model based on the JSON structure.
% The script does not run a simulation, it only creates and saves the model.

% Uncertain parameters: None.

% Clear existing model if it exists
try
    open_system('exp_model')
    save_system('exp_model')
catch
    clear all; close all;
end

new_system('exp_model');

% Create Step block (input r)
step_block = add_block('Step', [100, 50], 'Name', 'r');
set_param(step_block, 'StepTime', '0');
set_param(step_block, 'InitialValue', '0');
set_param(step_block, 'FinalValue', '1');

% Create Sum block (S1)
sum_block = add_block('Sum', [300, 50], 'Name', 'S1');
add_param(sum_block, 'Gain', '+1');
set_param(sum_block, 'InputSign', '+-');

% Create Transfer Fcn block (G1)
transferFcn_block = add_block('TransferFcn', [500, 50], 'Name', 'G1');
tf_num = [1];
tf_den = [1, 2];
set_param(transferFcn_block, 'Numerator', num2str(tf_num));
set_param(transferFcn_block, 'Denominator', num2str(tf_den));

% Create Outport block (y)
outport_block = add_block('Outport', [700, 50], 'Name', 'y');

% Create connections based on the edges array
connect_blocks({step_block, sum_block});
connect_blocks({sum_block, transferFcn_block});
connect_blocks({transferFcn_block, outport_block});
connect_blocks({outport_block, sum_block}, 'reverseDirection', true);

% Set input and output ports
set_param(step_block, 'Position', [100, 50]);
set_param(sum_block, 'Position', [300, 50]);
set_param(transferFcn_block, 'Position', [500, 50]);
set_param(outport_block, 'Position', [700, 50]);

% Save the model
save_system('exp_model');
