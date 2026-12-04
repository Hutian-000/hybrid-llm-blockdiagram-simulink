% 構造について: JSONに不足している情報は特にない（uncertain は空）。
% 注: フィードバック y -> S1 の符号は JSON どおり "+"（正帰還）として作成している。

modelName = 'exp_model';

% 同じ名前のモデルが開いていたら保存せずに閉じる
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r: Step ブロック
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 90 80 120]);

% 加算点 S1
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [150 95 170 115]);

% 伝達関数 G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [240 85 320 125]);

% 出力 y: ルートの Outport
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [430 95 460 115]);

% 結線
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(modelName, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(modelName, 'G1/1', 'y/1', 'autorouting', 'on');
% フィードバック: y に入る直前の信号（G1 の出力）から分岐して S1 の2番目の入力へ
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(modelName);
