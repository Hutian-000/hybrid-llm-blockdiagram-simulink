function result = judge_m(mfile, expected_final, out_json)
%JUDGE_M 生成された .m を実行し、Simulinkモデルの構造と最終値を判定する。
%   result = judge_m(mfile, expected_final, out_json)
%   mfile          : LLMが生成したスクリプトのパス（モデル exp_model を作って保存するもの）
%   expected_final : 単位ステップ応答の最終値の期待値（負帰還 1/3、正帰還 1）
%   out_json       : 判定結果を書き出すJSONのパス
%
% 判定はLLMの出力に頼らず、モデルそのものを調べて行う。
%   - run_ok        : スクリプトがエラーなく実行でき、exp_model ができたか
%   - sum_signs     : Sum ブロックの Inputs の設定
%   - sum_port_src  : Sum の各入力ポートに、何がつながっているか（step / feedback）
%   - feedback_sign : フィードバック側の入力ポートの符号
%   - final_value   : 10秒シミュレーションしたときの y の最終値
%   - final_ok      : 期待値との差が 1e-3 以内か

    TOL = 1e-3;
    result = struct('mfile', mfile, 'run_ok', false, 'error', '', ...
        'sum_signs', '', 'sum_port_src', {{}}, 'feedback_sign', '', ...
        'final_value', NaN, 'expected_final', expected_final, 'final_ok', false);

    [mdir, mname] = fileparts(mfile);
    work = tempname; mkdir(work);
    copyfile(mfile, fullfile(work, [mname '.m']));
    oldDir = cd(work);
    cleanup = onCleanup(@() local_cleanup(oldDir, work));

    try
        if bdIsLoaded('exp_model'), close_system('exp_model', 0); end
        evalin('base', sprintf('run(''%s'');', fullfile(work, [mname '.m'])));
        if ~bdIsLoaded('exp_model'), load_system('exp_model'); end
        result.run_ok = true;
    catch err
        result.error = ['run: ' err.message];
        write_json(result, out_json);
        return
    end

    try
        sums = find_system('exp_model', 'SearchDepth', 1, 'BlockType', 'Sum');
        if numel(sums) ~= 1
            error('Sumブロックが %d 個あります', numel(sums));
        end
        sb = sums{1};
        signs = strrep(get_param(sb, 'Inputs'), '|', '');
        result.sum_signs = signs;
        pc = get_param(sb, 'PortConnectivity');
        srcs = {};
        for k = 1:numel(pc)
            if isempty(pc(k).SrcBlock) || pc(k).SrcBlock < 0, continue; end
            t = get_param(pc(k).SrcBlock, 'BlockType');
            if strcmp(t, 'Step'), srcs{end+1} = 'step'; else, srcs{end+1} = 'feedback'; end %#ok<AGROW>
        end
        result.sum_port_src = srcs;
        fb = find(strcmp(srcs, 'feedback'), 1);
        if ~isempty(fb) && fb <= numel(signs)
            result.feedback_sign = signs(fb);
        end
    catch err
        result.error = ['structure: ' err.message];
    end

    try
        out = sim('exp_model', 'StopTime', '10', 'SaveOutput', 'on', ...
            'OutputSaveName', 'yout', 'SaveFormat', 'Dataset', 'ReturnWorkspaceOutputs', 'on');
        ds = out.get('yout');
        v = ds.getElement(1).Values;
        result.final_value = double(v.Data(end));
        result.final_ok = abs(result.final_value - expected_final) <= TOL;
    catch err
        result.error = strtrim([result.error ' sim: ' err.message]);
    end
    write_json(result, out_json);
end

function write_json(s, path)
    fid = fopen(path, 'w');
    fwrite(fid, unicode2native(jsonencode(s, 'PrettyPrint', true), 'UTF-8'));
    fclose(fid);
end

function local_cleanup(oldDir, work)
    if bdIsLoaded('exp_model'), close_system('exp_model', 0); end
    cd(oldDir);
    try, rmdir(work, 's'); catch, end
end
