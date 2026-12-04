modelname = 'exp_model';
if is开着('exp_model')
    close_system('exp_model', 0);
end
new_system(modelname);

% Create Step block for input 'r'
step_block = add_block('simulink/Continuous/Step', [modelname '/r_step']);
set_param(step_block, 'InitialValue', '0');
set_param(step_block, 'FinalValue', '1');
set_param(step_block, 'StepTime', '0');

% Create Sum block for 'S1'
sum_block = add_block('simulink/Sum', [modelname '/S1']);
set_param(sum_block, 'Inputs', '+-');

% Create Transfer Fcn block for 'G1'
transfer_block = add_block('simulink/Transfer Fcn', [modelname '/G1']);
set_param(transfer_block, 'Numerator', '1');
set_param(transfer_block, 'Denominator', '1 2');

% Create Outport block for output 'y'
outport_block = add_block('simulink/Outport', [modelname '/y']);
set_param(outport_block, 'Name', 'y');

% Set block positions to avoid overlap
set_param(step_block, 'Position', '[50 50 100 100]');
set_param(sum_block, 'Position', '[150 50 200 100]');
set_param(transfer_block, 'Position', '[250 50 300 100]');
set_param(outport_block, 'Position', '[350 50 400 100]');

% Connect blocks as per edges
add_line(modelname, 'r_step', 'S1', '1');
add_line(modelname, 'S1', 'G1', '1');
add_line(modelname, 'G1', 'y', '1');
add_line(modelname, 'y', 'S1', '2');

save_system('exp_model');
