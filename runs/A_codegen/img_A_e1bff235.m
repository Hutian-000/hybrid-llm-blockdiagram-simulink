% 足りない情報・注意点:
% - ブロック G1 の分子係数 num が空 [] で与えられている。分子は補わず、
%   Numerator パラメータは設定していない（ブロックの既定値のまま）。正しい分子を確認して設定すること。
% - この構造にはフィードバック経路がない（y から分岐する信号はない）。
% - 構造: r -> G1, S1 = (+r) + (+G1の出力), S1 -> y

modelName = 'exp_model';
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
new_system(modelName);
open_system(modelName);

% 入力 r（Step）
add_block('simulink/Sources/Step', [modelName '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 100 80 130]);

% 伝達関数 G1（分子は未設定：JSONの num が空）
add_block('simulink/Continuous/Transfer Fcn', [modelName '/G1'], ...
    'Denominator', '[1 2]', ...
    'Position', [160 180 240 220]);

% 加算点 S1（入力1: r(+), 入力2: G1(+)）
add_block('simulink/Math Operations/Sum', [modelName '/S1'], ...
    'Inputs', '++', ...
    'IconShape', 'round', ...
    'Position', [310 100 340 130]);

% 出力 y
add_block('simulink/Sinks/Out1', [modelName '/y'], ...
    'Position', [420 108 450 122]);

% 配線
add_line(modelName, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(modelName, 'r/1', 'G1/1', 'autorouting', 'on');
add_line(modelName, 'G1/1', 'S1/2', 'autorouting', 'on');
add_line(modelName, 'S1/1', 'y/1', 'autorouting', 'on');

save_system('exp_model');
