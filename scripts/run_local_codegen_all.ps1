# 本番：条件D（ローカルだけ）と、ローカルのコード生成力の切り分け
#   D_qwen3vl8b_*      : qwen3-vl-8b の読み取り結果 → qwen3-vl-8b がコード生成
#   Dtruth_<model>_*   : 正解のJSON → ローカルモデルがコード生成（コード生成だけの力を見る）
# t0 は temperature 0 で1回、t07 は temperature 0.7・seed を変えて5回。
$root = Split-Path -Parent $PSScriptRoot
$lms = "$env:USERPROFILE\.lmstudio\bin\lms.exe"
$py = "$root\scripts\run_local_codegen.py"
& $lms server start | Out-Null

& $lms unload --all | Out-Null
& $lms load qwen/qwen3-vl-8b --gpu max --context-length 4096 -y | Out-Null
$own = @("$root\inputs\A\img_A_a325683e.json", "$root\inputs\A\img_B_e3d03996.json")
$truth = @("$root\inputs\C\img_A.json", "$root\inputs\C\img_B.json")
python $py --model qwen/qwen3-vl-8b --tag D_qwen3vl8b_t0 --runs 1 @own
python $py --model qwen/qwen3-vl-8b --tag D_qwen3vl8b_t07 --runs 5 --temperature 0.7 --vary-seed @own
python $py --model qwen/qwen3-vl-8b --tag Dtruth_qwen3vl8b_t0 --runs 1 @truth
python $py --model qwen/qwen3-vl-8b --tag Dtruth_qwen3vl8b_t07 --runs 5 --temperature 0.7 --vary-seed @truth

& $lms unload --all | Out-Null
& $lms load google/gemma-3-12b --gpu 0.75 --context-length 4096 -y | Out-Null
python $py --model google/gemma-3-12b --tag Dtruth_gemma12b_t0 --runs 1 @truth
python $py --model google/gemma-3-12b --tag Dtruth_gemma12b_t07 --runs 5 --temperature 0.7 --vary-seed @truth

& $lms unload --all | Out-Null
"done"
