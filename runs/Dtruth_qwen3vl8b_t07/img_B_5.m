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
sum_block = add_block('simulink/Signal Math/Sum', [modelname '/S1']);
set_param(sum_block, 'Inputs', '+-');
set_param(sum_block, 'Sign', '+-');

% Create Transfer Function block for 'G1'
tf_block = add_block('simulink/Continuous/Transfer Fcn', [modelname '/G1']);
set_param(tf_block, 'Numerator', '1');
set_param(tf_block, 'Denominator', '1 2');

% Create Outport block for output 'y'
outport_block = add_block('simulink/Sources/Outport', [modelname '/y']);
set_param(outport_block, 'Name', 'y');

% Set block positions to avoid overlap
set_param([modelname '/r_step'], 'Position', '100 100 200 200');
set_param([modelname '/S1'], 'Position', '300 150 400 250');
set_param([modelname '/G1'], 'Position', '500 150 600 250');
set_param([modelname '/y'], 'Position', '700 150 800 250');

% Connect blocks according to edges
add_line(modelname, 'r_step/1', 'S1/1');
add_line(modelname, 'S1/2', 'G1/1');
add_line(modelname, 'G1/2', 'y/1');
add_line(modelname, 'y/1', 'S1/2');

% Save the model
save_system('exp_model');
