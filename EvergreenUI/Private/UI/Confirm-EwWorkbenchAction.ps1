Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Confirm-EwWorkbenchAction {
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][object]$Window,
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string]$Message,
        [Parameter(Mandatory)][bool]$DefaultYes,
        [Parameter()][string]$AcceptText = 'Yes',
        [Parameter()][string]$DeclineText = 'No',
        [Parameter()][bool]$Destructive = $false
    )

    $dialog = New-EwWorkbenchConfirmationDialog -Owner $Window -Title $Title -Message $Message -DefaultYes $DefaultYes -AcceptText $AcceptText -DeclineText $DeclineText -Destructive $Destructive
    return $dialog.ShowDialog() -eq $true
}
