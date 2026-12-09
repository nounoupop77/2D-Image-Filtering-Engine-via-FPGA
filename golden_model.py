from PIL import Image
import numpy as np

img = np.array(Image.open("D:/hwhwhwhw/4320_final_project/shared_file/PixPin_2026-12-08_00-35-57.jpg").convert("L").resize((160, 120)), dtype=np.int16)
H, W = img.shape

kernels = {
    "SobelX":   np.array([[-1, 0, 1], [-2, 0, 2], [-1, 0, 1]]),
    "SobelY":   np.array([[-1, -2, -1], [0, 0, 0], [1, 2, 1]]),
    "Gaussian": np.array([[1, 2, 1], [2, 4, 2], [1, 2, 1]]),
    "Sharpen":  np.array([[0, -1, 0], [-1, 5, -1], [0, -1, 0]]),
    "Emboss":   np.array([[-2, -1, 0], [-1, 1, 1], [0, 1, 2]]),
}

for name, k in kernels.items():
    out = np.zeros((H, W), dtype=np.int16)
    for r in range(2, H):                     # 和板上一致:邊界一圈不寫,保持黑
        for c in range(2, W):
            v = int(np.sum(img[r-2:r+1, c-2:c+1] * k))   # 3x3 卷積
            out[r, c] = max(0, min(255, v))              # 和 RTL 一樣飽和到 0~255
    Image.fromarray(out.astype(np.uint8)).save(f"preview_{name}.png")
    print("saved", f"preview_{name}.png")