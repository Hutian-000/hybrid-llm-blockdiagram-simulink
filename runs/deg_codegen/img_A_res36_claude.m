% 構造に関する注意（JSONの "uncertain" より。勝手に補っていません）:
% - 画像の解像度が低く、伝達関数 G1 の係数（1/(s+2) と読んだ）が正確に読み取れない
% - フィードバック側の加算点 S1 の符号が判読できず、'-' は推測
% - 入力側の符号 '+' もかすかにしか見えない
% 上記は JSON の値（G1 = 1/(s+2)、S1 の符号 "+-"）をそのまま使っています。

modelName = 'exp_model';

if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r : Step
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 95 80 125]);

% 加算点 S1 : 入力1 = r (+), 入力2 = y (-)
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '+-', 'IconShape', 'round', ...
    'Position', [150 95 180 125]);

% 伝達関数 G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [250 85 350 135]);

% 出力 y : ルートの Outport
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [470 100 500 120]);

% 配線
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(modelName, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(modelName, 'G1/1', 'y/1', 'autorouting', 'on');

% フィードバック: y に入る直前の信号（G1 の出力）から分岐して S1 の入力2へ
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(modelName);
