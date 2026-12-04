% 不足情報: なし
mdl = 'exp_model';
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);
open_system(mdl);

add_block('simulink/Sources/Step', [mdl '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 100 80 130]);

add_block('simulink/Math Operations/Sum', [mdl '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [150 100 180 130]);

add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [250 95 330 135]);

add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [450 105 480 125]);

add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'y/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(mdl);
