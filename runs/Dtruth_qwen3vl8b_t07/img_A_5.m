close_system('exp_model', 'r');
new_system('exp_model');

% Step ブロックを追加（入力 r）
step_block = add_block('simulink/Continuous/Step', 'exp_model/r');
set_param(step_block, 'InitialValue', '0');
set_param(step_block, 'FinalValue', '1');
set_param(step_block, 'StepTime', '0');

% Sum ブロックを追加（加算点 S1）
sum_block = add_block('simulink/Math Operations/Sum', 'exp_model/S1');
set_param(sum_block, 'Inputs', '+-'); % "+" は r, "-" は y

% Transfer Fcn ブロックを追加（G1）
tf_block = add_block('simulink/Continuous/Transfer Fcn', 'exp_model/G1');
set_param(tf_block, 'Numerator', '[1]');
set_param(tf_block, 'Denominator', '[1 2]');

% Outport ブロックを追加（出力 y）
outport_block = add_block('simulink/Sinks/Outport', 'exp_model/y');
set_param(outport_block, 'Name', 'y');

% 信号の接続
add_line('exp_model', 'r/1', 'S1/1');
add_line('exp_model', 'S1/2', 'G1/1');
add_line('exp_model', 'G1/1', 'y/1');
add_line('exp_model', 'y/1', 'S1/2');

% ブロックの位置を設定（重ならないように）
set_param('exp_model/S1', 'Position', '[100, 100, 200, 150]');
set_param('exp_model/G1', 'Position', '[250, 100, 350, 150]');
set_param('exp_model/y', 'Position', '[400, 150, 450, 200]');
set_param('exp_model/r', 'Position', '[50, 50, 100, 100]');

save_system('exp_model');
