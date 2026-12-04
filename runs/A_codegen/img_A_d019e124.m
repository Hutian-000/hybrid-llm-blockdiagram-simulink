% 構造に足りない情報（勝手に補っていない点）:
% - G1 の分子 num が空（[]）。分子の係数が指定されていないため、Numerator は設定していない（ブロックの既定値のまま）。
% - G1 の入力がどこから来るかが edges に書かれていない。G1 の入力ポートは未接続のまま。
% - 出力 y がどの信号から来るかが edges に書かれていない。Outport y は未接続のまま。
% - S1 の出力の行き先が edges に書かれていない。S1 の出力ポートは未接続のまま。
% - フィードバックの分岐元（y に入る直前の信号）が特定できないため、分岐は作っていない。

model = 'exp_model';
if bdIsLoaded(model)
    close_system(model, 0);
end
new_system(model);
open_system(model);

% 入力 r
add_block('simulink/Sources/Step', [model '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 100 80 130]);

% 加算点 S1（入力1: r, +／入力2: G1, +）
add_block('simulink/Math Operations/Sum', [model '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [150 100 180 130]);

% 伝達関数 G1（分母 [1 2]、分子は未指定）
add_block('simulink/Continuous/Transfer Fcn', [model '/G1'], ...
    'Denominator', '[1 2]', ...
    'Position', [260 200 340 240]);

% 出力 y
add_block('simulink/Sinks/Out1', [model '/y'], ...
    'Position', [450 100 480 120]);

% 接続（JSONに書かれているものだけ）
add_line(model, 'r/1', 'S1/1', 'autorouting', 'on');   % edges: r -> S1
add_line(model, 'G1/1', 'S1/2', 'autorouting', 'on');  % sums: S1 の入力2 は G1

save_system(model);
