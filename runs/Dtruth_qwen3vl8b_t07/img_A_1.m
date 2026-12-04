modelname = 'exp_model';
if isdeployed
    error('This script must be run in a non-deployed environment.');
end

% Check if model already exists and close it
if is开着('exp_model')
    close_system('exp_model', true);
end

% Create new model
new_system(modelname);

% Add Step block for input r
stepBlock = add_block('simulink/Continuous/Step', [modelname '/r_step']);
set_param(stepBlock, 'StepTime', '0', 'InitialValue', '0', 'FinalValue', '1');

% Add Sum block for S1
sumBlock = add_block('simulink/Continuous/Sum', [modelname '/S1']);
set_param(sumBlock, 'Inputs', '+');

% Add Transfer Fcn block for G1
tfBlock = add_block('simulink/Continuous/Transfer Fcn', [modelname '/G1']);
set_param(tfBlock, 'Numerator', '1', 'Denominator', '1 2');

% Add Outport block for output y
outportBlock = add_block('simulink/Continuous/Outport', [modelname '/y']);
set_param(outportBlock, 'Name', 'y');

% Connect blocks according to edges
add_line(modelname, 'r_step', 'S1', '1');
add_line(modelname, 'S1', 'G1', '1');
add_line(modelname, 'G1', 'y', '1');
add_line(modelname, 'y', 'S1', '2');

% Set Sum block inputs to match signs: "+"
set_param(sumBlock, 'Inputs', '+');

% Set block positions to avoid overlap
set_param([modelname '/r_step'], 'Position', '[50 50 100 100]');
set_param([modelname '/S1'], 'Position', '[150 50 100 100]');
set_param([modelname '/G1'], 'Position', '[250 50 100 100]');
set_param([modelname '/y'], 'Position', '[350 50 100 100]');

% Save model
save_system('exp_model');
