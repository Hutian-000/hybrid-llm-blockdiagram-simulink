% exp_model: r -> S1(++) -> G1 = 1/(s+2) -> y, feedback y -> S1 (+)
% No missing information in the input JSON.

mdl = 'exp_model';
if bdIsLoaded(mdl)
    close_system(mdl, 0);
end
new_system(mdl);
open_system(mdl);

% Input r: Step
add_block('simulink/Sources/Step', [mdl '/r'], ...
    'Time', '0', 'Before', '0', 'After', '1', ...
    'Position', [50 90 80 120]);

% Sum S1: inputs in JSON order (r: +, y: +)
add_block('simulink/Math Operations/Sum', [mdl '/S1'], ...
    'Inputs', '++', 'IconShape', 'round', ...
    'Position', [150 90 180 120]);

% Transfer Fcn G1 = 1/(s+2)
add_block('simulink/Continuous/Transfer Fcn', [mdl '/G1'], ...
    'Numerator', '[1]', 'Denominator', '[1 2]', ...
    'Position', [250 80 350 130]);

% Output y
add_block('simulink/Sinks/Out1', [mdl '/y'], ...
    'Position', [470 95 500 115]);

% Connections
add_line(mdl, 'r/1', 'S1/1', 'autorouting', 'on');
add_line(mdl, 'S1/1', 'G1/1', 'autorouting', 'on');
add_line(mdl, 'G1/1', 'y/1', 'autorouting', 'on');
% Feedback: branch from the signal entering y (G1 output) to S1 port 2
add_line(mdl, 'G1/1', 'S1/2', 'autorouting', 'on');

save_system(mdl);
