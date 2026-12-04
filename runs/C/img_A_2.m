% 構造について: JSONに記載された情報のみでモデルを構成した（補完した情報はない）。
% 注記: 加算点 S1 のフィードバック入力の符号は JSON どおり "+"（正帰還）としている。

modelName = 'exp_model';

% 同名モデルが開いていれば保存せずに閉じる
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r : Step ブロック
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 90 80 120]);

% 加算点 S1 : 入力1 = r (+), 入力2 = y (+)
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [150 90 180 120]);

% 伝達関数 G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [250 80 330 130]);

% 出力 y : ルートの Outport
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [450 95 480 115]);

% 信号線
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(modelName, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(modelName, 'G1/1', 'y/1', 'autorouting', 'on');

% フィードバック: y に入る直前の信号 (G1 出力) から分岐して S1 の入力2へ
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(modelName);
