% 足りない情報: 特になし（JSONの構造をそのまま使用）。
% 注記: 加算点 S1 のフィードバック入力の符号は、JSONの指定どおり "+"（正帰還）としている。

modelName = 'exp_model';

if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r: Step
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [40 90 80 130]);

% 加算点 S1: 入力順 r(+), y(+)
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [150 95 180 125]);

% 伝達関数 G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [250 85 350 135]);

% 出力 y: ルートの Outport
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [450 100 480 120]);

% 配線
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(modelName, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(modelName, 'G1/1', 'y/1', 'autorouting', 'on');
% フィードバック: y に入る直前の信号（G1 の出力）から分岐して S1 の2番目の入力へ
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system('exp_model');
