% 構造の不足点（JSONから補っていない点）:
% - G1 の分子係数 num が空（[]）。分子は設定せず、Transfer Fcn の既定値のままにしている。
% - G1 の入力元を示す edge がない。G1 の入力ポートは未接続のままにしている。
% - そのため、y からのフィードバック分岐（y -> G1）は JSON に記述がなく、作成していない。
% - S1 の入力2（符号 +）は G1 の出力につないでいる（sums.inputs の記述どおり）。

mdl = 'exp_model';
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);
open_system(mdl);

% 入力 r: Step
add_block('simulink/Sources/Step', [mdl '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 100 80 130]);

% 加算点 S1
add_block('simulink/Math Operations/Sum', [mdl '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [160 100 190 130]);

% 伝達関数 G1（den = [1 2]、num は JSON で空のため未設定）
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Denominator', '[1 2]', ...
    'Orientation', 'left', ...
    'Position', [250 200 330 240]);

% 出力 y
add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [400 108 430 122]);

% 接続
add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'y/1', 'autorouting', 'on');

save_system(mdl);
