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
- [x] Add dropdown `getOptions()` and `setOptions(newOptions, newDefault)`
- [ ] Revisit keyboard/gamepad navigation only when there is a real supported use case and willing testers; console executor support is not currently part of the target
- [ ] Add a Studio/ModuleScript-compatible build if that becomes a project goal
- [ ] Expand automated checks beyond syntax compilation once Roblox/executor global definitions are available
- [ ] Complete manual mobile/executor testing (project owner); PC testing when safe testers and a suitable environment are available
- [ ] Audit and clean up banner listeners when windows/sections are destroyed
- [x] Collapse banner customisation by default and add a compact in-library four-step custom-banner guide
- [x] Replace the duplicate large banner-height preview in Settings with a compact slider; the Home banner remains the visual preview

## Not currently supported

- Arbitrary custom fonts per control
- Arbitrary user-defined themes or full theme switching
- Resizable windows
- Gamepad navigation
- Studio-safe standalone installation

## Automated checks

A GitHub Actions workflow in the private source repository builds the official Luau compiler and runs a syntax-compilation check on `Space ui.txt`. This catches parser/compiler errors, but it is not a Roblox runtime test and does not yet perform full type analysis against Roblox and executor globals. The type-analysis stage should be added after suitable environment definitions are prepared.

## Testing notes

The public [feature test script](examples/SpaceUI-Feature-Test.lua) checks the main UI/API surface from inside a supported executor. It does not replace manual testing on each executor/device. Keybind capture requires a physical keyboard, while GIF conversion and persistent config storage depend on executor file APIs and custom-asset support.

## Cost policy

Keep the project on free GitHub and Cloudflare options where possible. Avoid paid APIs, paid asset services, subscriptions and credit-card-required tooling. Free tiers can have quotas and limits, so check them before increasing traffic.
