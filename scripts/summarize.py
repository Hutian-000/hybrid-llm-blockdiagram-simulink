"""runs/ の結果をまとめて、results/ に表（CSV）を書き、条件ごとの集計を表示する。

- 読み取り: runs/<フォルダ>/img_X_n.json を正解と比べる（score_extract.py と同じ採点）
- コード生成: runs/<フォルダ>/img_X_n*.m の判定結果（*.judge.json）を集める
- 誤りの分類: 対応する読み取りJSONがあれば、それが正しいかどうかで
  「読み取りのミス」と「コード生成のミス」を分ける
"""
import csv
import json
import re
from collections import defaultdict
from pathlib import Path

from score_extract import score

ROOT = Path(__file__).resolve().parents[1]
RUNS = ROOT / "runs"
ANS = {k: json.loads((ROOT / "answers" / f"img_{k}.json").read_text(encoding="utf-8")) for k in "AB"}
SKIP = ("smoke",)


def img_of(name):
    m = re.match(r"img_([AB])", name)
    return m.group(1) if m else None


def main():
    ex_rows, cg_rows = [], []
    extract_ok = {}
    for d in sorted(p for p in RUNS.iterdir() if p.is_dir() and not p.name.startswith(SKIP)):
        for f in sorted(d.glob("img_*.json")):
            if f.name.endswith((".meta.json", ".judge.json")):
                continue
            k = img_of(f.name)
            try:
                pred = json.loads(f.read_text(encoding="utf-8"))
                s = score(pred, ANS[k])
            except json.JSONDecodeError as e:
                s = {"json_ok": False, "extract_ok": False, "error": str(e)}
            meta_p = f.with_name(f.stem + ".meta.json")
            meta = json.loads(meta_p.read_text(encoding="utf-8")) if meta_p.exists() else {}
            stats = meta.get("stats") or {}
            row = {
                "folder": d.name, "file": f.name, "image": k,
                "json_ok": s.get("json_ok"), "sign_ok": s.get("sign_ok"),
                "feedback_sign": s.get("feedback_sign_pred"),
                "edges_ok": s.get("edges_ok"),
                "edges_missing": len(s.get("edges_missing", [])), "edges_extra": len(s.get("edges_extra", [])),
                "tf_ok": s.get("tf_ok"), "extract_ok": s.get("extract_ok"),
                "uncertain": " / ".join(s.get("uncertain", [])),
                "elapsed_s": meta.get("elapsed_s"), "tokens_per_s": stats.get("tokens_per_second"),
                "ttft_s": stats.get("time_to_first_token"),
            }
            ex_rows.append(row)
            extract_ok[(d.name, f.stem)] = bool(s.get("extract_ok"))

    # 読み取りを全部見終わってから、コード生成の結果を集める（条件Aは別フォルダの読み取りを参照するため）
    amap_p = ROOT / "inputs" / "A" / "_map.json"
    amap = json.loads(amap_p.read_text(encoding="utf-8")) if amap_p.exists() else {}
    for d in sorted(p for p in RUNS.iterdir() if p.is_dir() and not p.name.startswith(SKIP)):
        for j in sorted(d.glob("img_*.judge.json")):
            r = json.loads(j.read_text(encoding="utf-8"))
            stem = j.name[: -len(".judge.json")]
            # (表示用フォルダ名, 元の読み取りが正しいか, 重み) の組を作る
            targets = []
            if d.name == "A_codegen":
                # 同じ内容の読み取りは1回だけコード生成したので、元の各回に展開する
                for src in amap.get(stem, []):
                    sp = Path(src)
                    targets.append((f"A<-{sp.parent.name}", extract_ok.get((sp.parent.name, sp.stem))))
            elif d.name.startswith("D_"):
                # D_<model>_<t>/img_X_<hash>_<n> : 読み取りは inputs/A/img_X_<hash> と同じ内容
                base = stem.rsplit("_", 1)[0]
                oks = [extract_ok.get((Path(s).parent.name, Path(s).stem)) for s in amap.get(base, [])]
                targets.append((d.name, all(oks) if oks else None))
            elif d.name == "C" or d.name.startswith("Dtruth"):
                targets.append((d.name, True))
            else:
                targets.append((d.name, extract_ok.get((d.name, stem))))
            for folder, src_ok in targets:
                if r.get("final_ok") and src_ok is False:
                    cls = "偶然の合格（読み取りは誤り）"
                elif r.get("final_ok"):
                    cls = "成功"
                elif src_ok is False:
                    cls = "読み取りのミス"
                elif src_ok is True:
                    cls = "コード生成のミス"
                else:
                    cls = "不明"
                cg_rows.append({
                    "folder": folder, "file": f"{d.name}/{stem}.m", "image": img_of(stem),
                    "run_ok": r.get("run_ok"), "sum_signs": r.get("sum_signs"),
                    "feedback_sign": r.get("feedback_sign"), "final_value": r.get("final_value"),
                    "expected": r.get("expected_final"), "final_ok": r.get("final_ok"),
                    "input_extract_ok": src_ok, "class": cls, "error": (r.get("error") or "")[:200],
                })

    out = ROOT / "results"
    for name, rows in (("extract.csv", ex_rows), ("codegen.csv", cg_rows)):
        if rows:
            with open(out / name, "w", newline="", encoding="utf-8-sig") as fp:
                w = csv.DictWriter(fp, fieldnames=list(rows[0].keys()))
                w.writeheader()
                w.writerows(rows)

    print("== 読み取り（フォルダ × 画像: 正しく読めた数 / 回数, 符号OK, 接続OK, 伝達関数OK, 平均秒, 平均tok/s）")
    g = defaultdict(list)
    for r in ex_rows:
        g[(r["folder"], r["image"])].append(r)
    for (fo, im), rs in g.items():
        n = len(rs)
        c = lambda key: sum(1 for r in rs if r[key])
        t = [r["elapsed_s"] for r in rs if r["elapsed_s"]]
        tps = [r["tokens_per_s"] for r in rs if r["tokens_per_s"]]
        fb = ",".join(str(r["feedback_sign"]) for r in rs)
        print(f"{fo:22s} img_{im}: {c('extract_ok')}/{n}  sign {c('sign_ok')}  edges {c('edges_ok')}  tf {c('tf_ok')}"
              f"  fb[{fb}]  {sum(t)/len(t) if t else 0:.1f}s  {sum(tps)/len(tps) if tps else 0:.0f}tok/s")
    print("\n== コード生成とSimulink（フォルダ × 画像: 成功 / 回数, 分類）")
    g = defaultdict(list)
    for r in cg_rows:
        g[(r["folder"], r["image"])].append(r)
    for (fo, im), rs in g.items():
        cls = defaultdict(int)
        for r in rs:
            cls[r["class"]] += 1
        print(f"{fo:22s} img_{im}: {cls['成功']}/{len(rs)}  {dict(cls)}")


if __name__ == "__main__":
    main()
