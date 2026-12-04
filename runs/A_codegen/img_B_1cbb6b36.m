% 構造に関する注意（JSONの情報が足りない・不整合な点。勝手には補っていない）:
% - 加算点 S1 の出力の行き先が edges に書かれていない。S1 の出力は未接続のままにしている。
% - G1 の入力は edges で "y"（G1 自身の出力信号）からとなっている。JSONどおり、
%   y に入る直前の信号（G1 の出力）から G1 の入力へ分岐してつないでいる（代数ループ／自己ループになる）。
% - 本来は S1 -> G1 の接続が想定されている可能性があるが、JSONに記載がないため補っていない。

modelName = 'exp_model';
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r : Step
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [40 95 70 125]);

% 加算点 S1 : 入力順 r(+), y(-)
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '+-', 'IconShape', 'round', ...
    'Position', [140 95 170 125]);

% 伝達関数 G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [260 90 340 130]);

% 出力 y : ルートの Outport
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [460 100 490 120]);

% 接続
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');   % r -> S1 (+)
add_line(modelName, 'G1/1', 'y/1', 'autorouting', 'on');   % G1 -> y
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');  % y の直前から分岐 -> S1 (-)
add_line(modelName, 'G1/1', 'G1/1', 'autorouting', 'on');  % y の直前から分岐 -> G1（JSONどおり）

save_system(modelName);
