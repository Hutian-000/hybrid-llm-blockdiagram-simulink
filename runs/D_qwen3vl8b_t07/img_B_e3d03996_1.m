close_system('exp_model', 'r');
new_system('exp_model');
set_param('exp_model', 'Name', 'exp_model');

% Add Step block for input r
step_block = add_block('simulink/Continuous/Step', 'exp_model/r');
set_param(step_block, 'StepTime', '0');
set_param(step_block, 'InitialValue', '0');
set_param(step_block, 'FinalValue', '1');

% Add Sum block for S1
sum_block = add_block('simulink/Math Operations/Sum', 'exp_model/S1');
set_param(sum_block, 'Inputs', '+-');
set_param(sum_block, 'Signs', '+-');

% Add Transfer Fcn block for G1
tf_block = add_block('simulink/Continuous/Transfer Fcn', 'exp_model/G1');
set_param(tf_block, 'Numerator', '[1]');
set_param(tf_block, 'Denominator', '[1 2]');

% Add Outport block for output y
outport_block = add_block('simulink/Sinks/Outport', 'exp_model/y');
set_param(outport_block, 'Name', 'y');

% Connect edges
add_line('exp_model', 'r', 'S1', '1');
add_line('exp_model', 'S1', 'G1', '1');
add_line('exp_model', 'G1', 'y', '1');
add_line('exp_model', 'y', 'S1', '2');

% Set block positions to avoid overlap
set_param(sum_block, 'Position', '[100 100 200 200]');
set_param(tf_block, 'Position', '[300 100 400 200]');
set_param(outport_block, 'Position', '[500 100 600 200]');
set_param(step_block, 'Position', '[100 300 200 400]');

save_system('exp_model');
