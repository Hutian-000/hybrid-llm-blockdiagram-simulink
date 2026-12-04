% 構造に足りない点・不整合（勝手に補っていない）:
% - G1 の分子 num が空。分子の値は不明のため、Numerator は設定していない（ブロックの既定値のまま）。
% - G2 の分子 num・分母 den がともに空。値は不明のため、どちらも設定していない。
% - G2 は edges にも sums にも現れず、どこにも接続されていない。ブロックだけ配置し、配線はしていない。
% - S1 の2番目の入力（符号 +）は G1 の出力から来ている。決まりごと3の「y に入る直前の信号（S2 の出力）から分岐」
%   とは異なるが、JSON の構造どおり G1 の出力から分岐させている。
% - S2 は入力が G1 の1本だけ（符号 +）。他の入力の有無は不明のため、Inputs は '+' としている。

mdl = 'exp_model';
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);
open_system(mdl);

% 入力 r
add_block('simulink/Sources/Step', [mdl '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [30 90 60 120]);

% 加算点 S1（r: +, G1: +）
add_block('simulink/Math Operations/Sum', [mdl '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [120 90 150 120]);

% 伝達関数 G1（分母 [1 2]、分子は不明のため未設定）
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Denominator', '[1 2]', ...
    'Position', [210 85 290 125]);

% 加算点 S2（G1: +）
add_block('simulink/Math Operations/Sum', [mdl '/S2'], ...
    'Inputs', '+', 'IconShape', 'round', ...
    'Position', [360 90 390 120]);

% 出力 y
add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [460 98 490 112]);

% 伝達関数 G2（num・den ともに不明のため未設定、接続先も不明のため未接続）
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G2'], ...
    'Position', [210 260 290 300]);

% 配線
add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'S2/1', 'autorouting', 'on');
add_line(mdl, 'S2/1', 'y/1', 'autorouting', 'on');
% フィードバック: G1 の出力から分岐して S1 の2番目の入力へ
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(mdl);
