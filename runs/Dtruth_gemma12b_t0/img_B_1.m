% MATLABスクリプト

% モデル名
modelName = 'exp_model';

% 既存のモデルを閉じる (保存せずに)
try
    open_system(modelName);
    close_system(modelName, 0);
catch
end

% 新しいシステムを作成
new_system(modelName);

% Step ブロックを追加
stepBlock = add_block('Step', [100, 100], 'r');
set_param(stepBlock, 'StepTime', '0');
set_param(stepBlock, 'InitialValue', '0');
set_param(stepBlock, 'FinalValue', '1');

% Sum ブロックを追加
sumBlock = add_block('Sum', [300, 100], 'S1');
set_param(sumBlock, 'InputSign', '+-');

% Transfer Fcn ブロックを追加
transferFcnBlock = add_block('TransferFcn', [500, 100], 'G1');
tfNum = [1];
tfDen = [1, 2];
set_param(transferFcnBlock, 'Numerator', num2str(tfNum));
set_param(transferFcnBlock, 'Denominator', num2str(tfDen));

% Outport ブロックを追加
outportBlock = add_block('Outport', [700, 100], 'y');

% エッジを作成
add_line(modelName, 'r', 'S1');
add_line(modelName, 'S1', 'G1');
add_line(modelName, 'G1', 'y');
add_line(modelName, 'y', 'S1');

% フィードバックループの作成 (y から S1 への分岐)
feedbackLine = add_line(modelName, 'y', 'S1');
set_param(feedbackLine, 'BranchingPortOffset', '2'); % y の出力ポートを 2 に設定

% ブロックの位置調整 (必要に応じて微調整してください)
move_block(modelName, stepBlock, [100, 100]);
move_block(modelName, sumBlock, [300, 100]);
move_block(modelName, transferFcnBlock, [500, 100]);
move_block(modelName, outportBlock, [700, 100]);

% モデルを保存
save_system(modelName);
