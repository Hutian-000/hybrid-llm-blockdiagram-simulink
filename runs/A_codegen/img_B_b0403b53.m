% 構造情報の不足点（勝手に補っていない）:
% - G1 の分子係数 num が空（[]）。値は補わず、JSONどおり [] を設定している。
% - G1 の入力元を示す edge がない。G1 の入力ポートは未接続のままにしている。
%   （フィードバックを y 直前の信号から分岐させる配線も、G1 の入力が指定されていないため作っていない。）
% - uncertain は空。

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
    'Inputs', '+-', 'IconShape', 'round', ...
    'Position', [140 95 170 125]);

% 伝達関数 G1（num はJSONで空）
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Numerator', '[]', 'Denominator', '[1 2]', ...
    'Orientation', 'left', ...
    'Position', [220 190 300 230]);

% 出力 y
add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [380 103 410 117]);

% 接続
add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'y/1', 'autorouting', 'on');
% G1/1 の入力は edges に記載がないため未接続

save_system(mdl);
