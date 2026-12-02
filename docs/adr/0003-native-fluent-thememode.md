# Fluent styling uses WPF's native ThemeMode

With PowerShell 7.6 on .NET 10, WPF provides a native Fluent theme through `ThemeMode`. Workbench uses it as the base for light, dark, accent and Mica behaviour instead of hand-building Fluent resource dictionaries. A small custom dictionary covers only what the native theme lacks, such as the NavigationView-style sidebar and icon glyphs.

The window retains standard Windows borders and caption buttons. WPF owns the backdrop policy; Workbench exposes Mica through transparent window and custom title-bar backgrounds only when available. A limited DWM override suppresses native caption fill so the same backdrop remains visible behind the native buttons, while retaining themed caption text. See [the integrated title-bar decision](0008-custom-workbench-title-bar.md) for the caption-fill compatibility boundary.

When Mica is unavailable, the window and title bar use `ApplicationBackgroundBrush` and the native caption matches that solid color. If Windows rejects caption-fill suppression, retain Mica in the body but restore a solid themed title bar. In high contrast, keep opaque theme resources and return native caption and text colors to Windows.
