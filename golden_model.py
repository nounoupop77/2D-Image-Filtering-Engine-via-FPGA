from PIL import Image
import numpy as np

# golden model: 直接讀 DUT 實際載入的 image.mem($readmemh 格式),
# 保證 golden 與板子/模擬的刺激完全一致。
W, H = 160, 120
IMG_PATH = r"D:\hwhwhwhw\4320_final_project\shared_file\image.mem"

vals = [int(s, 16) for s in open(IMG_PATH) if s.strip()]
assert len(vals) == W * H, f"image.mem 應有 {W*H} 行,實際 {len(vals)}"
img = np.array(vals, dtype=np.int16).reshape(H, W)

kernels = {
    "SobelX":   np.array([[-1, 0, 1], [-2, 0, 2], [-1, 0, 1]]),
    "SobelY":   np.array([[-1, -2, -1], [0, 0, 0], [1, 2, 1]]),
    "Gaussian": np.array([[1, 2, 1], [2, 4, 2], [1, 2, 1]]),
    "Sharpen":  np.array([[0, -1, 0], [-1, 5, -1], [0, -1, 0]]),
    "Emboss":   np.array([[-2, -1, 0], [-1, 1, 1], [0, 1, 2]]),
}

# RTL(conv_engine.v)的正規化表:只有 Gaussian(kernel_sel=3)會 >>>4,其餘原樣
SHIFTS = {"Gaussian": 4}

for name, k in kernels.items():
    out = np.zeros((H, W), dtype=np.int16)   # 邊界保持 0(RTL 不寫邊界,顯示為黑)
    shift = SHIFTS.get(name)
    for r in range(1, H - 1):                # 中心 (r,c):r = 1..118, c = 1..158
        for c in range(1, W - 1):
            v = int(np.sum(img[r-1:r+2, c-1:c+2] * k))   # 中心 (r,c) 的 3x3 窗口
            if shift is not None:
                v = v >> shift       # Verilog >>> 對負數是 floor,Python >> 相同
            out[r, c] = max(0, min(255, v))              # 與 RTL 相同的飽和
    Image.fromarray(out.astype(np.uint8)).save(f"preview_{name}.png")
    print("saved", f"preview_{name}.png")

# self-check:對照 TB 的三個 spot(中心 (1,1..3),期望 DC/DE/E1)
gk = kernels["Gaussian"]
for x in (1, 2, 3):
    v = int(np.sum(img[0:3, x-1:x+2] * gk)) >> 4
    print(f"spot mem[{160+x}] (center 1,{x}) = 0x{v:02X}")
