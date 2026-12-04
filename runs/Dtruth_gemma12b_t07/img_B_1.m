% MATLAB script to create Simulink model based on the JSON structure.
% The script does not execute a simulation.

% Uncertainties in the JSON:
% - No information about block positions is provided. Positions are set manually to avoid overlap.

clear; close all;

% Delete existing model if it exists
if exist('exp_model', 'file') == 2
    open_system('exp_model');
    saveas(gcf, 'exp_model'); % Save the current figure (model)
    close_system('exp_model');
end

new_system('exp_model');

% Create Step block for input r
step_block = add_block('Step', [100, 100], 'r');
set_param(step_block, 'StepTime', '0');
set_param(step_block, 'InitialValue', '0');
set_param(step_block, 'FinalValue', '1');

% Create Sum block for S1
sum_block = add_block('Sum', [300, 100], 'S1');
set_param(sum_block, 'InputSign', '+-'); % Input signs: + -

% Create Transfer Fcn block for G1
transfer_block = add_block('TransferFcn', [500, 100], 'G1');
set_param(transfer_block, 'Numerator', '1');
set_param(transfer_block, 'Denominator', '[1 2]');

% Create Outport block for output y
outport_block = add_block('Outport', [700, 100], 'y');

% Create connections based on the edges array
connect_signal(step_block, '1', sum_block, '1'); % r -> S1 (+)
connect_signal(sum_block, '2', transfer_block, '1'); % S1 (-) -> G1
connect_signal(transfer_block, '1', outport_block, '1'); % G1 -> y
% Feedback connection:  y -> S1 (-)
feedback_branch = add_block('Sum','',[700, 250],'fb_sum');
set_param(feedback_branch,'InputSign','+-');
connect_signal(outport_block, '1', feedback_branch, '1'); % y -> fb_sum (+)
connect_signal(feedback_branch, '2', sum_block, '2');  % fb_sum (-) -> S1 (-)

% Set block names to match the JSON IDs.
set(findobj('G1'),'Name','G1');
set(findobj('S1'),'Name','S1');


save_system('exp_model');
