"""読み取りにくい画像（弱い画像）を作る。元のTikZから作るので、違いは指定した条件だけ。

条件:
  res200 / res100 / res72 / res50 / res36 : 解像度（dpi）を下げる（200 が本番と同じ）
  tiny_res200 / tiny_res72 / tiny_res50   : 加算点の符号の文字を \\tiny にし、さらに解像度を下げる
出力: images/deg/<条件>/img_A.png, img_B.png（img_A は正帰還、img_B は負帰還）
"""
import shutil
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEMPLATE = ROOT / "images" / "src" / "diagram_template.tex"
OUT = ROOT / "images" / "deg"
SIGNS = {"img_A": "+", "img_B": "-"}
VARIANTS = {
    "res200": (200, False), "res100": (100, False), "res72": (72, False),
    "res50": (50, False), "res36": (36, False),
    "tiny_res200": (200, True), "tiny_res72": (72, True), "tiny_res50": (50, True),
}


def build(tex: str, dpi: int, dest: Path) -> None:
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        (tmp / "d.tex").write_text(tex, encoding="utf-8")
        subprocess.run(["pdflatex", "-interaction=nonstopmode", "-halt-on-error", "d.tex"],
                       cwd=tmp, check=True, capture_output=True)
        subprocess.run(["pdftoppm", "-png", "-r", str(dpi), "-singlefile", "d.pdf", "d"],
                       cwd=tmp, check=True, capture_output=True)
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy(tmp / "d.png", dest)


def main():
    base = TEMPLATE.read_text(encoding="utf-8")
    for vname, (dpi, tiny) in VARIANTS.items():
        for img, sign in SIGNS.items():
            tex = base
            if tiny:
                # 2つの符号（入力側の + とフィードバック側）の両方を小さくする
                tex = tex.replace("node[pos=0.85, above] {$+$}", "node[pos=0.85, above] {\\tiny$+$}")
                tex = tex.replace("{$FBSIGN$}", "{\\tiny$FBSIGN$}")
            tex = tex.replace("FBSIGN", sign)
            build(tex, dpi, OUT / vname / f"{img}.png")
        print(vname)


if __name__ == "__main__":
    main()
