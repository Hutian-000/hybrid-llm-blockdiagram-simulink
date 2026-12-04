close_system('exp_model', 'r');
new_system('exp_model');

% Step block for input r
add_block('Simulink/Continuous/Step', 'exp_model/r', 'Step');
set_param('exp_model/r', 'InitialValue', '0', 'FinalValue', '1', 'StepTime', '0');

% Sum block for S1
add_block('Simulink/Continuous/Sum', 'exp_model/S1', 'Sum');
set_param('exp_model/S1', 'Inputs', '+-');

% Transfer function block G1
add_block('Simulink/Continuous/Transfer Fcn', 'exp_model/G1', 'Transfer Fcn');
set_param('exp_model/G1', 'Numerator', '[1]', 'Denominator', '[1 2]');

% Outport block for output y
add_block('Simulink/Continuous/Outport', 'exp_model/y', 'Outport');
set_param('exp_model/y', 'Name', 'y');

% Connect edges
add_line('exp_model', 'r', 'S1', '1');
add_line('exp_model', 'S1', '1', 'G1', '1');
add_line('exp_model', 'G1', '1', 'y', '1');
add_line('exp_model', 'y', '1', 'S1', '2');

% Set block positions to avoid overlap
set_param('exp_model/r', 'Position', '[50 100 100 150]');
set_param('exp_model/S1', 'Position', '[150 120 100 150]');
set_param('exp_model/G1', 'Position', '[250 100 100 150]');
set_param('exp_model/y', 'Position', '[350 120 100 150]');

save_system('exp_model');
