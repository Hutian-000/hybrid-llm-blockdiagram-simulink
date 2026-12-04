close_system('exp_model', 'r');
new_system('exp_model');
set_param('exp_model', 'SimulationMode', 'normal');

% Create Step block for input r
step_block = add_block('simulink/Continuous/Step', 'exp_model/r');
set_param(step_block, 'StepTime', '0');
set_param(step_block, 'InitialValue', '0');
set_param(step_block, 'FinalValue', '1');

% Create Sum block for S1
sum_block = add_block('simulink/Continuous/Sum', 'exp_model/S1');
set_param(sum_block, 'Inputs', '+-');
set_param(sum_block, 'Signs', '+-');

% Create Transfer Fcn block for G1
tf_block = add_block('simulink/Continuous/Transfer Fcn', 'exp_model/G1');
set_param(tf_block, 'Numerator', '1');
set_param(tf_block, 'Denominator', '1 2');

% Create Outport block for output y
outport_block = add_block('simulink/Continuous/Outport', 'exp_model/y');
set_param(outport_block, 'Name', 'y');

% Connect edges
add_line('exp_model', 'r', 'S1', '1');
add_line('exp_model', 'S1', 'G1', '1');
add_line('exp_model', 'G1', 'y', '1');
add_line('exp_model', 'y', 'S1', '2');

% Set block positions to avoid overlap
set_param('exp_model/r', 'Position', '[50 100 100 150]');
set_param('exp_model/S1', 'Position', '[150 150 100 100]');
set_param('exp_model/G1', 'Position', '[250 100 100 150]');
set_param('exp_model/y', 'Position', '[350 100 100 150]');

save_system('exp_model');
