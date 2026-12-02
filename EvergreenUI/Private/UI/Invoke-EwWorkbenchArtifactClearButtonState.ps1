Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Invoke-EwWorkbenchArtifactClearButtonState {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [System.Collections.IDictionary]$State
    )

    $hasFilters = @($State.ArtifactFilterControls.Values | ForEach-Object {
        $_.CheckBoxes | Where-Object { [bool]$_.IsChecked }
    }).Count -gt 0
    $hasHiddenColumns = @($State.ArtifactsGrid.Columns | Where-Object {
        $_.Visibility -ne [System.Windows.Visibility]::Visible
    }).Count -gt 0
    $State.ClearArtifactFiltersButton.IsEnabled = $hasFilters -or $hasHiddenColumns
}
