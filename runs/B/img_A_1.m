% 不足情報: なし
mdl = 'exp_model';
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);
open_system(mdl);

% 入力 r
add_block('simulink/Sources/Step', [mdl '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [30 85 60 115]);

% 加算点 S1
add_block('simulink/Math Operations/Sum', [mdl '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [120 85 150 115]);

% 伝達関数 G1
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [210 80 290 120]);

% 出力 y
add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [400 90 430 110]);

% 結線
add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'y/1', 'autorouting', 'on');
% フィードバック（y に入る直前の信号から分岐）
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(mdl);
