% モデル名
modelName = 'exp_model';

% モデルが存在するか確認し、存在する場合は閉じる
if exist(modelName, 'file') == 2
    open_system(modelName);
    close_system(modelName);
end

% 新しいシステムを作成
new_system(modelName);

% ブロックの作成と配置
% Stepブロック（入力）
stepBlock = add_block('Step', [100, 100], 'Gain');
set_param(stepBlock, 'StepTime', '0');
set_param(stepBlock, 'InitialValue', '0');
set_param(stepBlock, 'FinalValue', '1');

% Transfer Functionブロック（G1）
transferFcnBlock = add_block('TransferFcn', [300, 100], 'Gain');
set_param(transferFcnBlock, 'Numerator', '[1]');
set_param(transferFcnBlock, 'Denominator', '[1 2]');

% Sumブロック（S1）
sumBlock = add_block('Sum', [200, 300], 'Gain');
set_param(sumBlock, 'Vi1', '+');
set_param(sumBlock, 'Vi2', '+');

% Outportブロック（出力 y）
outportBlock = add_block('Outport', [500, 100], 'Gain');
set_param(outportBlock, 'Name', 'y');

% ブロック間の接続
connect(stepBlock, 1, sumBlock, 1);  % r -> S1 (+)
connect(sumBlock, 2, transferFcnBlock, 1); % S1 (+) -> G1
connect(transferFcnBlock, 1, outportBlock, 1); % G1 -> y
connect(outportBlock, 1, sumBlock, 2);  % y -> S1 (+) (フィードバック)

% モデルの保存
save_system(modelName);
