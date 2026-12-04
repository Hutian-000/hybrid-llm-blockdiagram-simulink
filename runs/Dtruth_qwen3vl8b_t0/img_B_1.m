modelname = 'exp_model';
if isdeployed
    error('This script must be run in a local MATLAB session.');
end

% Check if model exists and close it
if exist(modelname, 'file')
    close_system(modelname, true);
end

% Create new model
new_system(modelname);

% Add Step block for input r
step_block = add_block('simulink/Continuous/Step', [modelname '/r_step']);
set_param(step_block, 'InitialValue', '0', 'FinalValue', '1', 'StepTime', '0');

% Add Sum block for S1
sum_block = add_block('simulink/Sum', [modelname '/S1']);
set_param(sum_block, 'Inputs', '+-');

% Add Transfer Fcn block for G1
tf_block = add_block('simulink/Transfer Fcn', [modelname '/G1']);
set_param(tf_block, 'Numerator', '1', 'Denominator', '1 2');

% Add Outport block for output y
outport_block = add_block('simulink/Outport', [modelname '/y']);
set_param(outport_block, 'Name', 'y');

% Connect blocks according to edges
% r -> S1
add_line(modelname, 'r_step/1', 'S1/1');
% S1 -> G1
add_line(modelname, 'S1/1', 'G1/1');
% G1 -> y
add_line(modelname, 'G1/1', 'y/1');
% y -> S1 (feedback)
add_line(modelname, 'y/1', 'S1/2');

% Set block positions to avoid overlap
set_param([modelname '/r_step'], 'Position', '[50 50 100 100]');
set_param([modelname '/S1'], 'Position', '[150 50 100 100]');
set_param([modelname '/G1'], 'Position', '[250 50 100 100]');
set_param([modelname '/y'], 'Position', '[350 50 100 100]');

% Save the model
save_system('exp_model');
