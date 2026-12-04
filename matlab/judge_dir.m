function judge_dir(run_dir)
%JUDGE_DIR runs/<tag>/ の中の .m をすべて判定し、同じフォルダに *.judge.json を書く。
%   期待値はファイル名の先頭で決める: img_A → 1（正帰還）、img_B → 1/3（負帰還）。
    files = dir(fullfile(run_dir, 'img_*.m'));
    for k = 1:numel(files)
        f = fullfile(files(k).folder, files(k).name);
        if startsWith(files(k).name, 'img_A'), expected = 1;
        elseif startsWith(files(k).name, 'img_B'), expected = 1/3;
        else, continue; end
        [~, stem] = fileparts(f);
        r = judge_m(f, expected, fullfile(run_dir, [stem '.judge.json']));
        fprintf('%s: run_ok=%d signs=%s fb=%s final=%.6f ok=%d\n', stem, r.run_ok, ...
            r.sum_signs, r.feedback_sign, r.final_value, r.final_ok);
    end
end
