% 構造についての注記（JSONで不足・不整合な点。勝手には補っていない）:
% - sums.S1.inputs の2番目は from "y"（符号 +）だが、edges には y->S1 が無く、
%   y->G1 と G1->S1 がある。本スクリプトは edges に従い、G1 の出力を S1 の
%   2番目の入力（符号 +）につないだ。y を直接 S1 に戻す意図かどうかは未確認。
% - S1 の2番目の入力の符号は +（正帰還）。JSONどおりにしており、負帰還には変えていない。
% - 前向き経路に伝達関数ブロックは無く、S1 の出力がそのまま y になる。

mdl = 'exp_model';
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);
open_system(mdl);

% 入力 r: Step
add_block('simulink/Sources/Step', [mdl '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [40 95 70 125]);

% 加算点 S1
add_block('simulink/Math Operations/Sum', [mdl '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [150 95 180 125]);

% 伝達関数 G1 = 1/(s+2)（フィードバック経路）
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Orientation', 'left', ...
    'Position', [250 190 320 230]);

% 出力 y
add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [400 103 430 117]);

% 結線
add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'y/1', 'autorouting', 'on');
% フィードバック: y に入る直前の信号（S1 の出力）から分岐
add_line(mdl, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(mdl);
