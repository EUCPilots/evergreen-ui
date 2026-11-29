---
description: '.NET WPF component and application patterns'
applyTo: '**/*.xaml, **/*.cs'
---

## Summary

These instructions guide GitHub Copilot to assist with building high-quality, maintainable, and performant WPF applications using the MVVM pattern. It includes best practices for XAML, data binding, UI responsiveness, and .NET performance.

## Ideal project types

- Desktop applications using C# and WPF
- Applications following the MVVM (Model-View-ViewModel) design pattern
- Projects using .NET 8.0 or later
- UI components built in XAML
- Solutions emphasizing performance and responsiveness

## Goals

- Generate boilerplate for `INotifyPropertyChanged` and `RelayCommand`
- Suggest clean separation of ViewModel and View logic
- Encourage use of `ObservableCollection<T>`, `ICommand`, and proper binding
- Recommend performance tips (e.g., virtualization, async loading)
- Avoid tightly coupling code-behind logic
- Produce testable ViewModels

## Example prompt behaviors

### ✅ Good Suggestions
- "Generate a ViewModel for a login screen with properties for username and password, and a LoginCommand"
- "Write a XAML snippet for a ListView that uses UI virtualization and binds to an ObservableCollection"
- "Refactor this code-behind click handler into a RelayCommand in the ViewModel"
- "Add a loading spinner while fetching data asynchronously in WPF"

### ❌ Avoid
- Suggesting business logic in code-behind
- Using static event handlers without context
- Generating tightly coupled XAML without binding
- Suggesting WinForms or UWP approaches

## Technologies to prefer
- C# with .NET 8.0+
- XAML with MVVM structure
- `CommunityToolkit.Mvvm` or custom `RelayCommand` implementations
- Async/await for non-blocking UI
- `ObservableCollection`, `ICommand`, `INotifyPropertyChanged`

## Common Patterns to Follow
- ViewModel-first binding
- Dependency Injection using .NET or third-party containers (e.g., Autofac, SimpleInjector)
- XAML naming conventions (PascalCase for controls, camelCase for bindings)
- Avoiding magic strings in binding (use `nameof`)

## Workbench search boxes

Use the Apps search box in `EvergreenUI\Resources\EvergreenWorkbench.xaml` as the reference when implementing or changing a Workbench search box:

- Place the `TextBox` and search icon in an overlay `Grid` with `Width="315"` and `MinHeight="32"`. Use `Padding="8,4,32,4"` and `VerticalContentAlignment="Center"` on the text box; let the height grow for larger text.
- Use a non-interactive `TextBlock` for the persistent right-aligned search icon: `Text="&#xE721;"`, `FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets"`, `FontSize="16"`, `Foreground="{DynamicResource TextFillColorSecondaryBrush}"`, `VerticalAlignment="Center"`, `Margin="0,0,10,0"`, and `IsHitTestVisible="False"`.
- Start with an empty text box without placeholder text. Give it a descriptive tooltip and `AutomationProperties.Name` for the search context.
- Preserve the WPF template's clear button. Register each search box with the template-change, window-load, and window-close handling in `EvergreenUI\Private\UI\Get-EwWorkbenchWindow.ps1`, which positions `DeleteButton` with margin `0,4,36,4` so it does not overlap the search icon.
- Filter the relevant items on `TextChanged` without requiring a submit action. Follow `Initialize-EwWorkbenchView.ps1` and `Invoke-EwWorkbenchAppList.ps1`: use case-insensitive substring matching on the relevant fields, show all items for empty or whitespace-only input, and update any associated result count and selection.
- When search shares a toolbar with a count and actions, follow `AppsSearchToolbar`: use a wrapping layout and keep the count, separator, and actions together when the available width narrows.
- Cover the search behavior and layout in the relevant UI tests, including the empty and populated states, clear-button operation and non-overlap, larger text, and light and dark themes. See `tests\EvergreenUI.UI.Tests.ps1` for the Apps example.

## Sample Instruction Snippets Copilot Can Use

```csharp
public class MainViewModel : ObservableObject
{
    [ObservableProperty]
    private string userName;

    [ObservableProperty]
    private string password;

    [RelayCommand]
    private void Login()
    {
        // Add login logic here
    }
}
```

```xml
<StackPanel>
    <TextBox Text="{Binding UserName, UpdateSourceTrigger=PropertyChanged}" />
    <PasswordBox x:Name="PasswordBox" />
    <Button Content="Login" Command="{Binding LoginCommand}" />
</StackPanel>
```
