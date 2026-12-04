"""弱い画像の実験（runs/deg_<条件>__<モデル>_<設定>/）を集計する。

出力: results/deg_extract.csv と、条件 × モデルの表（標準出力、Markdown）
"""
import csv
import json
from collections import defaultdict
from pathlib import Path

from score_extract import score

ROOT = Path(__file__).resolve().parents[1]
ANS = {k: json.loads((ROOT / "answers" / f"img_{k}.json").read_text(encoding="utf-8")) for k in "AB"}
ORDER = ["res200", "res100", "res72", "res50", "res36", "tiny_res200", "tiny_res72", "tiny_res50"]


def main():
    rows = []
    for d in sorted((ROOT / "runs").glob("deg_*__*")):
        variant, who = d.name[len("deg_"):].split("__")
        for f in sorted(d.glob("img_*.json")):
            if f.name.endswith((".meta.json", ".judge.json")):
                continue
            k = f.name[4]
            try:
                s = score(json.loads(f.read_text(encoding="utf-8")), ANS[k])
            except json.JSONDecodeError:
                s = {"json_ok": False, "extract_ok": False, "sign_ok": False}
            rows.append({"variant": variant, "who": who, "image": k, "file": f.name,
                         "extract_ok": s.get("extract_ok"), "sign_ok": s.get("sign_ok"),
                         "edges_ok": s.get("edges_ok"), "tf_ok": s.get("tf_ok"),
                         "feedback_sign": s.get("feedback_sign_pred"),
                         "uncertain": " / ".join(s.get("uncertain", []))})
    with open(ROOT / "results" / "deg_extract.csv", "w", newline="", encoding="utf-8-sig") as fp:
        w = csv.DictWriter(fp, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)

    g = defaultdict(list)
    for r in rows:
        g[(r["who"], r["variant"])].append(r)
    whos = sorted({r["who"] for r in rows})
    print("| 読み取り | " + " | ".join(ORDER) + " |")
    print("|---" * (len(ORDER) + 1) + "|")
    for who in whos:
        cells = []
        for v in ORDER:
            rs = g.get((who, v), [])
            if not rs:
                cells.append("―")
                continue
            ok = sum(1 for r in rs if r["extract_ok"])
            sg = sum(1 for r in rs if r["sign_ok"])
            cells.append(f"{ok}/{len(rs)}（符号 {sg}）")
        print(f"| {who} | " + " | ".join(cells) + " |")


if __name__ == "__main__":
    main()
