close_system('exp_model', 'r');
new_system('exp_model');

% Step ブロックを追加（入力 r）
step_block = add_block('simulink/Continuous/Step', 'exp_model/r');
set_param(step_block, 'InitialValue', '0', 'FinalValue', '1', 'StepTime', '0');

% Outport ブロックを追加（出力 y）
outport_block = add_block('simulink/Sinks/Outport', 'exp_model/y');
set_param(outport_block, 'Name', 'y');

% Transfer Fcn ブロックを追加（G1）
tf_block = add_block('simulink/Continuous/Transfer Fcn', 'exp_model/G1');
set_param(tf_block, 'Numerator', '1', 'Denominator', '1 2');

% Sum ブロックを追加（S1）
sum_block = add_block('simulink/Continuous/Sum', 'exp_model/S1');
set_param(sum_block, 'Inputs', '+ +');

% 信号の接続
add_line('exp_model', 'r', 'S1', 1);
add_line('exp_model', 'S1', 1, 'G1', 1);
add_line('exp_model', 'G1', 1, 'y', 1);
add_line('exp_model', 'y', 1, 'S1', 2);

% ブロックの位置を設定（重ならないように）
set_param('exp_model/r', 'Position', '[50 100 100 150]');
set_param('exp_model/S1', 'Position', '[200 150 150 200]');
set_param('exp_model/G1', 'Position', '[350 150 200 250]');
set_param('exp_model/y', 'Position', '[500 150 100 200]');

save_system('exp_model');
