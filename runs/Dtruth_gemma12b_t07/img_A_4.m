% MATLABスクリプト

% モデル名
modelName = 'exp_model';

% 既存のモデルを閉じる（保存せずに）
if exist(modelName, 'file') == 2
    open_system(modelName);
    close_system(modelName, 0);
end

% 新しいシステムを作成
new_system(modelName);

% Step ブロック (入力 r)
stepBlock = add_block('Step', [100, 100], 'Gain');
set_param(stepBlock, 'StepTime', '0');
set_param(stepBlock, 'InitialValue', '0');
set_param(stepBlock, 'FinalValue', '1');
add_block('Outport', [300, 100], 'Gain');
set_param(stepBlock, 'Name', 'r');
set_param(get_param(stepBlock, 'Handle'), 'Position', [100, 100, 150, 180]);

% Sum ブロック (S1)
sumBlock = add_block('Sum', [200, 100], 'Gain');
set_param(sumBlock, 'Entries', '+-');
set_param(sumBlock, 'Name', 'S1');
set_param(get_param(sumBlock, 'Handle'), 'Position', [200, 100, 350, 180]);

% Transfer Fcn ブロック (G1)
transferFcnBlock = add_block('TransferFcn', [200, 250], 'Gain');
set_param(transferFcnBlock, 'Numerator', '[1]');
set_param(transferFcnBlock, 'Denominator', '[1 2]');
set_param(transferFcnBlock, 'Name', 'G1');
set_param(get_param(transferFcnBlock, 'Handle'), 'Position', [200, 250, 350, 400]);

% Outport ブロック (y)
outportBlock = add_block('Outport', [300, 250], 'Gain');
set_param(outportBlock, 'Name', 'y');
set_param(get_param(outportBlock, 'Handle'), 'Position', [300, 250, 150, 400]);

% エッジの作成
connect(stepBlock, {'r'}, sumBlock, {'in1'});
connect(sumBlock, {'in2'}, transferFcnBlock, {'num'});
connect(transferFcnBlock, {'y'}, outportBlock, {'out'});

% フィードバックループの作成
feedbackLine = add_block('Sum', [200, 150], 'Gain');
set_param(feedbackLine, 'Entries', '+-');
set_param(feedbackLine, 'Name', ''); %名前なしで良い
set_param(get_param(feedbackLine, 'Handle'), 'Position', [200, 150, 350, 230]);

connect(outportBlock, {'out'}, feedbackLine, {'in2'});
connect(feedbackLine, {'in1'}, sumBlock, {'in2'});


% モデルの保存
save_system(modelName);

% % シミュレーションの実行 (必要に応じて)
% sim('exp_model');
