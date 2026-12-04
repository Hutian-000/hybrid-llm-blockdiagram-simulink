% 判定スクリプトの動作確認用。ポートの順番を入れ替えた負帰還（Inputs '-+'、フィードバックが1番）。
% 判定が「ポートの位置」ではなく「つながっている相手」で符号を見ているかを確かめる。
if bdIsLoaded('exp_model'), close_system('exp_model', 0); end
new_system('exp_model');
add_block('simulink/Sources/Step', 'exp_model/r', 'Time', '0', 'Before', '0', 'After', '1', 'Position', [30 40 60 70]);
add_block('simulink/Math Operations/Sum', 'exp_model/S1', 'Inputs', '-+', 'IconShape', 'round', 'Position', [110 40 140 70]);
add_block('simulink/Continuous/Transfer Fcn', 'exp_model/G1', 'Numerator', '1', 'Denominator', '[1 2]', 'Position', [190 35 260 75]);
add_block('simulink/Sinks/Out1', 'exp_model/y', 'Position', [330 45 360 65]);
add_line('exp_model', 'r/1', 'S1/2');
add_line('exp_model', 'S1/1', 'G1/1');
add_line('exp_model', 'G1/1', 'y/1');
add_line('exp_model', 'G1/1', 'S1/1', 'autorouting', 'on');
save_system('exp_model');
