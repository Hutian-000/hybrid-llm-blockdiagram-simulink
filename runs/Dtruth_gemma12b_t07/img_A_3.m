% モデル名
modelName = 'exp_model';

% 既存のモデルを閉じる（保存せずに）
try
    open_system(modelName);
    close_system(modelName, 0);
catch
end

% 新しいシステムを作成
new_system(modelName);

% Step ブロック (入力 r)
stepBlock = add_block('Step', [100, 100], 'r');
set_param(stepBlock, 'StepTime', '0');
set_param(stepBlock, 'InitialValue', '0');
set_param(stepBlock, 'FinalValue', '1');

% Sum ブロック (S1)
sumBlock = add_block('Sum', [300, 100], 'S1');
set_param(sumBlock, 'InputLabels', {'r','y'});
set_param(sumBlock, 'ShowLabelPort',{'off','on'});

% Transfer Fcn ブロック (G1)
transferFcnBlock = add_block('TransferFcn', [500, 100], 'G1');
set_param(transferFcnBlock, 'Numerator', '[1]');
set_param(transferFcnBlock, 'Denominator', '[1 2]');

% Outport ブロック (y)
outportBlock = add_block('Outport', [700, 100], 'y');

% エッジの作成
add_line(modelName, 'r', 'S1');
add_line(modelName, 'S1', 'G1');
add_line(modelName, 'G1', 'y');
add_line(modelName, 'y', 'S1');

% フィードバックループの作成 (y -> S1)
feedbackLine = add_line(modelName, 'y', 'S1');
set_param(feedbackLine, 'BranchingPoints', {'s'});


% ブロックの位置調整（必要に応じて）
move_block(modelName, stepBlock, [100, 100]);
move_block(modelName, sumBlock, [300, 100]);
move_block(modelName, transferFcnBlock, [500, 100]);
move_block(modelName, outportBlock, [700, 100]);


% モデルを保存
save_system(modelName);

% 不確実な点:
% - ブロックのパラメータ (例: Step time, Initial value, Final value) のデフォルト値は、JSON に明示的に記述されていない。
% - ブロックの位置は、手動で調整する必要がある場合がある。
