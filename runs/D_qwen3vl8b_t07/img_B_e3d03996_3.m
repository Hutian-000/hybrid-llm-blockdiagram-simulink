close_system('exp_model', 'r'); % 既存モデルがあれば閉じる
exp_model = new_system('exp_model');

% Step ブロックを r として追加
stepBlock = add_block('simulink/Continuous/Step', exp_model, 'r');
set_param(stepBlock, 'InitialValue', '0', 'FinalValue', '1', 'StepTime', '0');

% Outport ブロックを y として追加
outportBlock = add_block('simulink/Sinks/Outport', exp_model, 'y');
set_param(outportBlock, 'Name', 'y');

% Transfer Fcn ブロック G1 を追加
transferBlock = add_block('simulink/Continuous/Transfer Fcn', exp_model, 'G1');
set_param(transferBlock, 'Numerator', '1', 'Denominator', '1 2');

% Sum ブロック S1 を追加
sumBlock = add_block('simulink/Math Operations/Sum', exp_model, 'S1');
set_param(sumBlock, 'Inputs', '+-');

% 信号の接続
add_edge(exp_model, 'r', 'S1', '1');
add_edge(exp_model, 'S1', 'G1', '1');
add_edge(exp_model, 'G1', 'y', '1');
add_edge(exp_model, 'y', 'S1', '2');

% ブロックの位置を設定（重ならないように）
set_param(stepBlock, 'Position', '[50 50 100 100]');
set_param(outportBlock, 'Position', '[500 200 100 100]');
set_param(transferBlock, 'Position', '[250 100 100 100]');
set_param(sumBlock, 'Position', '[200 200 100 100]');

save_system('exp_model');
