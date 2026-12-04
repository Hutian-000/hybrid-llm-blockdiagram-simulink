% This script creates a Simulink model based on the provided JSON structure.
% It assumes that the JSON describes a simple exponential response.

% Create a new system
new_system('exp_model');

% Add input signal 'r' as a Step block
step1 = addblocks('Step',...
    'Position',[0,0,1,1],...
    'StepTime',0,...
    'InitialValue',0,...
    'FinalValue',1);

% Add output signal 'y' as an Outport block
outport1 = addblocks('Outport',...
    'Position',[2,0,1,1],...
    'Name','y');

% Add transfer function block G1
transfer_block1 = addblocks('Transfer Fcn',...
    'Position',[4,0,1,1],...
    'NumeratorType','Constant',...
    'NumeratorValue',[1],...
    'DenominatorType','Constant',...
    'DenominatorValue',[1,2]);

% Add sum block S1
sum_block1 = addblocks('Sum',...
    'Position',[6,0,1,1],...
    'Name','S1');

% Connect the blocks according to the JSON structure
connect(step1,'r',sum_block1);
connect(sum_block1,'+',sum_block1);
connect(sum_block1,'+',outport1);
connect(outport1,'y',sum_block1);
connect(transfer_block1,'y',sum_block1);

% Save the system
save_system('exp_model');
