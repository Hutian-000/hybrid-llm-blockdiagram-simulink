% 構造に関する注記:
% - JSONの "uncertain" は空で、構造上の不足情報はなし。
% - Stepブロックのサンプル時間、ソルバー設定、停止時間はJSONに記載がないため、既定値のままとする。

modelName = 'exp_model';

% 同じ名前のモデルが開いていれば保存せずに閉じる
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r : Step ブロック
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [40 95 70 125]);

% 加算点 S1 : 入力1 = r (+), 入力2 = y (-)
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '+-', 'IconShape', 'round', ...
    'Position', [130 95 160 125]);

% 伝達関数 G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [220 87 310 133]);

% 出力 y : ルートの Outport
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [420 103 450 117]);

% 結線
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(modelName, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(modelName, 'G1/1', 'y/1', 'autorouting', 'on');
% フィードバック: y に入る直前の信号 (G1 の出力) から分岐して S1 の第2入力へ
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');

% 現在のフォルダに保存（シミュレーションは実行しない）
save_system('exp_model');
