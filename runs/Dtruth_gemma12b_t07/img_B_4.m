% モデル名
modelName = 'exp_model';

% モデルが存在する場合、保存せずに閉じる
if exist(modelName, 'file') == 2
    open_system(modelName);
    close_system(modelName, 'force');
end

% 新しいシステムを作成
new_system(modelName);

% ブロックの作成
% Step ブロック (入力)
stepBlock = add_block('Step', [100, 100], modelName);
set_param(stepBlock, 'StepTime', '0');
set_param(stepBlock, 'InitialValue', '0');
set_param(stepBlock, 'FinalValue', '1');

% Sum ブロック (S1)
sumBlock = add_block('Sum', [300, 100], modelName);
set_param(sumBlock, 'Vi', '+-'); % Inputsの符号

% Transfer Fcn ブロック (G1)
transferFcnBlock = add_block('TransferFcn', [500, 100], modelName);
set_param(transferFcnBlock, 'Numerator', '1');
set_param(transferFcnBlock, 'Denominator', '[1 2]');

% Outport ブロック (出力 y)
outportBlock = add_block('Outport', [700, 100], modelName);
set_param(outportBlock, 'Name', 'y');

% 線路の作成
% r -> S1
add_line(modelName, 'r/1', 'S1/1');
% S1 -> G1
add_line(modelName, 'S1/1', 'G1/1');
% G1 -> y
add_line(modelName, 'G1/1', 'y/1');
% y -> S1 (フィードバック)
add_line(modelName, 'y/1', 'S1/2');

% ブロックの位置調整（重なりを防ぐ）
move_block(stepBlock, [100, 100]);
move_block(sumBlock, [300, 100]);
move_block(transferFcnBlock, [500, 100]);
move_block(outportBlock, [700, 100]);

% モデルを保存
save_system(modelName);
