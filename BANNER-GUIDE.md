# Add a custom SpaceUI banner

The banner editor is kept compact in Settings. Open **Settings → Banner → How to** for the short in-game guide, or use these steps:

1. **Download an image.** Supported file extensions: `.png`, `.jpg`, `.jpeg`, `.gif`, `.webp`, and `.bmp`.
2. **Open your executor's file manager/workspace.** Find the `SpaceUI_Configs` folder. SpaceUI creates it when the required file functions are available.
3. **Put the image directly inside `SpaceUI_Configs`.** Do not leave it in a nested Downloads folder.
4. **Select it in SpaceUI.** Open Settings → Banner → Customize → Config file and choose the filename.

## If the image does not appear

- Confirm the file is directly inside `SpaceUI_Configs`.
- Check that the extension is supported.
- The executor needs the file functions used by SpaceUI and `getcustomasset`.
- If those functions are unavailable, local image banners cannot be loaded in that executor.

## GIF notes

GIFs may be converted to PNG frame assets by SpaceUI. Conversion requires executor file APIs and `getcustomasset`; GIF files are limited to 3 MB and conversion is capped at 40 frames. Playback support can vary by executor.

## Developer API

```lua
SpaceUI.setBannerFile("my-banner.png")
local currentFile = SpaceUI.getBannerFile()
SpaceUI.setBannerHeight(150)
local height = SpaceUI.getBannerHeight()
SpaceUI.setBannerMotion(false)
local files = SpaceUI.listBannerFiles()
```

The current API does not expose a public `getBannerMotion()` method.
