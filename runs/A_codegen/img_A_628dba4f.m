% 構造について足りない点・気になる点（補わずにそのまま反映している）:
% - G1 の分子 num が空（[]）。分子係数が不明なので、Numerator は '[]' のままにしている。
%   このままでは Transfer Fcn として不正で、更新・実行時にエラーになる可能性がある。
% - S2 の2番目の入力が y（= S2 自身の出力）になっている。y に入る直前の信号（S2 の出力）から
%   分岐して S2 に戻すため、直達の代数ループ（y = G1出力 + y）になる。
% - S1 の2番目の入力は G1 の出力（符号 +、正帰還）。edges にはこの接続と y→S2 の接続が
%   書かれていないが、sums の inputs に従って配線している。

modelName = 'exp_model';
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [30 90 60 120]);

% 加算点 S1
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [120 90 150 120]);

% 伝達関数 G1（分子は JSON どおり空）
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Numerator', '[]', 'Denominator', '[1 2]', ...
    'Position', [210 80 290 130]);

% 加算点 S2
add_block('simulink/Math Operations/Sum', [modelName '/S2'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [380 90 410 120]);

% 出力 y
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [500 98 530 112]);

% 配線
add_line(modelName, 'r/1',  'S1/1', 'autorouting', 'on');
add_line(modelName, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(modelName, 'G1/1', 'S2/1', 'autorouting', 'on');
add_line(modelName, 'S2/1', 'y/1',  'autorouting', 'on');
% S1 の2番目の入力: G1 の出力から分岐
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');
% S2 の2番目の入力: y に入る直前の信号（S2 の出力）から分岐
add_line(modelName, 'S2/1', 'S2/2', 'autorouting', 'on');

save_system(modelName);
