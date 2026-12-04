Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-EwWorkbenchState {
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param(
        [Parameter(Mandatory)]
        [object]$Window,

        [Parameter(Mandatory)]
        [System.Collections.IDictionary]$Settings,

        [switch]$DeferPackageDefinitionsStartup
    )

    $module = $ExecutionContext.SessionState.Module
    $moduleInvoker = {
        param(
            [Parameter(Mandatory)]
            [string]$Name,

            [Parameter(Mandatory)]
            [System.Collections.IDictionary]$Parameters
        )

        & $module {
            param($CommandName, $CommandParameters)
            & $CommandName @CommandParameters
        } $Name $Parameters
    }.GetNewClosure()
    $state = [hashtable]::Synchronized(@{
            Window = $Window
            ModuleInvoker = $moduleInvoker
            Settings = $Settings
            Queue = [System.Collections.ObjectModel.ObservableCollection[object]]::new()
            ActiveJobId = $null
            ActiveJobKind = ''
            PackageDefinitionsStartupDeferred = $DeferPackageDefinitionsStartup.IsPresent
            MaintenancePromptActive = $false
            MaintenanceContext = $null
            AppsDisplayStale = $false
            UpdateEvergreenButton = $Window.FindName('UpdateEvergreenButton')
            ClearWorkbenchCacheButton = $Window.FindName('ClearWorkbenchCacheButton')
            OpenCacheFolderButton = $Window.FindName('OpenCacheFolderButton')
            ProgressReadIndex = 0
            InformationReadIndex = 0
            ErrorReadIndex = 0
            CurrentApp = $null
            CurrentAppName = ''
            UiStateReady = $false
            PendingLastAppName = ''
            ArtifactFiltersPanel = $Window.FindName('ArtifactFiltersPanel')
            ArtifactControlsGrid = $Window.FindName('ArtifactControlsGrid')
            ArtifactActionsPanel = $Window.FindName('ArtifactActionsPanel')
            ArtifactCountLabel = $Window.FindName('ArtifactCountLabel')
            AppsListView = $Window.FindName('AppsListView')
            AppsListColumn = $Window.FindName('AppsListColumn')
            AppsSplitterColumn = $Window.FindName('AppsSplitterColumn')
            ArtifactsColumn = $Window.FindName('ArtifactsColumn')
            AppsListGridSplitter = $Window.FindName('AppsListGridSplitter')
            AppsQueueCountBadge = $Window.FindName('AppsQueueCountBadge')
            AppsQueueCountText = $Window.FindName('AppsQueueCountText')
            AppSearchBox = $Window.FindName('AppSearchBox')
            AppCountLabel = $Window.FindName('AppCountLabel')
            ArtifactsGrid = $Window.FindName('ArtifactsGrid')
            ExportArtifactsButton = $Window.FindName('ExportArtifactsButton')
            ClearArtifactFiltersButton = $Window.FindName('ClearArtifactFiltersButton')
            ShowArtifactColumnsButton = $Window.FindName('ShowArtifactColumnsButton')
            ArtifactExportSeparator = $Window.FindName('ArtifactExportSeparator')
            ActivityLog = $Window.FindName('ActivityLog')
            BrowseLibraryPathButton = $Window.FindName('BrowseLibraryPathButton')
            EvergreenMenuButton = $Window.FindName('EvergreenMenuButton')
            ClearCompletedQueueButton = $Window.FindName('ClearCompletedQueueButton')
            ClearQueueButton = $Window.FindName('ClearQueueButton')
            DownloadQueueListView = $Window.FindName('DownloadQueueListView')
            DownloadTrayToggleButton = $Window.FindName('DownloadTrayToggleButton')
            DownloadTrayQueueActionsRow = $Window.FindName('DownloadTrayQueueActionsRow')
            DownloadTrayContent = $Window.FindName('DownloadTrayContent')
            DownloadTrayGridSplitter = $Window.FindName('DownloadTrayGridSplitter')
            DownloadTrayPanel = $Window.FindName('DownloadTrayPanel')
            DownloadTrayActionButton = $Window.FindName('DownloadTrayActionButton')
            DownloadTrayActionIcon = $Window.FindName('DownloadTrayActionIcon')
            DownloadTrayActionLabel = $Window.FindName('DownloadTrayActionLabel')
            DownloadTrayToggleIcon = $Window.FindName('DownloadTrayToggleIcon')
            DownloadTrayToggleLabel = $Window.FindName('DownloadTrayToggleLabel')
            DownloadDestinationText = $Window.FindName('DownloadDestinationText')
            ChangeDownloadPathButton = $Window.FindName('ChangeDownloadPathButton')
            AddToLibraryButton = $Window.FindName('AddToLibraryButton')
            LibraryRegistrationDestinationText = $Window.FindName('LibraryRegistrationDestinationText')
            LibraryRegistrationContext = $null
            AppsPanel = $Window.FindName('AppsPanel')
            JobProgressBar = $Window.FindName('JobProgressBar')
            LibraryListView = $Window.FindName('LibraryListView')
            LibraryPanel = $Window.FindName('LibraryPanel')
            LibraryPathBox = $Window.FindName('LibraryPathBox')
            LibraryDetailsText = $Window.FindName('LibraryDetailsText')
            LibraryVersionsListView = $Window.FindName('LibraryVersionsListView')
            RemoveLibraryAppButton = $Window.FindName('RemoveLibraryAppButton')
            RemoveLibraryVersionsButton = $Window.FindName('RemoveLibraryVersionsButton')
            LoadedLibraryPath = ''
            LibraryJobPath = ''
            LibrarySelectedName = ''
            LibraryRemovalContext = $null
            LibraryPromptActive = $false
            LoadLibraryButton = $Window.FindName('LoadLibraryButton')
            NavApps = $Window.FindName('NavApps')
            NavLibrary = $Window.FindName('NavLibrary')
            NavPackages = $Window.FindName('NavPackages')
            NavIntune = $Window.FindName('NavIntune')
            NavNerdio = $Window.FindName('NavNerdio')
            NavSettings = $Window.FindName('NavSettings')
            NavAbout = $Window.FindName('NavAbout')
            PackagesPanel = $Window.FindName('PackagesPanel')
            PackagesTabControl = $Window.FindName('PackagesTabControl')
            DefinitionsTab = $Window.FindName('DefinitionsTab')
            InstallTab = $Window.FindName('InstallTab')
            IntunePanel = $Window.FindName('IntunePanel')
            NerdioPanel = $Window.FindName('NerdioPanel')
            InstallPanel = $Window.FindName('InstallPanel')
            SettingsPanel = $Window.FindName('SettingsPanel')
            AboutPanel = $Window.FindName('AboutPanel')
            IntuneTenantIdBox = $Window.FindName('IntuneTenantIdBox')
            UseIntuneDeviceCodeToggle = $Window.FindName('UseIntuneDeviceCodeToggle')
            ConnectIntuneButton = $Window.FindName('ConnectIntuneButton')
            IntuneConnectionStatusLabel = $Window.FindName('IntuneConnectionStatusLabel')
            CompareIntuneButton = $Window.FindName('CompareIntuneButton')
            IntuneComparisonListView = $Window.FindName('IntuneComparisonListView')
            IntuneComparisonInstructionText = $Window.FindName('IntuneComparisonInstructionText')
            PublishSelectedIntuneButton = $Window.FindName('PublishSelectedIntuneButton')
            PublishIntuneUpdateButton = $Window.FindName('PublishIntuneUpdateButton')
            IntuneDefinitionDrawer = $Window.FindName('IntuneDefinitionDrawer')
            CloseIntuneDefinitionDrawerButton = $Window.FindName('CloseIntuneDefinitionDrawerButton')
            IntuneDefinitionSearchBox = $Window.FindName('IntuneDefinitionSearchBox')
            IntuneInventoryViewCombo = $Window.FindName('IntuneInventoryViewCombo')
            IntuneOnlyAppsListView = $Window.FindName('IntuneOnlyAppsListView')
            IntunePredecessorCombo = $Window.FindName('IntunePredecessorCombo')
            IntunePredecessorPanel = $Window.FindName('IntunePredecessorPanel')
            IntuneNoMatchingAppsText = $Window.FindName('IntuneNoMatchingAppsText')
            IntuneSelectionSummaryText = $Window.FindName('IntuneSelectionSummaryText')
            IntuneImportBlockersText = $Window.FindName('IntuneImportBlockersText')
            IntuneBatchResultsPanel = $Window.FindName('IntuneBatchResultsPanel')
            CancelIntuneBatchButton = $Window.FindName('CancelIntuneBatchButton')
            IntunePublishResultsListView = $Window.FindName('IntunePublishResultsListView')
            RetryIntuneSupersedenceButton = $Window.FindName('RetryIntuneSupersedenceButton')
            IntuneDefinitionsPathBox = $Window.FindName('IntuneDefinitionsPathBox')
            BrowseIntuneDefinitionsButton = $Window.FindName('BrowseIntuneDefinitionsButton')
            PackageDefinitionsListView = $Window.FindName('PackageDefinitionsListView')
            PackageDefinitionsSearchBox = $Window.FindName('PackageDefinitionsSearchBox')
            PackageDefinitionDetailsText = $Window.FindName('PackageDefinitionDetailsText')
            PackageDefinitionsCountLabel = $Window.FindName('PackageDefinitionsCountLabel')
            LoadPackageDefinitionsButton = $Window.FindName('LoadPackageDefinitionsButton')
            UpdatePackageDefinitionsButton = $Window.FindName('UpdatePackageDefinitionsButton')
            PackageOutputPathBox = $Window.FindName('PackageOutputPathBox')
            BrowsePackageOutputPathButton = $Window.FindName('BrowsePackageOutputPathButton')
            InstallDefinitionsListView = $Window.FindName('InstallDefinitionsListView')
            InstallDefinitionsSearchBox = $Window.FindName('InstallDefinitionsSearchBox')
            InstallDefinitionsCountLabel = $Window.FindName('InstallDefinitionsCountLabel')
            HideIncompatibleInstallToggle = $Window.FindName('HideIncompatibleInstallToggle')
            ReloadInstallDefinitionsButton = $Window.FindName('ReloadInstallDefinitionsButton')
            ResolveInstallVersionsButton = $Window.FindName('ResolveInstallVersionsButton')
            InstallSelectedPackagesButton = $Window.FindName('InstallSelectedPackagesButton')
            QueueDownloadButton = $Window.FindName('QueueDownloadButton')
            DownloadNowButton = $Window.FindName('DownloadNowButton')
            SelectedAppText = $Window.FindName('SelectedAppText')
            StatusLabel = $Window.FindName('StatusLabel')
            SubtitleTextBlock = $Window.FindName('SubtitleTextBlock')
            ThemeCombo = $Window.FindName('ThemeCombo')
            UpdateLibraryButton = $Window.FindName('UpdateLibraryButton')
            ViewTitleText = $Window.FindName('ViewTitleText')
        })
    foreach ($name in @(
            'NerdioTenantIdBox', 'NmeSubscriptionIdBox', 'UseNerdioDeviceCodeToggle',
            'ConnectNerdioAzureButton', 'DisconnectNerdioButton', 'NmeResourceGroupCombo',
            'NmeStorageAccountCombo', 'NmeContainerCombo', 'NmeHostBox', 'NmeClientIdBox',
            'NmeApiScopeBox', 'NmeOAuthTokenUrlBox', 'NmeClientSecretBox', 'ConnectNerdioButton',
            'NerdioApiConnectionIndicator', 'NerdioAzureConnectionIndicator',
            'NerdioDefinitionsPathBox', 'BrowseNerdioDefinitionsButton',
            'SaveNerdioSetupButton',
            'CompareNerdioButton', 'NerdioConnectionStatusLabel', 'NerdioComparisonListView',
            'CancelNerdioBatchButton', 'PublishSelectedNerdioButton', 'NerdioPublishResultsListView',
            'ReviewNerdioOutcomeButton', 'AcknowledgeNerdioOutcomeButton', 'PruneNerdioVersionsButton', 'PruneSelectedNerdioVersionsButton'
        )) {
        $state[$name] = $Window.FindName($name)
    }
    foreach ($provider in 'Intune', 'Nerdio') {
        foreach ($suffix in 'Form', 'BrowseButton', 'PathBox', 'LoadButton', 'SaveButton', 'ConfigurationCombo',
            'ChannelCombo', 'CompanyBox', 'SessionCombo', 'TargetsButton', 'TargetCombo',
            'PreviewBuildButton', 'PreviewPublishButton', 'PreviewText', 'BuildButton', 'PublishButton',
            'CancelButton', 'ResultText', 'SummaryCard') {
            $name = "${provider}M365$suffix"
            $state[$name] = $Window.FindName($name)
        }
    }
    foreach ($name in 'NerdioM365OperationCombo', 'NerdioM365NameBox', 'NerdioM365AttestToggle', 'NerdioM365RecoveryList', 'NerdioM365AcknowledgeButton',
        'IntuneM365RecoveryCombo', 'IntuneM365RecoveryLoadButton', 'IntuneM365ReviewButton') {
        $state[$name] = $Window.FindName($name)
    }
    foreach ($name in @(
            'SettingsResetLayoutButton', 'SettingsLayoutStatusLabel',
            'SettingsUpdateEvergreenButton', 'SettingsClearCacheButton', 'SettingsOpenCacheFolderButton',
            'SettingsMaintenanceStatusLabel', 'SettingsRestoreDefaultsButton', 'SettingsRestoreStatusLabel',
            'SettingsDownloadPathBox', 'SettingsLibraryPathBox', 'BrowseDownloadFolderButton',
            'BrowseLibraryFolderButton', 'OpenDownloadFolderButton',
            'OpenLibraryFolderButton', 'DownloadFolderStatusLabel', 'LibraryFolderStatusLabel',
            'SettingsPackageDefinitionsPathBox', 'BrowsePackageDefinitionsFolderButton',
            'OpenPackageDefinitionsFolderButton', 'PackageDefinitionsFolderStatusLabel',
            'SettingsM365ConfigurationsPathBox', 'BrowseM365ConfigurationsFolderButton',
            'OpenM365ConfigurationsFolderButton', 'M365ConfigurationsFolderStatusLabel',
            'SettingsNerdioDefinitionsPathBox', 'BrowseNerdioDefinitionsFolderButton',
            'OpenNerdioDefinitionsFolderButton', 'NerdioDefinitionsFolderStatusLabel',
            'AboutNameValue', 'AboutVersionValue', 'AboutAuthorValue', 'AboutCompanyValue',
            'AboutCopyrightValue', 'AboutDescriptionValue', 'AboutProjectLink', 'AboutLicenseLink',
            'AboutLinkStatusLabel', 'RefreshAboutDependenciesButton', 'AboutDependencyStatusLabel',
            'AboutDependenciesListView'
        )) {
        $state[$name] = $Window.FindName($name)
    }
    Initialize-EwWorkbenchView -State $state
    Initialize-EwWorkbenchInfoView -State $state
    Restore-EwWorkbenchStartupView -State $state
    return $state
}
