% 不足情報: なし（構造はJSONの記述どおりに作成。uncertain は空）

mdl = 'exp_model';
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);
open_system(mdl);

% 入力 r: Step
add_block('simulink/Sources/Step', [mdl '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [40 85 70 115]);

% 加算点 S1: +r -y
add_block('simulink/Math Operations/Sum', [mdl '/S1'], ...
    'Inputs', '+-', 'IconShape', 'round', ...
    'Position', [130 85 160 115]);

% 伝達関数 G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [220 80 300 120]);

% 出力 y
add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [400 93 430 107]);

% 結線
add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'y/1', 'autorouting', 'on');
% フィードバック: y に入る直前の信号（G1の出力）から分岐して S1 の2番目の入力へ
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system('exp_model');
