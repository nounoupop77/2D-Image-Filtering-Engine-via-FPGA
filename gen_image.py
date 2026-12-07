from PIL import Image
import numpy as np

# 1) 讀圖 -> 灰階 -> 縮放成 160x120(非 4:3 的照片會被拉伸,可接受)
img = Image.open(r"D:\hwhwhwhw\4320_final_project\shared_file\PixPin_2026-12-08_00-35-57.jpg").convert("L").resize((160, 120))
a = np.array(img)                    # 120 列 x 160 行,值 0..255

# 2) 逐像素寫 hex,列優先(row-major):addr = row*160 + col,共 19,200 行
with open("image.mem", "w") as f:
    for v in a.reshape(-1):
        f.write(f"{v:02X}\n")

print("lines:", len(a.reshape(-1)))  # 應印 19200

# 3) 順便印 top_tb 三个 spot 的 golden 值(Gaussian 011,中心 (1,1)(1,2)(1,3))
k = np.array([[1,2,1],[2,4,2],[1,2,1]])
for (r, c) in [(1,1), (1,2), (1,3)]:
    w = a[r-1:r+2, c-1:c+2]
    g = int(np.sum(w * k)) >> 4
    print(f"spot: mem[{r*160+c}] = 8'h{g:02X}  (dec {g})")