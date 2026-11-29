Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Write-EwWorkbenchClipboardText {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Text
    )

    [System.Windows.Clipboard]::SetText($Text)
}
