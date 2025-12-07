# Launcher Icon Generation Instructions

## R1 Theme - Royal Maroon + Gold Icon

### Design Specifications:
- **Background**: Royal Maroon Gradient (Deep Maroon #8B1E3F → Near-Black #3C0F1E)
- **Foreground**: Premium Gold Heart Icon (#D4AF37) or "VB" Monogram
- **Style**: Rounded square with subtle gloss effect and drop shadow
- **Size**: 1024x1024px base

### Required Sizes:

#### Android (mipmap folders):
- mipmap-mdpi: 48x48
- mipmap-hdpi: 72x72
- mipmap-xhdpi: 96x96
- mipmap-xxhdpi: 144x144
- mipmap-xxxhdpi: 192x192

#### iOS:
- 20pt @2x: 40x40
- 20pt @3x: 60x60
- 29pt @2x: 58x58
- 29pt @3x: 87x87
- 40pt @2x: 80x80
- 40pt @3x: 120x120
- 60pt @2x: 120x120
- 60pt @3x: 180x180
- 1024x1024 (App Store)

### Generation Tools:
1. Use `flutter_launcher_icons` package
2. Or use online tools like AppIcon.co, IconKitchen
3. Or design in Figma/Photoshop and export

### SVG Reference (assets/icons/brand_icon.svg):
```svg
<svg width="1024" height="1024" viewBox="0 0 1024 1024" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="maroonGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" style="stop-color:#8B1E3F;stop-opacity:1" />
      <stop offset="100%" style="stop-color:#3C0F1E;stop-opacity:1" />
    </linearGradient>
  </defs>
  <rect width="1024" height="1024" rx="200" fill="url(#maroonGrad)"/>
  <path d="M512 300 C400 300, 350 400, 400 500 C400 600, 450 700, 512 800 C574 700, 624 600, 624 500 C624 400, 574 300, 512 300 Z" fill="#D4AF37"/>
</svg>
```

### Implementation:
Place generated icons in:
- `android/app/src/main/res/mipmap-*/ic_launcher.png`
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

