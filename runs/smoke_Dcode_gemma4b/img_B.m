% This script creates a Simulink model based on the provided JSON structure.
% It assumes that the JSON describes a system with one input 'r', one output 'y',
% and a transfer function block 'G1'.

% Create a new MATLAB R2025a system
new_system('exp_model');

% Add an input signal 'r' as a Step block
r = addblocks('Step', 'r', 0, 0, 1);

% Add the transfer function block 'G1'
G1 = addblocks('TransferFcn', 'G1', [1, 1], [1, 2]);

% Add a Sum block 'S1' with two inputs
S1 = addblocks('Sum', 'S1');

% Connect the signals according to the JSON structure
connect('r', 'S1');
connect('y', 'S1');
connect('S1', 'G1');
connect('G1', 'y');

% Add an Outport block for the output signal 'y'
y = addblocks('Outport', 'y');
connect('y', 'y');

% Save the Simulink model
save_system('exp_model');
