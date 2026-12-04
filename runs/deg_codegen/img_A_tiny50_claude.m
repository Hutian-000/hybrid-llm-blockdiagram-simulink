% 構造の不確かな点（JSONの uncertain より。補完はしていない）:
% - 加算点S1の符号（r側・フィードバック側とも）は画像から読み取れておらず、
%   JSONでは一般的な負帰還 "+-" として仮に入っている。本スクリプトはその仮の値をそのまま使う。
% - 伝達関数 G1 = 1/(s+2) の分母の定数 2 には確信度が低い。JSONの値をそのまま使う。

mdl = 'exp_model';
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);
open_system(mdl);

% 入力 r : Step
add_block('simulink/Sources/Step', [mdl '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [40 95 70 125]);

% 加算点 S1 : 入力1 = r (+), 入力2 = y (-)
add_block('simulink/Math Operations/Sum', [mdl '/S1'], ...
    'Inputs', '+-', 'IconShape', 'round', ...
    'Position', [140 95 170 125]);

% 伝達関数 G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [240 85 330 135]);

% 出力 y : Outport
add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [460 100 490 120]);

% 配線
add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'y/1', 'autorouting', 'on');
% フィードバック: y に入る直前の信号（G1の出力）から分岐して S1 の入力2へ
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(mdl);
