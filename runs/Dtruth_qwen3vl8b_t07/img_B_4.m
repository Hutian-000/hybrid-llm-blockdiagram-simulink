modelname = 'exp_model';
if is开着('exp_model')
    close_system('exp_model', 'no_save');
end
new_system(modelname);

% Step block for input 'r'
step_block = add_block('simulink/Continuous/Step', [modelname '/r']);
set_param(step_block, 'InitialValue', '0');
set_param(step_block, 'FinalValue', '1');
set_param(step_block, 'StepTime', '0');

% Sum block for 'S1'
sum_block = add_block('simulink/Sum', [modelname '/S1']);
set_param(sum_block, 'Inputs', '+-');

% Transfer function block for 'G1'
tf_block = add_block('simulink/Continuous/Transfer Fcn', [modelname '/G1']);
set_param(tf_block, 'Numerator', '1');
set_param(tf_block, 'Denominator', '1 2');

% Outport block for output 'y'
outport_block = add_block('simulink/Outport', [modelname '/y']);
set_param(outport_block, 'Name', 'y');

% Connect edges
add_line(modelname, 'r', 'S1', 'Line');
add_line(modelname, 'S1', 'G1', 'Line');
add_line(modelname, 'G1', 'y', 'Line');
add_line(modelname, 'y', 'S1', 'Line');

% Set block positions to avoid overlap
set_param(modelname, 'S1', 'Position', [100, 100, 150, 150]);
set_param(modelname, 'G1', 'Position', [200, 100, 250, 150]);
set_param(modelname, 'y', 'Position', [300, 100, 350, 150]);
set_param(modelname, 'r', 'Position', [50, 100, 100, 150]);
set_param(modelname, 'Step', 'Position', [50, 100, 100, 150]);

save_system('exp_model');
