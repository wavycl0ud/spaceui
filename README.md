# SpaceUI

A Roblox UI library made to help you build clean, modern interfaces without having to put everything together from scratch.

SpaceUI is all about smooth animations, easy customization, and making your UI feel nice to use.

## Getting started

The easiest way to load SpaceUI is with this one line:

```lua
loadstring(game:HttpGet("https://spaceui.spaceui.workers.dev/loader.lua"))()
```

The loader downloads the current SpaceUI release and runs it for you, so you don't need to manually download the library every time it gets updated.

## How to use

1. Copy the loader code above.
2. Paste it into a Roblox Lua environment that supports the functions SpaceUI needs.
3. Run your script.
4. Use the SpaceUI library in your project.

That's the basic setup. You can customize the interface and its settings from your script.

## Features

- Smooth animations and transitions
- Custom accent colours
- Custom banners
- GIF support
- Adjustable UI settings
- Optional loading animation

## Updates

SpaceUI is hosted through Cloudflare. This means the loader can fetch the latest published release from the same link, without you needing to change your loader code whenever the library is updated.

## A quick note

The library is downloaded to the client when it runs. That means people with access to the running client may still be able to inspect the code. Obfuscation or download settings can make casual access less convenient, but they cannot guarantee that the source stays private.

---

Made by **wavycl0ud**.
