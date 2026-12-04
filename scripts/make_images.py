"""公開用の線図2枚を作る。

テンプレートの FBSIGN だけを置き換えて pdflatex でPDFにし、pdftoppm でPNGにする。
ファイル名には答え（負帰還・正帰還）を入れない。対応は answers/ にだけ書く。
"""
import shutil
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEMPLATE = ROOT / "images" / "src" / "diagram_template.tex"
OUT_DIR = ROOT / "images"
DPI = 200

# img_A = 正帰還、img_B = 負帰還（名前から順番を推測できないよう、正帰還を先にした）
VARIANTS = {"img_A": "+", "img_B": "-"}


def main() -> None:
    tex = TEMPLATE.read_text(encoding="utf-8")
    for name, sign in VARIANTS.items():
        with tempfile.TemporaryDirectory() as tmp:
            tmp = Path(tmp)
            src = tmp / "diagram.tex"
            src.write_text(tex.replace("FBSIGN", sign), encoding="utf-8")
            subprocess.run(
                ["pdflatex", "-interaction=nonstopmode", "-halt-on-error", src.name],
                cwd=tmp, check=True, capture_output=True,
            )
            subprocess.run(
                ["pdftoppm", "-png", "-r", str(DPI), "-singlefile", "diagram.pdf", "diagram"],
                cwd=tmp, check=True, capture_output=True,
            )
            shutil.copy(tmp / "diagram.png", OUT_DIR / f"{name}.png")
            print(f"{name}.png  (feedback sign {sign})")


if __name__ == "__main__":
    main()
