# Use a themed title bar with native Windows caption controls

## Status

Accepted

## Context

The Workbench's standard Windows title bar was already colored to match its
theme, while the app identity remained in the navigation pane. A more integrated
window frame should bring the app identity into the title-bar area without
reimplementing caption buttons, resizing, movement, or maximize behavior.

ADR 0003 remains in force for native caption controls, high-contrast behavior, and WPF ownership of the Mica backdrop.

## Decision

Use WPF `WindowChrome` to provide a 40-DIP caption area and render the Workbench
icon and title there. Keep `WindowStyle.SingleBorderWindow` and use a full
glass frame so WPF's Mica backdrop remains visible in the title bar and window body while
Windows retains its native caption buttons. Clip the WPF root around the
window-relative DWM caption-button bounds so WPF does not paint over the
system-drawn button glyphs. Refresh that cutout when the window moves, resizes,
changes state, or changes DPI. Refresh the outer clip from the root grid's size changes so a restored-size clip cannot hide the maximized content.

When WPF enables Mica, make the custom title-bar background transparent and suppress native caption fill with `DWMWA_CAPTION_COLOR = DWMWA_COLOR_NONE` (-2). Resetting the caption color to the Windows default is insufficient because accent-colored title bars can still cover Mica. Keep the existing appearance refresh path and theme-aware text color rather than installing another backdrop controller or replacing the native buttons.

This caption use of `DWMWA_COLOR_NONE` is a compatibility-sensitive choice: Microsoft's [DWM attribute documentation](https://learn.microsoft.com/en-us/windows/win32/api/dwmapi/ne-dwmapi-dwmwindowattribute) describes that sentinel for border suppression, not explicitly for captions. Desktop rendering checks confirmed caption-fill suppression on the available Windows system. Check the returned HRESULT; if suppression is rejected, retry a themed solid native caption and restore the custom title bar's dynamic background resource. Continue logging DWM failures through the existing helper.

## Consequences

- Windows continues to provide caption buttons, resize borders, and native
  window-state behavior.
- Maximized bounds follow the active monitor's work area. The window's minimum
  size is constrained only while maximized when it exceeds that work area, then
  restored when the window returns to its normal state.
- The Workbench must keep custom title content clear of the native caption
  buttons, leave the DWM caption-button area unpainted, and preserve the
  caption region's system hit testing.
- The title bar follows the Workbench theme and shares its WPF-managed Mica backdrop when available. Unsupported configurations retain a solid themed fallback, and high contrast returns native caption colors to Windows.
- UI tests must cover the `WindowChrome` configuration and preserve the native
  frame, high-contrast fallback, maximize bounds, and theme transitions. Desktop checks must verify the actual composed title bar, not just transparent brush values, including active and inactive captions and both normal and maximized states.
