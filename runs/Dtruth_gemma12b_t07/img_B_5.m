% モデル名は exp_model とする。同じ名前のモデルが開いていたら、保存せずに閉じてから new_system で作り直す。
try
    open_system('exp_model');
    save_system('exp_model', 'exp_model');
    close_system('exp_model');
catch
end

new_system('exp_model');

% 入力 r は Step ブロック（Step time = 0、Initial value = 0、Final value = 1）にする。
step_block = add_block('Step', [50, 200], 'r');
set_param(step_block, 'StepTime', '0');
set_param(step_block, 'InitialValue', '0');
set_param(step_block, 'FinalValue', '1');

% 出力 y は、ルートの Outport ブロック（名前は y）につなぐ。フィードバックは、y に入る直前の信号から分岐させる。
outport_block = add_block('Outport', [50, 50], 'y');

% 加算点は Sum ブロック、伝達関数は Transfer Fcn ブロックを使う。Sum の Inputs は、JSONの符号の並びどおりにする（例: "+-"）。
sum_block = add_block('Sum', [250, 200], 'S1');
transferFcn_block = add_block('TransferFcn', [450, 200], 'G1');

% ブロックの位置は重ならないように設定する。
set_param(sum_block, 'Position', [250, 180, 300, 220]);
set_param(transferFcn_block, 'Position', [450, 180, 500, 220]);

% edges: 信号のつながり。"y" は出力信号、"r" は入力信号。
add_line('exp_model', 'r', 'S1');
add_line('exp_model', 'S1', 'G1');
add_line('exp_model', 'G1', 'y');
add_line('exp_model', 'y', 'S1');

% Transfer Fcn ブロックのパラメータ設定
set_param(transferFcn_block, 'Numerator', '[1]');
set_param(transferFcn_block, 'Denominator', '[1 2]');

% Sum ブロックの Inputs 設定
set_param(sum_block, 'InputSigns', {'+', '-'});
set_param(sum_block, 'ShowPortNumbers', 'on');

% Outportブロックの設定
set_param(outport_block, 'Name','y');
set_param(outport_block, 'Position',[50,40,80,60]);

% 最後に save_system('exp_model') で、現在のフォルダに保存する。シミュレーションの実行はしない。
save_system('exp_model', 'exp_model');
