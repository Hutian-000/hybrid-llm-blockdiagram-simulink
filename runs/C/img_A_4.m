% 構造に足りない情報: なし
% （JSONどおり、フィードバック y は S1 の2番目の入力に符号 "+" で入る。符号は補正していない）

mdl = 'exp_model';

% 同じ名前のモデルが開いていたら、保存せずに閉じる
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);
open_system(mdl);

% 入力 r : Step ブロック
add_block('simulink/Sources/Step', [mdl '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 90 80 120]);

% 加算点 S1 : 入力1 = r (+), 入力2 = y (+)
add_block('simulink/Math Operations/Sum', [mdl '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [150 95 170 115]);

% 伝達関数 G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [240 85 320 125]);

% 出力 y : ルートの Outport
add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [420 98 450 112]);

% 結線
add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'y/1', 'autorouting', 'on');
% フィードバック: y に入る直前の信号（G1 の出力）から分岐
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(mdl);
