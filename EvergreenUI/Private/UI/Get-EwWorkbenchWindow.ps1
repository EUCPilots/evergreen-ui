Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-EwWorkbenchWindow {
    [CmdletBinding()]
    [OutputType([object])]
    param()

    if (-not $IsWindows) {
        throw 'Evergreen Workbench requires Windows because its user interface uses WPF.'
    }

    Add-Type -AssemblyName PresentationFramework -ErrorAction Stop
    $moduleRoot = Split-Path -Path $script:ewModulePath -Parent
    $xamlPath = Join-Path -Path $moduleRoot -ChildPath 'Resources\EvergreenWorkbench.xaml'
    if (-not (Test-Path -LiteralPath $xamlPath -PathType Leaf)) {
        throw "Workbench XAML resource was not found: $xamlPath"
    }

    Write-Verbose -Message "EvergreenUI: Loading Workbench XAML from $xamlPath"
    $reader = [System.Xml.XmlReader]::Create($xamlPath)
    try {
        $window = [System.Windows.Markup.XamlReader]::Load($reader)
    }
    finally {
        $reader.Dispose()
    }
    if ($window -isnot [System.Windows.Window]) {
        throw "Workbench XAML did not create a WPF Window: $xamlPath"
    }

    $iconPath = Join-Path -Path $moduleRoot -ChildPath 'Resources\evergreenbulb.png'
    Write-Verbose -Message "EvergreenUI: Loading Workbench window icon from $iconPath"
    try {
        $icon = [System.Windows.Media.Imaging.BitmapImage]::new()
        $icon.BeginInit()
        $icon.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
        $icon.UriSource = [System.Uri]::new($iconPath, [System.UriKind]::Absolute)
        $icon.EndInit()
        $window.Icon = $icon
        Write-Verbose -Message "EvergreenUI: Loaded Workbench window icon from $iconPath"
    }
    catch {
        Write-Warning -Message "EvergreenUI: Could not load the Workbench window icon from ${iconPath}: $($_.Exception.Message)"
    }

    $templateDescriptor = [System.ComponentModel.DependencyPropertyDescriptor]::FromProperty(
        [System.Windows.Controls.Control]::TemplateProperty, [System.Windows.Controls.TextBox]
    )
    $positionSearchClearButton = [System.EventHandler]{
        param($eventSource)
        $null = $eventSource.ApplyTemplate()
        if ($null -ne $eventSource.Template) {
            $clearButton = $eventSource.Template.FindName('DeleteButton', $eventSource)
            if ($clearButton -is [System.Windows.Controls.Button]) {
                $clearButton.Margin = [System.Windows.Thickness]::new(0, 4, 36, 4)
            }
        }
    }
    foreach ($name in @('AppSearchBox', 'IntuneDefinitionSearchBox', 'PackageDefinitionsSearchBox', 'InstallDefinitionsSearchBox')) {
        $searchBox = $window.FindName($name)
        $templateDescriptor.AddValueChanged($searchBox, $positionSearchClearButton)
        $window.Add_Loaded({
            $positionSearchClearButton.Invoke($searchBox, [EventArgs]::Empty)
        }.GetNewClosure())
        $window.Add_Closed({
            $templateDescriptor.RemoveValueChanged($searchBox, $positionSearchClearButton)
        }.GetNewClosure())
    }

    $navigationColumn = $window.FindName('NavigationColumn')
    $navigationPane = $window.FindName('NavigationPane')
    $navigationBrand = $window.FindName('NavigationBrand')
    $navigationItems = $window.FindName('NavigationItems')
    $navigationStack = $window.FindName('NavigationItemsStack')
    $navigationFooter = $window.FindName('NavigationFooter')
    $navigationIndicator = $window.FindName('NavigationSelectionIndicator')
    $navigationButtons = @('NavApps', 'NavLibrary', 'NavPackages', 'NavIntune', 'NavNerdio', 'NavSettings', 'NavAbout') |
        ForEach-Object { $window.FindName($_) }
    $showIndicator = ${function:Show-EwWorkbenchNavigationIndicator}
    $updateIndicator = {
        param([bool]$animate)
        foreach ($button in $navigationButtons) {
            if ($button.IsChecked) {
                & $showIndicator -Container $navigationItems -Indicator $navigationIndicator `
                    -SelectedItem $button -Animate $animate
                break
            }
        }
    }.GetNewClosure()
    foreach ($button in $navigationButtons) {
        $button.Add_Checked({
            & $showIndicator -Container $navigationItems -Indicator $navigationIndicator -SelectedItem $args[0] `
                -Animate ([System.Windows.SystemParameters]::ClientAreaAnimation)
        }.GetNewClosure())
        $button.Add_SizeChanged({ & $updateIndicator -animate $false }.GetNewClosure())
    }
    $navigationStack.Add_SizeChanged({ & $updateIndicator -animate $false }.GetNewClosure())
    $navigationFooter.Add_SizeChanged({ & $updateIndicator -animate $false }.GetNewClosure())
    $window.Add_Loaded({ & $updateIndicator -animate $false }.GetNewClosure())
    foreach ($name in @('PackagesTabControl', 'IntuneTabControl', 'NerdioTabControl')) {
        Initialize-EwWorkbenchProviderTab -Tabs $window.FindName($name)
    }
    $window.Add_SizeChanged({
        $compact = $args[0].ActualWidth -lt 1600
        $navigationColumn.Width = [System.Windows.GridLength]::new($(if ($compact) { 64 } else { 200 }))
        $navigationPane.Padding = [System.Windows.Thickness]::new($(if ($compact) { 4 } else { 16 }))
        $navigationBrand.Visibility = if ($compact) { 'Collapsed' } else { 'Visible' }
        $navigationItems.Tag = $compact
    }.GetNewClosure())
    foreach ($provider in 'Intune', 'Nerdio') {
        $m365Layout = $window.FindName("${provider}M365Layout")
        $m365Form = $window.FindName("${provider}M365Form")
        $m365SummaryPane = $window.FindName("${provider}M365SummaryPane")
        $rowNames = @("${provider}M365LoadButton", "${provider}M365PreviewBuildButton", "${provider}M365BuildButton")
        if ($provider -eq 'Intune') {
            $rowNames += 'IntuneM365TargetsButton', 'IntuneM365RecoveryLoadButton'
        }
        else {
            $rowNames += 'NerdioM365AttestToggle'
        }
        $m365Rows = @($rowNames | ForEach-Object { $window.FindName($_).Parent })
        $updateM365Layout = {
            if ($m365Layout.ActualWidth -le 0 -or $m365Form.ActualWidth -le 0) {
                return
            }
            $requiredFormWidth = 0
            foreach ($row in $m365Rows) {
                if ($row.ActualWidth -le 0) {
                    continue
                }
                $buttonsWidth = 0
                foreach ($child in $row.Children) {
                    $buttonsWidth += $child.DesiredSize.Width
                }
                $rowWidth = $buttonsWidth + $m365Form.ActualWidth - $row.ActualWidth
                $requiredFormWidth = [Math]::Max($requiredFormWidth, $rowWidth)
            }
            if ($requiredFormWidth -le 0) {
                return
            }
            $requiredWidth = $requiredFormWidth + $m365Form.Margin.Left + $m365Form.Margin.Right +
                $m365SummaryPane.Width + $m365SummaryPane.Margin.Left + $m365SummaryPane.Margin.Right +
                [System.Windows.SystemParameters]::VerticalScrollBarWidth
            $visibility = if ($m365Layout.ActualWidth -lt $requiredWidth) {
                [System.Windows.Visibility]::Collapsed
            }
            else {
                [System.Windows.Visibility]::Visible
            }
            if ($m365SummaryPane.Visibility -ne $visibility) {
                $m365SummaryPane.Visibility = $visibility
            }
        }.GetNewClosure()
        $m365Layout.Add_SizeChanged({ & $updateM365Layout }.GetNewClosure())
        $m365Form.Add_SizeChanged({ & $updateM365Layout }.GetNewClosure())
        foreach ($row in $m365Rows) {
            $row.Add_SizeChanged({ & $updateM365Layout }.GetNewClosure())
            foreach ($child in $row.Children) {
                $child.Add_SizeChanged({ & $updateM365Layout }.GetNewClosure())
            }
        }
    }
    $activityLog = $window.FindName('ActivityLog')
    $resizeLog = {
        param([double]$change)
        $activityLog.Height = [Math]::Clamp($activityLog.Height + $change, 60, 300)
    }.GetNewClosure()
    $logResizeThumb = $window.FindName('ActivityLogResizeThumb')
    $logResizeThumb.Add_DragDelta({
        $dragArgs = $args[1]
        & $resizeLog -change (-$dragArgs.VerticalChange)
    }.GetNewClosure())
    $logResizeThumb.Add_KeyDown({
        $keyArgs = $args[1]
        if ($keyArgs.Key -eq [System.Windows.Input.Key]::Up) {
            & $resizeLog -change 10
            $keyArgs.Handled = $true
        }
        elseif ($keyArgs.Key -eq [System.Windows.Input.Key]::Down) {
            & $resizeLog -change -10
            $keyArgs.Handled = $true
        }
    }.GetNewClosure())

    Initialize-EwWorkbenchWindowAppearance -Window $window
    Initialize-EwWorkbenchCaptionButtonCutout -Window $window
    Initialize-EwWorkbenchMaximizeWorkArea -Window $window
    return $window
}
