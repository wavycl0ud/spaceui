# SpaceUI development roadmap

Current public release: **1.2.0**.

This roadmap distinguishes implemented source features from work that still needs development or runtime verification.

## Implemented in the current source

- [x] Window creation, visibility controls, floating toggle and destruction
- [x] Responsive scaling and touch/mouse interaction
- [x] Animated tab-page transitions
- [x] Tabs and sections, including tab/section removal and tab ordering
- [x] Buttons, toggles, sliders, single-select dropdowns and multi-select dropdowns
- [x] Text inputs, labels, paragraphs and dividers
- [x] Per-control keybind assignment for physical keyboards
- [x] Accent colour picker with a larger selected swatch
- [x] Notifications and haptic feedback
- [x] Built-in appearance settings, including button size, text boost and UI scale
- [x] Banner presets, local image selection, catalog preview and apply/download flow
- [x] Adjustable banner height (90–200 px), with a live preview and Home banner synchronisation
- [x] Banner height persistence in automatic settings and named config snapshots
- [x] GIF-to-PNG-frame conversion and frame-based banner playback (executor file/custom-asset support required)
- [x] Black-hole loading animation with a Settings toggle and a progress callback API
- [x] Confirmation dialog and control visibility/enabled/text/value/order helpers
- [x] Config save/load/list/delete
- [x] Schema-versioned config snapshots, validation and JSON import/export (schema v3; older v2 exports and legacy snapshots accepted)
- [x] Executor capability reporting
- [x] Cleanup of tracked window connections on window destruction
- [x] Removed the embedded Discord webhook and automatic error/feedback reporting path

- [x] Add a public feature-test example covering window creation, tabs, sections, controls and API helpers

## Still to do

- [ ] Add consistent typed documentation and return-object contracts for every control
- [ ] Add an API to update dropdown options in place
- [ ] Add gamepad navigation and focus management
- [ ] Add a Studio/ModuleScript-compatible build if that becomes a project goal
- [ ] Add automated Luau syntax/static checks
- [ ] Complete manual PC, mobile, and gamepad testing across supported executors
- [ ] Audit and clean up banner listeners when windows/sections are destroyed

## Not currently supported

- Arbitrary custom fonts per control
- Arbitrary user-defined themes or full theme switching
- Resizable windows
- Gamepad navigation
- Studio-safe standalone installation

## Testing notes

The public [feature test script](examples/SpaceUI-Feature-Test.lua) checks the main UI/API surface from inside a supported executor. It does not replace manual testing on each executor/device. Keybind capture requires a physical keyboard, while GIF conversion and persistent config storage depend on executor file APIs and custom-asset support.

## Cost policy

Keep the project on free GitHub and Cloudflare options where possible. Avoid paid APIs, paid asset services, subscriptions and credit-card-required tooling. Free tiers can have quotas and limits, so check them before increasing traffic.
