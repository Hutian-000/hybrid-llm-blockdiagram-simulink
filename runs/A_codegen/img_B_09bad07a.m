% 構造に足りない情報（勝手に補っていない点）:
% - G1 の分子 num が空（[]）。分子係数が不明のため、JSONのとおり [] を設定している。
% - G1 の入力がどこから来るか（edges に G1 への接続がない）が不明。G1 の入力は未接続。
% - S1 の出力の行き先が不明（edges に記載がない）。S1 の出力は未接続。
% - 出力 y を生成する信号源が不明（どのブロックの出力が y か記載がない）。Outport y は未接続。
% - そのため「y に入る直前の信号」が特定できず、S2 の入力（y からの分岐）は未接続。
% - S2 の出力の行き先が不明。S2 の出力は未接続。
% - S2 は入力1つ（符号 "+"）のみで、何に使われる加算点か不明。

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

% 加算点 S1（+ r, - G1）
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '+-', 'IconShape', 'round', ...
    'Position', [130 90 160 120]);

% 加算点 S2（+ y）
add_block('simulink/Math Operations/Sum', [modelName '/S2'], ...
    'Inputs', '+', 'IconShape', 'round', ...
    'Position', [430 220 460 250]);

% 伝達関数 G1（num は JSON どおり空、den = [1 0]）
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Numerator', '[]', 'Denominator', '[1 0]', ...
    'Position', [230 210 310 260]);

% 出力 y
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [560 95 590 115]);

% 接続（JSON に記載のあるものだけ）
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');   % r -> S1 (+)
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');  % G1 -> S1 (-)
% y -> S2 (+) : y の信号源が不明なため接続しない

save_system(modelName);
