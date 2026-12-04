clear;
close all;
% 伝達関数 G1: num=[1], den=[1,2] → s+2 の逆数、つまり 1/(s+2)
% 加算点 S1: r に "+"、y に "-" → 通常の単純フィードバック構造
% 出力 y は Outport で出力、フィードバックは y から S1 へ

% モデルを作成
exp_model = new_system('exp_model');

% Step ブロックを追加（入力 r）
step_block = add_block('simulink/Continuous/Step', exp_model, 'r');
set_param(step_block, 'StepTime', '0', 'InitialValue', '0', 'FinalValue', '1');

% Sum ブロックを追加（加算点 S1）
sum_block = add_block('simulink/Math Operations/Sum', exp_model, 'S1');
set_param(sum_block, 'Inputs', '+-');

% Transfer Fcn ブロックを追加（G1）
tf_block = add_block('simulink/Continuous/Transfer Fcn', exp_model, 'G1');
set_param(tf_block, 'Numerator', '[1]', 'Denominator', '[1 2]');

% Outport ブロックを追加（出力 y）
outport_block = add_block('simulink/Sinks/Outport', exp_model, 'y');
set_param(outport_block, 'Name', 'y');

% ブロックの位置を設定（重ならないように）
set_param(step_block, 'Position', '[50 100 100 150]');
set_param(sum_block, 'Position', '[200 100 150 150]');
set_param(tf_block, 'Position', '[350 100 200 150]');
set_param(outport_block, 'Position', '[500 100 250 150]');

% 信号の接続
add_line(exp_model, 'r', 'S1', 1, 1);
add_line(exp_model, 'S1', 'G1', 1, 1);
add_line(exp_model, 'G1', 'y', 1, 1);
add_line(exp_model, 'y', 'S1', 1, 2); % y は S1 の 2 番目の入力ポートに接続

% 保存
save_system('exp_model');
