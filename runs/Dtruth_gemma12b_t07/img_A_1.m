% モデル名を定義
modelName = 'exp_model';

% 同じ名前のモデルが開いていたら、保存せずに閉じる
if exist(modelName, 'file') == 2
    open_system(modelName);
    close_system(modelName, -1);
end

% 新しいシステムを作成
new_system(modelName);

% 入力 r を作成 (Step ブロック)
step_block('r', [0, 0], [1, 0]); % Step time = 0、Initial value = 0、Final value = 1

% 出力 y を作成 (Outport ブロック)
outport_block('y');

% Sum ブロック S1 を作成
sum_block('S1', '+-');

% Transfer Fcn ブロック G1 を作成
transferFcn_block('G1', [1, 2]); % num = [1], den = [1, 2]

% エッジを作成 (JSONのedgesに従って)
connect('r/1', 'S1/1');
connect('S1/2', 'G1/1');
connect('G1/2', 'y/1');
connect('y/1', 'S1/2');

% ブロックの位置を調整 (重ならないように)
set_param(modelName, 'PaperSize', 'A4');
set_param(modelName, 'DefaultBlockIconFontName','Arial');

% モデルを保存
save_system(modelName);
