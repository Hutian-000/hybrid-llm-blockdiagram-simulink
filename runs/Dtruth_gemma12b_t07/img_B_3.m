% MATLABスクリプト

% モデル名の定義
modelName = 'exp_model';

% モデルが存在する場合、保存せずに閉じる
if exist(modelName, 'file') == 2
    open_system(modelName);
    saveas(findobj('Type','blockdiagram'),'exp_model.mdl'); % 保存を促す
    close_system(modelName,0);
end

% 新しいシステムを作成
new_system(modelName);

% Stepブロックの作成と設定
stepBlock = add_block('Step', [100, 100], 'Gain');
set_param(stepBlock, 'StepTime', '0');
set_param(stepBlock, 'InitialValue', '0');
set_param(stepBlock, 'FinalValue', '1');
add_block('Sum', [300, 100]);
sumS1 = findobj('Type','blockdiagram');

% Sumブロックの作成と設定 (S1)
sumBlock = add_block('Sum', [300, 100], 'Gain');
set_param(sumBlock, 'InputSign', '+-');

% Transfer Function ブロックの作成と設定 (G1)
tfBlock = add_block('TransferFcn', [500, 100], 'Gain');
set_param(tfBlock, 'Numerator', '[1]');
set_param(tfBlock, 'Denominator', '[1 2]');

% Outportブロックの作成と設定 (y)
outportBlock = add_block('Outport', [700, 100], 'Gain');
set_param(outportBlock, 'Name', 'y');

% ブロック間の接続
connect_blocks({stepBlock, sumBlock},'r'); % Step -> Sum
connect_blocks({sumBlock, tfBlock},'s');   % Sum -> TransferFcn
connect_blocks({tfBlock, outportBlock},'y'); % TransferFcn -> Outport

% フィードバックループの作成
feedbackLine = add_block('Sum', [300, 250], 'Gain');
set_param(feedbackLine, 'InputSign', '+-');
connect_blocks({outportBlock, feedbackLine},'y'); % Output -> Sum (フィードバック)
connect_blocks({feedbackLine, sumBlock},{1,2});%Sum -> Sum

% 入力信号の接続 (r)
inputPort = add_block('Input', [100, 250], 'Gain');
set_param(inputPort, 'Name', 'r');
connect_blocks({inputPort, stepBlock},'s'); % Input -> Step

% モデルを保存
saveas(findobj('Type','blockdiagram'),modelName);
