"""LM Studio のローカルサーバーに画像を渡し、構造をJSONで読み取らせる（条件A・Dの前半）。

使い方の例:
  python run_local_extract.py --model google/gemma-3-4b --image ../images/img_A.png --runs 5 --tag gemma4b
  python run_local_extract.py --model qwen/qwen2.5-vl-7b --image ../images/img_B.png --runs 5 --no-schema

前提: LM Studio のサーバーが起動していて（lms server start）、モデルが読み込まれていること（lms load）。
1回ごとに次を保存する:
  runs/<tag>/<image>_<n>.json      読み取り結果（モデルの出力そのもの）
  runs/<tag>/<image>_<n>.meta.json 設定・時間・トークン数・速度
"""
import argparse
import base64
import json
import time
from pathlib import Path

import requests

ROOT = Path(__file__).resolve().parents[1]
BASE = "http://localhost:1234"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", required=True)
    ap.add_argument("--image", required=True)
    ap.add_argument("--runs", type=int, default=5)
    ap.add_argument("--tag", required=True, help="結果を入れるフォルダ名（例: A_gemma4b）")
    ap.add_argument("--seed", type=int, default=42)
    ap.add_argument("--temperature", type=float, default=0.0)
    ap.add_argument("--max-tokens", type=int, default=1024)
    ap.add_argument("--no-schema", action="store_true", help="出力の形を固定する機能を使わない")
    ap.add_argument("--vary-seed", action="store_true", help="回ごとに seed を変える（ばらつきを見るとき）")
    args = ap.parse_args()

    prompt = (ROOT / "prompts" / "extract.md").read_text(encoding="utf-8")
    schema = json.loads((ROOT / "schema" / "diagram.schema.json").read_text(encoding="utf-8"))
    schema.pop("$schema", None)
    img_path = Path(args.image).resolve()
    img_b64 = base64.b64encode(img_path.read_bytes()).decode()
    out_dir = ROOT / "runs" / args.tag
    out_dir.mkdir(parents=True, exist_ok=True)

    for n in range(1, args.runs + 1):
        seed = args.seed + n - 1 if args.vary_seed else args.seed
        body = {
            "model": args.model,
            "temperature": args.temperature,
            "max_tokens": args.max_tokens,
            "seed": seed,
            "messages": [{
                "role": "user",
                "content": [
                    {"type": "text", "text": prompt},
                    {"type": "image_url", "image_url": {"url": f"data:image/png;base64,{img_b64}"}},
                ],
            }],
        }
        if not args.no_schema:
            body["response_format"] = {
                "type": "json_schema",
                "json_schema": {"name": "block_diagram", "strict": True, "schema": schema},
            }
        t0 = time.perf_counter()
        r = requests.post(f"{BASE}/api/v0/chat/completions", json=body, timeout=1800)
        elapsed = time.perf_counter() - t0
        r.raise_for_status()
        data = r.json()
        text = data["choices"][0]["message"]["content"]
        stem = f"{img_path.stem}_{n}"
        (out_dir / f"{stem}.json").write_text(text, encoding="utf-8")
        meta = {
            "model": args.model,
            "image": img_path.name,
            "run": n,
            "seed": seed,
            "temperature": args.temperature,
            "max_tokens": args.max_tokens,
            "schema": not args.no_schema,
            "elapsed_s": round(elapsed, 2),
            "usage": data.get("usage"),
            "stats": data.get("stats"),
            "model_info": data.get("model_info"),
            "runtime": data.get("runtime"),
        }
        (out_dir / f"{stem}.meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
        tps = (data.get("stats") or {}).get("tokens_per_second")
        print(f"{stem}: {elapsed:.1f}s, tokens/s={tps}")


if __name__ == "__main__":
    main()
