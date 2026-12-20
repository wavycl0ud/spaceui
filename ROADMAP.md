# SpaceUI development roadmap

This roadmap separates features verified in the current source from work that is still needed. It is not a promise that every executor supports every capability.

## Already present in the source

- [x] Window creation, visibility controls and destruction
- [x] Tabs and sections
- [x] Buttons, toggles, sliders and dropdowns
- [x] Text inputs, labels, paragraphs and dividers
- [x] Accent colour picker
- [x] Notifications
- [x] Built-in appearance settings
- [x] Banner selection/customisation
- [x] Config save, load, list and delete (executor file APIs required for persistence)
- [x] Basic touch/mouse interaction and responsive scaling
- [x] Cleanup of tracked window connections during destroy

## Recommended next improvements

- [x] Add a configurable keyboard shortcut to toggle the window (Right Shift by default, Escape to hide; touch toggle remains available)
- [ ] Add confirmation dialogs and a general modal API
- [ ] Add multi-select dropdowns (keep the existing single-select dropdown)
- [ ] Add public methods to update control labels, values, options and enabled/visible state
- [ ] Add consistent control return objects and type annotations/documentation
- [ ] Add tab/section/control removal and reordering APIs
- [ ] Add configuration validation, versioning and import/export
- [ ] Add a clear capability check for executor file, HTTP and asset functions
- [ ] Add a Studio/ModuleScript-compatible build if that is a project goal
- [ ] Add automated static checks and a manual test checklist for desktop and mobile
- [x] Removed the embedded Discord webhook, automatic error reporting and feedback/crash-report submission path from the source and deployed release

## Not currently confirmed as supported

These should not be advertised until implemented and tested:

- Custom fonts as a public per-control API
- Arbitrary themes/preset theme switching
- Resizable windows
- General-purpose confirmation dialogs
- Per-control keybind widgets and gamepad navigation
- Multi-select controls
- Public tab/section deletion
- Full control enable/disable and visibility methods

## Cost policy

The project can continue using GitHub's free repository hosting and the existing Cloudflare Workers setup within its free quotas. Avoid adding paid APIs, paid asset services, paid build systems or subscriptions. Check current provider quotas before increasing traffic; free tiers can have limits and may change.
