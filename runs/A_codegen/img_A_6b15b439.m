% 構造に足りない情報（勝手に補っていない点）:
% - G1 の分子 num が空。Numerator は設定せず、ブロックの既定値のままにしている。
% - G2 の分子 num・分母 den がともに空。Numerator・Denominator は設定せず、既定値のままにしている。
% - G1 の入力がどこから来るか（edges に G1 へ入る線がない）が不明。G1 の入力ポートは未接続。
% - G2 の入力・出力のつながりが一切書かれていない。G2 は未接続。
% - S1 の出力の行き先が不明。S1 の出力ポートは未接続。
% - S2 の出力の行き先が不明。S2 の出力ポートは未接続。
% - 出力 y にどの信号がつながるかが不明。Outport y は未接続。
% - そのため、y に入る直前の信号からのフィードバック分岐の位置も特定できない。
% - S2 は入力が1つ（"+"）だけで、Inputs は '+' としている。
% - uncertain は空。

modelName = 'exp_model';
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r（Step）
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [30 95 60 125]);

% 加算点 S1（入力: r(+), G1(+)）
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [130 95 160 125]);

% 伝達関数 G1（den = [1 2]、num は空のため未設定）
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Denominator', '[1 2]', ...
    'Position', [240 90 320 130]);

% 伝達関数 G2（num・den とも空のため未設定）
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G2'], ...
    'Position', [240 200 320 240]);

% 加算点 S2（入力: G1(+)）
add_block('simulink/Math Operations/Sum', [modelName '/S2'], ...
    'Inputs', '+', 'IconShape', 'round', ...
    'Position', [400 95 430 125]);

% 出力 y（Outport）
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [520 103 550 117]);

% 信号線（JSONに書かれているものだけ）
% edges: r -> S1
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');
% sums S1 の入力2: G1 -> S1
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');
% sums S2 の入力1: G1 -> S2
add_line(modelName, 'G1/1', 'S2/1', 'autorouting', 'on');

save_system('exp_model');
