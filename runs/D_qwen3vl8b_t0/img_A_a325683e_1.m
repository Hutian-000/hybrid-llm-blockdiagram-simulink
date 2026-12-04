close_system('exp_model', 'r');
new_system('exp_model');
set_param('exp_model', 'SimulationMode', 'normal');

% Step block for input 'r'
add_block('simulink/Continuous/Step', 'exp_model/r');
set_param('exp_model/r', 'StepTime', '0');
set_param('exp_model/r', 'InitialValue', '0');
set_param('exp_model/r', 'FinalValue', '1');

% Sum block for S1
add_block('simulink/Continuous/Sum', 'exp_model/S1');
set_param('exp_model/S1', 'Inputs', '+');

% Transfer function block for G1
add_block('simulink/Continuous/Transfer Fcn', 'exp_model/G1');
set_param('exp_model/G1', 'Numerator', '[1]');
set_param('exp_model/G1', 'Denominator', '[1 2]');

% Outport block for output 'y'
add_block('simulink/Continuous/Outport', 'exp_model/y');
set_param('exp_model/y', 'Name', 'y');

% Connect edges
add_line('exp_model', 'r', 'S1', '1');
add_line('exp_model', 'S1', '1', 'G1', '1');
add_line('exp_model', 'G1', '1', 'y', '1');
add_line('exp_model', 'y', '1', 'S1', '2');

% Set block positions to avoid overlap
set_param('exp_model/r', 'Position', '[50 100 100 150]');
set_param('exp_model/S1', 'Position', '[150 100 200 150]');
set_param('exp_model/G1', 'Position', '[250 100 300 150]');
set_param('exp_model/y', 'Position', '[350 100 400 150]');

save_system('exp_model');
