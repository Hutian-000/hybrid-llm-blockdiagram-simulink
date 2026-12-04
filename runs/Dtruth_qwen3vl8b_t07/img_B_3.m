modelname = 'exp_model';
if is开着('exp_model')
    close_system('exp_model', true);
end
new_system(modelname);

% Step block for input r
step_block = add_block('simulink/Continuous/Step', [modelname '/Step']);
set_param(step_block, 'StepTime', '0', 'InitialValue', '0', 'FinalValue', '1');

% Sum block for S1
sum_block = add_block('simulink/Sum', [modelname '/Sum']);
set_param(sum_block, 'Inputs', '+-');

% Transfer function block for G1
tf_block = add_block('simulink/Continuous/Transfer Fcn', [modelname '/Transfer Fcn']);
set_param(tf_block, 'Numerator', '1', 'Denominator', '1 2');

% Outport block for output y
outport_block = add_block('simulink/Output', [modelname '/Outport']);
set_param(outport_block, 'Name', 'y');

% Connect edges
add_line(modelname, 'Step', 'Sum', '1');
add_line(modelname, 'Sum', 'Transfer Fcn', '1');
add_line(modelname, 'Transfer Fcn', 'Outport', '1');
add_line(modelname, 'Outport', 'Sum', '2');

% Set block positions to avoid overlap
set_param([modelname '/Step'], 'Position', '50 50 100 100');
set_param([modelname '/Sum'], 'Position', '150 100 200 150');
set_param([modelname '/Transfer Fcn'], 'Position', '250 100 300 150');
set_param([modelname '/Outport'], 'Position', '350 100 400 150');

% Save model
save_system('exp_model');
