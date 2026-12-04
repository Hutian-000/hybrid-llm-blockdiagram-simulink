close_system('exp_model', 'r'); % 既存モデルがあれば閉じる
exp_model = new_system;

% Step ブロックを追加（入力 r）
step_block = add_block('simulink/Continuous/Step', exp_model, 'r');
set_param(step_block, 'StepTime', '0', 'InitialValue', '0', 'FinalValue', '1');

% Sum ブロックを追加（加算点 S1）
sum_block = add_block('simulink/Continuous/Sum', exp_model, 'S1');
set_param(sum_block, 'Inputs', '+');

% Transfer Fcn ブロックを追加（G1）
tf_block = add_block('simulink/Continuous/Transfer Fcn', exp_model, 'G1');
set_param(tf_block, 'Numerator', '[1]', 'Denominator', '[1 2]');

% Outport ブロックを追加（出力 y）
outport_block = add_block('simulink/Continuous/Outport', exp_model, 'y');
set_param(outport_block, 'Name', 'y');

% 信号線を追加
add_line(exp_model, 'r', 'S1', 1, 1); % r -> S1
add_line(exp_model, 'S1', 'G1', 1, 1); % S1 -> G1
add_line(exp_model, 'G1', 'y', 1, 1); % G1 -> y
add_line(exp_model, 'y', 'S1', 1, 2); % y -> S1 (フィードバック)

% ブロックの位置を設定（重複しないように）
set_param(step_block, 'Position', '[50 50 100 100]');
set_param(sum_block, 'Position', '[200 50 100 100]');
set_param(tf_block, 'Position', '[300 50 100 100]');
set_param(outport_block, 'Position', '[400 50 100 100]');

% モデルを保存
save_system('exp_model');
