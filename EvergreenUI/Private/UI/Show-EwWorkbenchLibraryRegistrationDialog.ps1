Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Show-EwWorkbenchLibraryRegistrationDialog {
    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param(
        [Parameter(Mandatory)][object]$Window,
        [Parameter(Mandatory)][psobject]$Plan,
        [Parameter()][string]$InitialName,
        [Parameter()][string]$ValidationError
    )

    $dialog = New-EwWorkbenchLibraryRegistrationDialog -Owner $Window -Plan $Plan -InitialName $InitialName -ValidationError $ValidationError
    if ($dialog.ShowDialog() -eq $true) { return $dialog.Tag }
}
