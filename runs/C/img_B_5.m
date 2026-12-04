% 足りない情報: なし（JSONの uncertain は空）。
% 構造: r -> S1(+) -> G1 = 1/(s+2) -> y、y -> S1(-) のフィードバック。

mdl = 'exp_model';
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);
open_system(mdl);

% 入力 r: Step
add_block('simulink/Sources/Step', [mdl '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 90 80 120]);

% 加算点 S1
add_block('simulink/Math Operations/Sum', [mdl '/S1'], ...
    'Inputs', '+-', 'IconShape', 'round', ...
    'Position', [150 90 180 120]);

% 伝達関数 G1
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [250 80 330 130]);

% 出力 y: ルートの Outport
add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [450 95 480 115]);

% 結線
add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'y/1', 'autorouting', 'on');
% フィードバック: y に入る直前の信号（G1 の出力）から分岐
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(mdl);
