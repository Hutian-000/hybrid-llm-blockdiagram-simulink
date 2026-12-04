close_system('exp_model', 'rmdir');
new_system('exp_model');
set_param('exp_model', 'SimulationMode', 'normal');

% Add Step block for input r
step_block = add_block('simulink/Continuous/Step', 'exp_model/r');
set_param(step_block, 'StepTime', '0', 'InitialValue', '0', 'FinalValue', '1');

% Add Sum block for S1
sum_block = add_block('simulink/Sum', 'exp_model/S1');
set_param(sum_block, 'Inputs', '+-');

% Add Transfer Fcn block for G1
tf_block = add_block('simulink/Continuous/Transfer Fcn', 'exp_model/G1');
set_param(tf_block, 'Numerator', '[1]', 'Denominator', '[1 2]');

% Add Outport block for output y
outport_block = add_block('simulink/Output', 'exp_model/y');
set_param(outport_block, 'Name', 'y');

% Connect edges
add_line('exp_model', 'r', 'S1', '1');
add_line('exp_model', 'S1', '1', 'G1', '1');
add_line('exp_model', 'G1', '1', 'y', '1');
add_line('exp_model', 'y', '1', 'S1', '2');

% Set block positions to avoid overlap
set_param('exp_model/r', 'Position', '[50 200 100 150]');
set_param('exp_model/S1', 'Position', '[200 200 100 150]');
set_param('exp_model/G1', 'Position', '[300 200 100 150]');
set_param('exp_model/y', 'Position', '[400 200 100 150]');

save_system('exp_model');
