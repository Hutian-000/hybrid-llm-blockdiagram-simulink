"""LM Studio のローカルモデルに、構造JSONから .m を書かせる（条件Dの後半）。

使い方:
  python run_local_codegen.py --model qwen/qwen3-vl-8b --tag D_qwen3vl8b_t07 --runs 5 --temperature 0.7 --vary-seed inputs/A/img_A_xxx.json
出力: runs/<tag>/<入力の名前>_<n>.m と .meta.json
"""
import argparse
import json
import re
import time
from pathlib import Path

import requests

ROOT = Path(__file__).resolve().parents[1]
BASE = "http://localhost:1234"


def strip_fences(text: str) -> str:
    m = re.search(r"```(?:matlab|m)?\s*\n(.*?)```", text, re.S)
    return (m.group(1) if m else text).strip() + "\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", required=True)
    ap.add_argument("--tag", required=True)
    ap.add_argument("--runs", type=int, default=1)
    ap.add_argument("--seed", type=int, default=42)
    ap.add_argument("--temperature", type=float, default=0.0)
    ap.add_argument("--vary-seed", action="store_true")
    ap.add_argument("--max-tokens", type=int, default=2048)
    ap.add_argument("inputs", nargs="+")
    args = ap.parse_args()

    prompt = (ROOT / "prompts" / "codegen.md").read_text(encoding="utf-8")
    out_dir = ROOT / "runs" / args.tag
    out_dir.mkdir(parents=True, exist_ok=True)
    for path in map(Path, args.inputs):
        for n in range(1, args.runs + 1):
            seed = args.seed + n - 1 if args.vary_seed else args.seed
            body = {
                "model": args.model, "temperature": args.temperature, "seed": seed,
                "max_tokens": args.max_tokens,
                "messages": [{"role": "user", "content": prompt + path.read_text(encoding="utf-8")}],
            }
            t0 = time.perf_counter()
            r = requests.post(f"{BASE}/api/v0/chat/completions", json=body, timeout=1800)
            elapsed = time.perf_counter() - t0
            r.raise_for_status()
            data = r.json()
            raw = data["choices"][0]["message"]["content"]
            stem = f"{path.stem}_{n}"
            (out_dir / f"{stem}.m").write_text(strip_fences(raw), encoding="utf-8")
            meta = {"model": args.model, "input": str(path), "run": n, "seed": seed,
                    "temperature": args.temperature, "elapsed_s": round(elapsed, 2),
                    "usage": data.get("usage"), "stats": data.get("stats"), "raw_output": raw}
            (out_dir / f"{stem}.meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
            print(f"{args.tag}/{stem}: {elapsed:.1f}s")


if __name__ == "__main__":
    main()
