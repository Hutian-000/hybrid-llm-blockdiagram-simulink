close_system('exp_model', 'r');
new_system('exp_model');

% Step ブロックを配置
step_block = add_block('simulink/Continuous/Step', 'exp_model/r');
set_param(step_block, 'InitialValue', '0');
set_param(step_block, 'FinalValue', '1');
set_param(step_block, 'StepTime', '0');

% Sum ブロックを配置
sum_block = add_block('simulink/Math Operations/Sum', 'exp_model/S1');
set_param(sum_block, 'Inputs', '+-');

% Transfer Fcn ブロックを配置
tf_block = add_block('simulink/Continuous/Transfer Fcn', 'exp_model/G1');
set_param(tf_block, 'Numerator', '[1]');
set_param(tf_block, 'Denominator', '[1 2]');

% Outport ブロックを配置
outport_block = add_block('simulink/Continuous/Outport', 'exp_model/y');
set_param(outport_block, 'Name', 'y');

% 信号線を接続
add_line('exp_model', 'r', 'S1', '1');
add_line('exp_model', 'S1', 'G1', '1');
add_line('exp_model', 'G1', 'y', '1');
add_line('exp_model', 'y', 'S1', '2');

% ブロックの位置を設定（重複しないように）
set_param(sum_block, 'Position', '[100 200 200 300]');
set_param(tf_block, 'Position', '[300 200 400 300]');
set_param(outport_block, 'Position', '[500 200 600 300]');
set_param(step_block, 'Position', '[50 200 150 300]');

save_system('exp_model');
