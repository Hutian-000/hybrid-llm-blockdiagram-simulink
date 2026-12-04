% MATLABスクリプト

% モデル名
modelName = 'exp_model';

% 既存のモデルを閉じる (保存せずに)
try
    open_system(modelName);
    close_system(modelName, 0);
catch
    % モデルが存在しない場合は無視
end

% 新しいシステムを作成
new_system(modelName);

% 入力 r を作成
stepBlock = add_block('Step', [100, 100], 'r');
set_param(stepBlock, 'StepTime', '0');
set_param(stepBlock, 'InitialValue', '0');
set_param(stepBlock, 'FinalValue', '1');

% 出力 y を作成
outportBlock = add_block('Outport', [500, 100], 'y');

% 加算点 S1 を作成
sumBlock = add_block('Sum', [300, 200], 'S1');
set_param(sumBlock, 'InputSign', '+-'); % Inputs: r(+), y(+)

% 伝達関数 G1 を作成
transferFcnBlock = add_block('TransferFcn', [400, 350], 'G1');
tfNum = [1];
tfDen = [1, 2];
set_param(transferFcnBlock, 'Numerator', num2str(tfNum));
set_param(transferFcnBlock, 'Denominator', num2str(tfDen));

% エッジを作成
add_line('r', stepBlock, sumBlock);
add_line('S1', sumBlock, transferFcnBlock);
add_line('G1', transferFcnBlock, outportBlock);

% フィードバックループを作成
feedbackLine = add_line('y', outportBlock, sumBlock);
set(get(feedbackLine, 'DstPort'), 'R'); % Destination portを右に設定
set(get(feedbackLine, 'SrcPort'), 'L'); % Source portを左に設定

% ブロックの位置調整 (必要に応じて)
move_block(stepBlock, [100, 100]);
move_block(outportBlock, [500, 100]);
move_block(sumBlock, [300, 200]);
move_block(transferFcnBlock, [400, 350]);

% モデルを保存
save_system(modelName);
