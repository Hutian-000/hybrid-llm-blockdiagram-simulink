function export_step(mfiles, labels, out_csv)
%EXPORT_STEP 生成された .m でモデルを作り、10秒のステップ応答をCSVに書き出す（記事のグラフ用）。
%   export_step({'a.m','b.m'}, {'正しく読めた','読み違えた'}, 'step.csv')
    t = (0:0.01:10)';
    Y = zeros(numel(t), numel(mfiles));
    for k = 1:numel(mfiles)
        work = tempname; mkdir(work);
        [~, n] = fileparts(mfiles{k});
        copyfile(mfiles{k}, fullfile(work, [n '.m']));
        old = cd(work);
        if bdIsLoaded('exp_model'), close_system('exp_model', 0); end
        evalin('base', sprintf('run(''%s'');', fullfile(work, [n '.m'])));
        out = sim('exp_model', 'StopTime', '10', 'SaveOutput', 'on', 'OutputSaveName', 'yout', ...
            'SaveFormat', 'Dataset', 'ReturnWorkspaceOutputs', 'on');
        v = out.get('yout').getElement(1).Values;
        Y(:, k) = interp1(v.Time, double(v.Data), t, 'linear', 'extrap');
        close_system('exp_model', 0);
        cd(old); rmdir(work, 's');
    end
    T = array2table([t Y], 'VariableNames', [{'t'} labels]);
    writetable(T, out_csv, 'Encoding', 'UTF-8');
end
