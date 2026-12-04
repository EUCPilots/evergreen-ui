Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Invoke-EwWorkbenchComboBoxDropDownShadow {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [System.Windows.Controls.ComboBox]$ComboBox
    )

    $popup = $ComboBox.Template.FindName('PART_Popup', $ComboBox)
    if ($popup -isnot [System.Windows.Controls.Primitives.Popup] -or
        $popup.Child -isnot [System.Windows.FrameworkElement]) {
        throw "The dropdown template for '$($ComboBox.Name)' does not expose a popup child."
    }

    $shadowEnabled = -not [System.Windows.SystemParameters]::HighContrast -and
        [System.Windows.SystemParameters]::DropShadow
    if ($shadowEnabled) {
        $effect = [System.Windows.Media.Effects.DropShadowEffect]::new()
        $effect.BlurRadius = 20
        $effect.Direction = 270
        $effect.Opacity = 0.25
        $effect.ShadowDepth = 6
        $popup.Child.Effect = $effect
        $popup.Child.Margin = [System.Windows.Thickness]::new(16, 16, 16, 22)
    }
    else {
        $popup.Child.Effect = $null
        $popup.Child.Margin = [System.Windows.Thickness]::new(0)
    }

    $widthBinding = [System.Windows.Data.Binding]::new('ActualWidth')
    $widthBinding.Source = $ComboBox
    $null = $popup.Child.SetBinding([System.Windows.FrameworkElement]::MinWidthProperty, $widthBinding)
}
