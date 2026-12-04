% exp_model: r -> S1(+r, +y) -> G1 = 1/(s+2) -> y, feedback from y to S1
mdl = 'exp_model';
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);
open_system(mdl);

% Input r (Step)
add_block('simulink/Sources/Step', [mdl '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 90 80 120]);

% Sum S1 (inputs: r '+', y '+')
add_block('simulink/Math Operations/Sum', [mdl '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [150 90 180 120]);

% Transfer Fcn G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [250 85 330 125]);

% Output y
add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [450 95 480 115]);

% Connections
add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'y/1', 'autorouting', 'on');
% Feedback: branch from the signal entering y back to S1 input 2
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(mdl);
