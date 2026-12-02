Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Invoke-EwWorkbenchJob {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [System.Collections.IDictionary]$State,

        [Parameter(Mandatory)]
        [ValidateSet(
            'Apps',
            'Artifacts',
            'EvergreenUpdate',
            'CacheClear',
            'MaintenanceCatalog',
            'MaintenanceArtifacts',
            'Downloads',
            'Library',
            'LibraryUpdate',
            'LibraryRemoval',
            'LibraryRegistration',
            'PackageDefinitions',
            'DefinitionUpdate',
            'InstallDefinitions',
            'InstallVersions',
            'InstallReview',
            'InstallPackages',
            'IntuneConnect',
            'IntuneDisconnect',
            'IntuneCompare',
            'IntuneReview',
            'IntunePublish',
            'IntuneRetry',
            'NerdioAzureConnect',
            'NerdioDisconnect',
            'NerdioStorage',
            'NerdioContainers',
            'NerdioApiConnect',
            'NerdioBindStorage',
            'NerdioCompare',
            'NerdioPublish',
            'NerdioReview',
            'NerdioPrunePreview',
            'NerdioPruneSelected',
            'M365'
        )]
        [string]$Kind,

        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [scriptblock]$ScriptBlock,

        [object[]]$ArgumentList = @()
    )

    if ($null -ne $State.ActiveJobId) {
        Write-EwWorkbenchLog -State $State -Message 'Wait for the current operation to finish.' -Level Warning
        return
    }
    $job = Start-EwJob -Name $Name -ScriptBlock $ScriptBlock -ArgumentList $ArgumentList
    $State.ActiveJobId = $job.Id
    $State.ActiveJobKind = $Kind
    $State.ProgressReadIndex = 0
    $State.InformationReadIndex = 0
    $State.ErrorReadIndex = 0
    Invoke-EwWorkbenchBusyState -State $State -IsBusy $true
    Write-EwWorkbenchLog -State $State -Message "$Name started." -Level Cmd
}
