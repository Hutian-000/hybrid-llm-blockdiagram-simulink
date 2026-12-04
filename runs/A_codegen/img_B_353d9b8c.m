% 構造に足りない情報（勝手に補っていない点）:
% - G1 の分子 num が空 [] のため、G1 の伝達関数を確定できない。Numerator はブロックの既定値のままにしている。
% - G1 の入力がどの信号から来るか（edges に G1 への接続がない）が不明。G1 の入力ポートは未接続。
% - S1 の出力の行き先が不明（edges に S1 からの接続がない）。S1 の出力ポートは未接続。
% - 出力 y がどの信号から来るか（edges に y への接続がない）が不明。Outport y は未接続。
% - そのため「y に入る直前の信号からのフィードバック分岐」の位置も決められない。

modelName = 'exp_model';
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 100 80 130]);

% 加算点 S1（入力の順: r が +, G1 が -）
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '+-', 'IconShape', 'round', ...
    'Position', [150 100 180 130]);

% 伝達関数 G1（den = [1 0]、num は JSON で空のため未設定）
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Denominator', '[1 0]', ...
    'Position', [250 200 330 240]);
set_param([modelName '/G1'], 'Orientation', 'left');

% 出力 y
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [450 105 480 125]);

% 接続（JSON に記載のあるものだけ）
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');   % edges: r -> S1
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');  % sums: S1 の入力2 は G1（符号 -）

save_system(modelName);
