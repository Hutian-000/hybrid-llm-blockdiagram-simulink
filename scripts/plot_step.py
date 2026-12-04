"""記事用のグラフ：正帰還の図（img_A）を正しく読んだ場合と、「＋」を「−」と読み違えた場合のステップ応答。

入力: results/figures/step_imgA.csv（matlab/export_step.m で Simulink から書き出したもの）
出力: results/figures/step_imgA.png
"""
import csv
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
rows = list(csv.DictReader(open(ROOT / "results" / "figures" / "step_imgA.csv", encoding="utf-8-sig")))
t = [float(r["t"]) for r in rows]
ok = [float(r["correct"]) for r in rows]
ng = [float(r["misread"]) for r in rows]

plt.rcParams["font.family"] = ["Yu Gothic", "Meiryo", "MS Gothic", "sans-serif"]
fig, ax = plt.subplots(figsize=(7, 3.6), dpi=150)
ax.plot(t, ok, color="#1f6fb2", lw=2.2, label="正しく「＋」と読んだモデル（最終値 1）")
ax.plot(t, ng, color="#d1495b", lw=2.2, ls="--", label="「−」と読み違えたモデル（最終値 1/3）")
ax.axhline(1, color="#1f6fb2", lw=0.8, alpha=0.4)
ax.axhline(1 / 3, color="#d1495b", lw=0.8, alpha=0.4)
ax.set_xlim(0, 10)
ax.set_ylim(0, 1.1)
ax.set_xlabel("時間 [s]")
ax.set_ylabel("出力 y")
ax.set_title("同じ正帰還の図から作ったSimulinkモデルのステップ応答")
ax.legend(loc="center right", frameon=False)
ax.grid(alpha=0.25)
fig.tight_layout()
fig.savefig(ROOT / "results" / "figures" / "step_imgA.png")
print("saved")
