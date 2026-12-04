% 構造に関する注意（JSONのとおりに作成し、足りない点は補っていません）:
% - 加算点 S1 の出力の行き先が edges にありません。S1 の出力ポートは未接続のままです。
% - G1 の入力は "y"（G1 自身の出力）となっており、G1 の出力 -> G1 の入力 の自己ループになります。
%   S1 から G1 への接続は JSON にないため、追加していません。
% - S1 の2つ目の入力は y で符号は "+"（正帰還）です。JSON のとおりにしています。

modelName = 'exp_model';
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r: Step
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [40 95 70 125]);

% 加算点 S1
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '++', ...
    'Position', [140 95 170 125]);

% 伝達関数 G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [260 90 340 130]);

% 出力 y
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [460 100 490 120]);

% r -> S1（入力1, +）
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');

% G1 -> y（y に入る直前の信号）
add_line(modelName, 'G1/1', 'y/1', 'autorouting', 'on');

% y の信号から分岐: y -> G1（JSONのとおり）
add_line(modelName, 'G1/1', 'G1/1', 'autorouting', 'on');

% y の信号から分岐: y -> S1（入力2, +）
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(modelName);
