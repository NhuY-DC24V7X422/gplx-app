# Vẽ logo app "GPLX Pro" (chỉ có hình, không có chữ) và sinh icon cho Android, iOS.
# Chạy: python3 tool/make_logo.py   (cần thư viện Pillow)
from PIL import Image, ImageDraw

# Vẽ ở kích thước lớn rồi thu nhỏ cho nét mịn
S = 4096
BLUE_TOP = (47, 123, 224)
BLUE_BOTTOM = (23, 74, 153)
WHITE = (255, 255, 255)
GREEN = (30, 142, 62)


def ve_nen():
    # nền xanh chuyển màu từ trên xuống dưới
    img = Image.new("RGB", (S, S))
    d = ImageDraw.Draw(img)
    for y in range(S):
        t = y / (S - 1)
        mau = tuple(int(BLUE_TOP[i] * (1 - t) + BLUE_BOTTOM[i] * t) for i in range(3))
        d.line([(0, y), (S, y)], fill=mau)
    return img


def ve_logo():
    img = ve_nen()
    d = ImageDraw.Draw(img)

    # vô lăng: vòng ngoài + tâm + 3 nan
    cx, cy = S * 0.47, S * 0.47
    r = S * 0.30
    day = S * 0.06
    d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=WHITE, width=int(day))
    tam = S * 0.085
    d.ellipse([cx - tam, cy - tam, cx + tam, cy + tam], fill=WHITE)
    nan = S * 0.05
    d.rectangle([cx - r + day / 2, cy - nan / 2, cx + r - day / 2, cy + nan / 2], fill=WHITE)
    d.rectangle([cx - nan / 2, cy, cx + nan / 2, cy + r - day / 2], fill=WHITE)

    # huy hiệu dấu tích xanh lá ở góc dưới phải vô lăng (ý: thi đậu)
    bx, by, br = cx + r * 0.78, cy + r * 0.78, S * 0.11
    d.ellipse([bx - br - S * 0.015, by - br - S * 0.015, bx + br + S * 0.015, by + br + S * 0.015], fill=WHITE)
    d.ellipse([bx - br, by - br, bx + br, by + br], fill=GREEN)
    d.line(
        [(bx - br * 0.45, by + br * 0.02), (bx - br * 0.1, by + br * 0.38), (bx + br * 0.5, by - br * 0.35)],
        fill=WHITE, width=int(S * 0.03), joint="curve",
    )

    return img


def bo_goc(img, ti_le=0.22):
    # bo tròn góc cho icon Android (góc ngoài trong suốt)
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, img.size[0] - 1, img.size[1] - 1], radius=int(img.size[0] * ti_le), fill=255)
    out = img.convert("RGBA")
    out.putalpha(mask)
    return out


def main():
    logo = ve_logo()

    # ảnh logo dùng trong app (màn khởi động)
    bo_goc(logo).resize((512, 512), Image.LANCZOS).save("assets/logo/logo.png")

    # Android: mỗi thư mục mipmap một cỡ
    android = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    tron = bo_goc(logo)
    for ten, co in android.items():
        tron.resize((co, co), Image.LANCZOS).save(f"android/app/src/main/res/mipmap-{ten}/ic_launcher.png")

    # iOS: để nền vuông, không trong suốt (iOS tự bo góc)
    thu_muc = "ios/Runner/Assets.xcassets/AppIcon.appiconset/"
    ios = {
        "20x20@1x": 20, "20x20@2x": 40, "20x20@3x": 60,
        "29x29@1x": 29, "29x29@2x": 58, "29x29@3x": 87,
        "40x40@1x": 40, "40x40@2x": 80, "40x40@3x": 120,
        "60x60@2x": 120, "60x60@3x": 180,
        "76x76@1x": 76, "76x76@2x": 152,
        "83.5x83.5@2x": 167, "1024x1024@1x": 1024,
    }
    for ten, co in ios.items():
        logo.resize((co, co), Image.LANCZOS).save(f"{thu_muc}Icon-App-{ten}.png")

    print("Đã tạo logo và icon.")


main()
