Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Sync-EwWorkbenchNerdioConnectionIndicator {
    [CmdletBinding()]
    param([Parameter(Mandatory)][System.Collections.IDictionary]$State)

    $connectedBrush = [System.Windows.Media.SolidColorBrush]::new(
        [System.Windows.Media.Color]::FromArgb(255, 45, 164, 78)
    )
    $disconnectedBrush = [System.Windows.Media.SolidColorBrush]::new(
        [System.Windows.Media.Color]::FromArgb(255, 207, 34, 46)
    )
    $indicators = @(
        @{
            Control = $State.NerdioApiConnectionIndicator
            Name = 'Nerdio Manager API'
            Connected = $null -ne $State.NerdioDestination
        }
        @{
            Control = $State.NerdioAzureConnectionIndicator
            Name = 'Azure storage'
            Connected = $null -ne $State.NerdioAzureIdentity
        }
    )
    foreach ($indicator in $indicators) {
        $status = if ($indicator.Connected) { 'Connected' } else { 'Not connected' }
        $indicator.Control.Fill = if ($indicator.Connected) { $connectedBrush } else { $disconnectedBrush }
        $indicator.Control.ToolTip = $status
        [System.Windows.Automation.AutomationProperties]::SetName(
            $indicator.Control,
            "$($indicator.Name): $status"
        )
    }
}
