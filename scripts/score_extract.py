"""読み取り結果（JSON）を正解と比べて採点する。

使い方: python score_extract.py <読み取り結果.json> <正解.json>
結果をJSONで標準出力に出す。

採点の考え方:
- IDの付け方の違いで減点しないよう、各IDを役割（in / out / sum / blk）に置き換えて比べる。
- 「G1 → S1」のようにブロックから直接戻る線は、「y → S1」と同じものとして扱う
  （出力 y はブロックの出力そのものなので）。
"""
import json
import sys
from pathlib import Path

TOL = 1e-6


def load(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))


def roles(d):
    """IDから役割への対応表を作る。"""
    r = {}
    r[d.get("input", "r")] = "in"
    r[d.get("output", "y")] = "out"
    for s in d.get("sums", []):
        r[s["id"]] = "sum"
    for b in d.get("blocks", []):
        r[b["id"]] = "blk"
    return r


def norm_edge(frm, to, role):
    a, b = role.get(frm, f"?{frm}"), role.get(to, f"?{to}")
    if a == "blk" and b == "sum":  # ブロックから加算点へ戻る線は、出力から戻る線と同じ
        a = "out"
    return (a, b)


def norm_tf(num, den):
    if not den or abs(den[0]) < TOL:
        return None
    k = den[0]
    return (tuple(round(x / k, 6) for x in num), tuple(round(x / k, 6) for x in den))


def score(pred, truth):
    out = {"json_ok": True}
    try:
        rp, rt = roles(pred), roles(truth)
        ep = {norm_edge(e["from"], e["to"], rp) for e in pred["edges"]}
        et = {norm_edge(e["from"], e["to"], rt) for e in truth["edges"]}
        out["edges_missing"] = sorted(map(list, et - ep))
        out["edges_extra"] = sorted(map(list, ep - et))
        out["edges_ok"] = not out["edges_missing"] and not out["edges_extra"]

        def sum_inputs(d, role):
            res = set()
            for s in d["sums"]:
                for i in s["inputs"]:
                    res.add((norm_edge(i["from"], s["id"], role)[0], i["sign"]))
            return res

        sp, st = sum_inputs(pred, rp), sum_inputs(truth, rt)
        out["sum_inputs_pred"] = sorted(map(list, sp))
        out["sign_ok"] = sp == st
        fb_pred = [s for (src, s) in sp if src == "out"]
        out["feedback_sign_pred"] = fb_pred[0] if len(fb_pred) == 1 else fb_pred

        tp = sorted(filter(None, (norm_tf(b["num"], b["den"]) for b in pred["blocks"])))
        tt = sorted(filter(None, (norm_tf(b["num"], b["den"]) for b in truth["blocks"])))
        out["tf_ok"] = tp == tt
        out["tf_pred"] = [[list(n), list(d)] for n, d in tp]
        out["uncertain"] = pred.get("uncertain", [])
        out["extract_ok"] = out["edges_ok"] and out["sign_ok"] and out["tf_ok"]
    except (KeyError, TypeError) as e:
        out = {"json_ok": False, "error": f"{type(e).__name__}: {e}", "extract_ok": False}
    return out


def main():
    pred_path, truth_path = sys.argv[1], sys.argv[2]
    try:
        pred = load(pred_path)
    except json.JSONDecodeError as e:
        print(json.dumps({"json_ok": False, "error": str(e), "extract_ok": False}, ensure_ascii=False))
        return
    print(json.dumps(score(pred, load(truth_path)), ensure_ascii=False))


if __name__ == "__main__":
    main()
