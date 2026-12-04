close_system('exp_model', 'r');
new_system('exp_model');

% Step ブロックを配置
step_block = add_block('simulink/Continuous/Step', 'exp_model/r');
set_param(step_block, 'InitialValue', '0');
set_param(step_block, 'FinalValue', '1');
set_param(step_block, 'StepTime', '0');

% Outport ブロックを配置
outport_block = add_block('simulink/Sources/Outport', 'exp_model/y');
set_param(outport_block, 'Name', 'y');

% Transfer Fcn ブロックを配置
tf_block = add_block('simulink/Continuous/Transfer Fcn', 'exp_model/G1');
set_param(tf_block, 'Numerator', '[1]');
set_param(tf_block, 'Denominator', '[1 2]');

% Sum ブロックを配置
sum_block = add_block('simulink/Math Operations/Sum', 'exp_model/S1');
set_param(sum_block, 'Inputs', '+');

% 信号の接続
add_line('exp_model', 'r', 'S1', 1);
add_line('exp_model', 'S1', 'G1', 1);
add_line('exp_model', 'G1', 'y', 1);
add_line('exp_model', 'y', 'S1', 2);

% ブロックの位置を設定（重複しないように配置）
set_param('exp_model/r', 'Position', '[50 200 100 100]');
set_param('exp_model/S1', 'Position', '[200 200 100 100]');
set_param('exp_model/G1', 'Position', '[300 200 100 100]');
set_param('exp_model/y', 'Position', '[400 200 100 100]');

% 保存
save_system('exp_model');
