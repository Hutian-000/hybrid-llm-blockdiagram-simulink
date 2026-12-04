% MATLABスクリプト

% モデル名
modelName = 'exp_model';

% 既存のモデルを閉じる (保存せずに)
if exist(modelName, 'file') == 2
    open_system(modelName);
    close_system(modelName, 0); % 保存せずに閉じる
end

% 新しいシステムを作成
new_system(modelName);

% 入力ポートの作成
inputPortHandle = add_block('simulink/sources/step', 'r');
set_param(inputPortHandle, 'StepTime', '0');
set_param(inputPortHandle, 'InitialValue', '0');
set_param(inputPortHandle, 'FinalValue', '1');

% 出力ポートの作成
outputPortHandle = add_block('simulink/sinks/outport', 'y');

% Sum ブロック S1 の作成
sumBlockHandle = add_block('simulink/mathoperations/add', 'S1');

% Transfer Fcn ブロック G1 の作成
transferFcnBlockHandle = add_block('simulink/controlsystems/transferfn', 'G1');
set_param(transferFcnBlockHandle, 'Numerator', '1');
set_param(transferFcnBlockHandle, 'Denominator', '[1 2]');

% エッジの接続
connect_blocks({inputPortHandle, sumBlockHandle}, {'r'}, {'S1'});
connect_blocks({sumBlockHandle, transferFcnBlockHandle}, {'S1'}, {'G1'});
connect_blocks({transferFcnBlockHandle, outputPortHandle}, {'y'}, {'y'});

% フィードバックループの作成 (y から S1 へ)
feedbackLine = add_block('simulink/utilities/branch', 'Feedback');
connect_blocks({outputPortHandle, feedbackLine}, {'y'}, {'S1'});



% ブロックの位置調整（重なり防止）
set(inputPortHandle, 'Position', [50 250 150 300]);
set(sumBlockHandle, 'Position', [250 250 150 300]);
set(transferFcnBlockHandle, 'Position', [450 250 150 300]);
set(outputPortHandle, 'Position', [650 250 150 300]);
set(feedbackLine, 'Position',[600 250 600 300]); %フィードバックループの配置

% モデルの保存
save_system('exp_model');
