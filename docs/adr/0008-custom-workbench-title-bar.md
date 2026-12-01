# Use a themed title bar with native Windows caption controls

## Status

Accepted

## Context

The Workbench's standard Windows title bar was already colored to match its
theme, while the app identity remained in the navigation pane. A more integrated
window frame should bring the app identity into the title-bar area without
reimplementing caption buttons, resizing, movement, or maximize behavior.

ADR 0003 remains in force for native caption controls, high-contrast behavior,
and a solid caption over the WPF-managed Mica body.

## Decision

Use WPF `WindowChrome` to provide a 40-DIP caption area and render the Workbench
icon and title there. Keep `WindowStyle.SingleBorderWindow` and use a full
glass frame so WPF's Mica backdrop remains visible in the window body while
Windows retains its native caption buttons. Clip the WPF root around the
window-relative DWM caption-button bounds so WPF does not paint over the
system-drawn button glyphs. Refresh that cutout when the window moves, resizes,
changes state, or changes DPI. Keep the theme-aware DWM caption-color and
backdrop handling.

## Consequences

- Windows continues to provide caption buttons, resize borders, and native
  window-state behavior.
- Maximized bounds follow the active monitor's work area. The window's minimum
  size is constrained only while maximized when it exceeds that work area, then
  restored when the window returns to its normal state.
- The Workbench must keep custom title content clear of the native caption
  buttons, leave the DWM caption-button area unpainted, and preserve the
  caption region's system hit testing.
- The title bar must follow the Workbench theme while remaining solid; Mica
  stays in the window body.
- UI tests must cover the `WindowChrome` configuration and preserve the native
  frame, high-contrast fallback, maximize bounds, and theme transitions.
