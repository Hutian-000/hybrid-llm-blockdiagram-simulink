% 構造の不足・矛盾点（勝手に補っていない点）:
% - sums.S1.inputs の2番目は from "y"（符号 "-"）となっているが、edges では
%   y -> G1、G1 -> S1 となっており、S1 の2番目の入力が y なのか G1 の出力なのかが一致しない。
%   本スクリプトでは edges の接続（G1 の出力 -> S1 の2番目の入力、符号 "-"）に従って配線した。
% - 前向き経路（S1 -> y）には伝達関数ブロックが無い（S1 の出力がそのまま y）。JSONのとおりとした。

modelName = 'exp_model';
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r : Step
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [40 95 70 125]);

% 加算点 S1 : Sum（入力順: r(+), フィードバック(-)）
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '+-', 'IconShape', 'round', ...
    'Position', [150 95 180 125]);

% フィードバック G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Orientation', 'left', ...
    'Position', [260 190 330 230]);

% 出力 y : Outport
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [420 103 450 117]);

% 配線
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(modelName, 'S1/1', 'y/1', 'autorouting', 'on');
% y に入る直前の信号（S1 の出力）から分岐して G1 へ
add_line(modelName, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(modelName);
