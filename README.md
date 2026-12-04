# hybrid-llm-blockdiagram-simulink

制御ブロック線図の画像から構造を読み取り、Simulinkのモデルを作って動かすまでを、
**ローカルLLM（LM Studio）とクラウドのLLM（Claude）で分担**して試した実験のコードと結果です。

- 使った図は、公開用に自作した2枚だけです（違いはフィードバックの符号1文字だけ）。
- 2枚だけの結果なので、モデルの優劣を一般化するものではありません。「この条件ではこうなった」という記録です。
- 解説記事：[「読むのはローカル、書くのはクラウド」ブロック線図→Simulinkを VRAM 8GB で試したら、符号1つで答えが1から1/3に変わった（Zenn）](https://zenn.dev/hutian000/articles/4f2add5d6c271a)

## 結果のまとめ
| 条件 | 読み取り | コード生成 | 結果 |
|---|---|---|---|
| A | qwen3-vl-8b（ローカル） | Claude | 20/20 合格 |
| A | gemma-3-12b / gemma-3-4b（ローカル） | Claude | 4/40 合格（失敗はすべて読み取りのミス） |
| B | Claude | Claude | 10/10 合格 |
| C | 正解のJSON | Claude | 10/10 合格 |
| D | ローカル | ローカル | 0/36（Simulink APIの誤りで実行時エラー） |

画像の解像度を下げると、qwen3-vl-8b・gemma-3-12b・Claude のいずれも、正帰還の「＋」を「−」と読み、
Simulinkはエラーなしで最終値 1/3（正しくは 1）を返しました。詳しくは次の2つを参照してください。

- [results/main_2026-12-04.md](results/main_2026-12-04.md)：本番の結果
- [results/deg_2026-12-04.md](results/deg_2026-12-04.md)：読み取りにくい画像での結果

## 線図
| 画像 | 内容 | 単位ステップの最終値 |
|---|---|---|
| `images/img_A.png` | 1/(s+2)、ユニティの**正帰還** | 1（閉ループ 1/(s+1)） |
| `images/img_B.png` | 1/(s+2)、ユニティの**負帰還** | 1/3（閉ループ 1/(s+3)） |

## 環境（実験時）
| 項目 | 内容 |
|---|---|
| GPU / RAM | NVIDIA GeForce RTX 4060 Ti（VRAM 8GB）／ 32GB |
| OS | Windows 11 |
| MATLAB | R2025a（Simulink） |
| ローカルLLM | LM Studio 0.4.29、llama.cpp CUDA12 ランタイム 2.84.0 |
| ローカルモデル | google/gemma-3-4b（Q4_K_M）、qwen/qwen3-vl-8b（Q4_K_M）、google/gemma-3-12b（QAT Q4_0、GPU 75%） |
| Claude | Claude Code のサブエージェント（Claude Opus 5.5）。毎回、正解を知らない新しいサブエージェントで実行 |
| Python | 3.12（`requests`、`Pillow`） |
| LaTeX | TeX Live（`pdflatex`、`pdftoppm`）※画像を作り直すときだけ |

## 再現の手順
```powershell
# 1. 線図を作る（images/ に同じものが入っているので、省略してよい）
python scripts/make_images.py
python scripts/make_degraded.py

# 2. LM Studio のサーバーを起動し、モデルを読み込む
lms server start
lms load qwen/qwen3-vl-8b --gpu max --context-length 4096

# 3. ローカルLLMで読み取る（結果は runs/<tag>/ に入る）
python scripts/run_local_extract.py --model qwen/qwen3-vl-8b --image images/img_A.png --runs 5 --tag A_qwen3vl8b_t0

# 4. 読み取り結果を採点する
python scripts/score_extract.py runs/A_qwen3vl8b_t0/img_A_1.json answers/img_A.json

# 5. コード生成：prompts/codegen.md と読み取り結果のJSONを Claude（または run_local_codegen.py）に渡し、
#    runs/<tag>/img_A_1.m のように保存する

# 6. MATLAB で .m を実行し、Simulinkのモデルを判定する
matlab -batch "addpath('matlab'); judge_dir('runs/<tag>')"

# 7. 集計する
python scripts/summarize.py
python scripts/summarize_deg.py
```

## フォルダ
| パス | 内容 |
|---|---|
| `prompts/` | 読み取り用・コード生成用のプロンプト（全条件で共通） |
| `schema/diagram.schema.json` | 読み取り結果のJSONの形（LM Studioの出力の形の固定にも使う） |
| `answers/` | 正解のJSON |
| `inputs/` | コード生成に渡した入力（C：正解、A：ローカルの読み取り結果を重複なしにしたもの） |
| `images/` | 線図（`deg/` は解像度・符号の大きさを変えたもの） |
| `scripts/` | 画像の作成、ローカルLLMの実行、採点、集計 |
| `matlab/` | 生成された .m を実行して判定する `judge_m.m` / `judge_dir.m`、動作確認用の例 |
| `runs/` | すべての実行の出力（読み取りJSON、生成された .m、判定結果） |
| `results/` | 集計の表とまとめ |

## 判定のしかた
- 読み取り：符号・接続・伝達関数を、IDの付け方に左右されずに正解と比べる（`scripts/score_extract.py`）。
- Simulink：モデルを直接調べ、Sumの各入力の符号を「つながっている相手」で判定し、10秒後の出力が期待値の ±1e-3 以内かを見る（`matlab/judge_m.m`）。
- 最終値だけで判定すると、読み取りが誤っていても偶然一致することがある（`results/main_2026-12-04.md` の「偶然の合格」）。

## ライセンス
MIT License（[LICENSE](LICENSE)）
