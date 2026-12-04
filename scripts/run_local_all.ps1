# 本番：ローカルモデル3つで読み取りを実行する（条件A・Dの前半）
# 各モデル × 画像2枚 × 5回を、2つの設定で行う。
#   t0   : temperature 0、seed 固定（同じ答えが毎回出るか）
#   t07  : temperature 0.7、seed を回ごとに変える（ばらつき）
# gemma-3-12b は VRAM 8GB に収まらないため、GPUへの割り当てを 0.75 にして一部をメインメモリに逃がす。
$ErrorActionPreference = "Continue"
$root = Split-Path -Parent $PSScriptRoot
$lms = "$env:USERPROFILE\.lmstudio\bin\lms.exe"
$models = @(
  @{ id = "google/gemma-3-4b";  tag = "gemma4b";   gpu = "max" },
  @{ id = "qwen/qwen3-vl-8b";   tag = "qwen3vl8b"; gpu = "max" },
  @{ id = "google/gemma-3-12b"; tag = "gemma12b";  gpu = "0.75" }
)
& $lms server start | Out-Null
foreach ($m in $models) {
  & $lms unload --all | Out-Null
  $t0 = Get-Date
  & $lms load $m.id --gpu $m.gpu --context-length 4096 -y | Out-Null
  $loadSec = [math]::Round(((Get-Date) - $t0).TotalSeconds, 1)
  $vram = (nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits).Trim()
  "{0}: load {1}s, VRAM used {2} MiB, gpu={3}" -f $m.id, $loadSec, $vram, $m.gpu | Tee-Object -Append "$root\results\local_load.log"
  foreach ($img in @("img_A", "img_B")) {
    python "$root\scripts\run_local_extract.py" --model $m.id --image "$root\images\$img.png" --runs 5 --tag ("A_" + $m.tag + "_t0")
    python "$root\scripts\run_local_extract.py" --model $m.id --image "$root\images\$img.png" --runs 5 --tag ("A_" + $m.tag + "_t07") --temperature 0.7 --vary-seed
  }
}
& $lms unload --all | Out-Null
"done"
