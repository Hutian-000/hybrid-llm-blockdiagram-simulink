% 注意（JSONの情報について）:
% - 加算点 S1 の2番目の入力は "y" から符号 "+" で入っている（正帰還）。JSONのとおり "++" とし、符号は補っていない。
% - edges では "G1 -> S1" と書かれ、sums では入力元が "y" と書かれている。G1 の出力がそのまま y なので同じ信号とみなし、
%   y に入る直前の信号（G1 の出力）から分岐させて S1 の2番目の入力につないだ。
% - フィードバック経路上のブロック（センサ等）は JSON に無いので、置いていない。
% - uncertain は空。

modelName = 'exp_model';
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r : Step
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 90 80 120]);

% 加算点 S1
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [150 90 180 120]);

% 伝達関数 G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [250 85 330 125]);

% 出力 y
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [420 98 450 112]);

% 結線
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(modelName, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(modelName, 'G1/1', 'y/1', 'autorouting', 'on');
% フィードバック: y に入る直前の信号（G1 の出力）から分岐して S1 の2番目の入力へ
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(modelName);
