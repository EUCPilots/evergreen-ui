# Changelog

## [2.2.1]

### Intune

- Make supersedence opt-in by allowing deployment and update imports without a predecessor, and preserve explicit predecessor selections through review and publishing.

### Workbench controls

- Apply theme-aware colors to disabled button content in light and dark themes.
- Standardize ComboBox dropdown shadows while respecting system shadow and high-contrast settings.
- Keep the download queue control compact while exposing its full summary in a tooltip.
- Adapt Packages toolbars to narrow layouts with horizontal scrolling when needed, and hide Microsoft 365 summary panes when space is limited, restoring them as the window resizes.

### Package imports

- Align Intune and Microsoft 365 package import prompts around **Build and import**, and clarify Intune install and update package actions.

### Nerdio

- Show separate Nerdio API and Azure storage connection indicators in the **Connect** tab, and group disconnect with setup actions.

## [2.2.0]

### Workbench window

- Add an integrated themed title bar that preserves native Windows caption buttons and resizing, keeps the WPF Mica body, and anchors the activity log at the bottom of the window.
- Extend Mica into the title bar when available, preserving native caption controls and solid themed fallbacks for high contrast, unavailable backdrops, or rejected native caption-fill suppression.
- Move Workbench branding into the expanded navigation pane and remove the header and navigation borders.
- Align the activity log with the window's bottom and side spacing.

### Apps and downloads

- Add a Clear queue action that removes all queued downloads when no jobs are active.
- Reorganize the download queue and destination controls to keep badges and paths readable and limit the destination width.
- Keep the queue count badge stable as the count changes and the download queue toolbar compact.
- Route maintenance status messages to the activity log and prevent stale maintenance status actions.
- Refine the Apps Actions menu with maintenance icons and separators, clarify the Evergreen update label, and use accent styling for Actions.
- Keep **Clear filters** enabled only when filters or hidden columns can be cleared.

### Library

- Add filtered Library registrations from Apps without downloading or replacing selected artifact rows.
- Add `Add-EwLibraryApp` for saved filtered registrations, with support for replacement, named variants, `ShouldProcess`, and snapshot-checked manifest updates.
- Confirm overlapping and duplicate registrations, validate Windows folder names, preview suggested names and folders, and show registrations awaiting a Library update without recorded artifacts.
- Preserve downloaded artifacts and registration settings when replacing filters for an existing registration.

### Nerdio

- Improve version-pruning previews by showing retrieval failures per app without blocking other previews, filtering saved offers to the current complete destination, and preserving skipped recovery records.

### Dialogs

- Hide PowerShell process icons in Workbench dialogs and use neutral styling for the Library removal Cancel action.

## [2.1.0]

### Artifact resolution

- Fixed App.json workflows selecting preview releases or incorrect installer variants by restoring supported `Application.Filter` queries across definition updates, installation, packaging, and Intune. Missing or blank filters query `Application.Name`; architecture matching and the language preference remain in effect.
- Supported `Select-Object -First 1` filters retain the first filtered result. Unsupported filters and filters with no matching artifacts report errors instead of falling back to another release.
- Cached results from the previous name-only Artifact resolution policy are bypassed automatically. `RequirementRule.Architecture` continues to control local installation and Intune OS eligibility.
- Artifact resolution now uses the definition's `Application.Architecture` when Evergreen omits architecture metadata, including in compatibility checks and the Install table. Cached failures from the previous strict architecture check are bypassed; explicitly conflicting Evergreen architectures remain excluded.
- Fixed Find latest versions closing the Workbench when a background query emits an empty information message. Empty information records are skipped while meaningful messages and lookup results continue to be processed.

### Workbench dialogs

- Updated local installation confirmations to use the themed Fluent Workbench dialog with explicit **Install** or **Cancel** actions and a safe, non-destructive default.
- Updated architecture compatibility warnings to use the themed confirmation dialog, with clear **Install anyway** or **Cancel** actions and the same safe default.
- Updated the Restore Workbench defaults confirmation to use the themed dialog with explicit **Restore defaults** or **Cancel** actions.
- Styled the Restore Workbench defaults button and its confirmation action, and the Library removal confirmation actions, in red with matching hover and pressed states.
- Improved local installation confirmation text for singular and plural package lists.

### Search and artifact controls

- Fixed the Apps search Actions button and download actions clipping larger text, and allowed download actions to wrap when space is limited.
- Limited the Nerdio connection status width so long status messages leave room for actions.
- Added an Apps export menu with an option to copy the displayed artifact rows and visible columns to the clipboard as CSV.
- Refined the Apps search toolbar with a wrapping layout, search icon, application count, and compact Actions menu with dropdown chevrons.
- Aligned the Intune definition and app search controls with the Apps search layout.
- Added live definition search to the Packages Definitions and Install tabs.
- Added a **Clear filters** action that restores all artifact filters and hidden columns, including the saved column visibility setting.
- Unified Workbench menu and dropdown shadows and added high-contrast and no-drop-shadow fallbacks.

### Local installation

- Stages install files in the downloaded artifact directory and runs local installation from that directory.
- Preserves a downloaded installer when a definition's Source folder contains a file with the same name.

### Workbench layout and settings

- Saves Library, package definition, package output, and Nerdio definition folder paths automatically after editing or choosing a folder, including when closing the window.
- Collapses the navigation pane below 1600 units and applies the compact layout to all navigation buttons, leaving more room for artifact filters.
- Standardized button sizes and padding across Workbench views and rounded the Apps queue count badge.
- Moved the artifact count beside its filters, placed Install actions above the definitions list, and left-aligned package definition details.
- Moved Intune comparison into the application toolbar and reorganized Nerdio comparison, publishing, and outcome controls.

## [2.0.10]

### High-level feature set

#### 1. Application discovery and downloads

- Unified Evergreen application discovery and download queue.
- Metadata filters, favourites, CSV export, configurable columns and cached catalog data.

#### 2. Library management

- Persistent Library paths, selected application and artifact details, and safe removal workflows.
- Recent path history and direct folder access.

#### 3. Package definitions

- App.json discovery, validation, filtering, artifact resolution and updates.
- Shared Definitions and Install tabs with architecture-aware local installation.

#### 4. Microsoft 365 packaging

- ODT configuration discovery and readable configuration summaries.
- Office and deployment-tool package metadata, channel handling and architecture support.

#### 5. Intune publishing

- Graph-based app discovery, comparison, package building and publishing.
- Deployment import and update handling, supersedence, assignments and uncertain-outcome recovery.

#### 6. Nerdio publishing

- Azure and API setup, Shell App discovery, publishing and version pruning.
- Persistent, reviewable outcomes for interrupted or ambiguous provider operations.

#### 7. Local and provider authentication

- Independent Azure, Nerdio and Microsoft 365 provider authentication.
- Optional integration modules loaded only for their respective workflows.

#### 8. Background jobs and recovery

- Bounded worker pool with job progress, cancellation and explicit unresolved-operation handling.
- Rechecks and manual confirmation before uncertain or repeated provider writes.

#### 9. Workbench settings and maintenance

- Persistent UI state, folder setup, cache controls and Evergreen maintenance.
- Dependency status, window layout, defaults and folder-opening actions.

#### 10. WPF experience

- Native Fluent and Windows theme support, adaptive navigation and resizable panels.
- Stable grids, dialogs, tab indicators, status messages and window layout.

### Rationalised change list

#### Foundation and APIs

- Reworked EvergreenUI as a PowerShell 7.6 v2 module with separate headless and WPF layers.
- Added settings, bounded background jobs, caching, Apps, Library, Definitions and provider APIs.
- Added headless parity commands for favourites, dependencies, M365, Intune, Azure and Nerdio.
- Kept integration modules optional and loaded only for matching workflows.

#### Application catalog

- Combined discovery and downloads into one Apps view.
- Added favourites, filters, queue management, navigation counts and saved download destinations.
- Added optional artifact columns, persistent column preferences and filtered CSV export.
- Added selected-app reload and 24-hour, application-specific catalog caching.
- Added cache invalidation for maintenance, force refreshes and Evergreen updates.

#### Downloads

- Added resizable queue tray, inline queue actions and queue scrolling.
- Added Clear all and Clear completed behavior with download protection.
- Added destination browsing and the **Change destination** action.
- Added architecture and URI details for queued artifacts.
- Added fix for URI browsing and queue resizing failures.

#### Library

- Added persistent Library paths and a 10-item Library path history.
- Added selected application and artifact removal with stale-selection and unsafe-path protection.
- Added file preservation, partial-outcome handling and inventory refresh after removal.
- Added version details, installer paths and **Open folder** actions.

#### Definitions and local installation

- Added App.json discovery, filter evaluation, validation and artifact resolution.
- Added a Packages Definitions tab with details, errors, architectures and reload controls.
- Combined Packages and Install into one sidebar destination with Definitions and Install tabs.
- Added architecture detection, approved emulation and unattended opt-in handling.
- Added refresh deferral during active operations and preserved installation safeguards.
- Fixed definition update handling for literal PowerShell action parameters.

#### Microsoft 365

- Added M365 configuration discovery and configuration summaries.
- Added separate Office and deployment-tool versions, channel metadata and detection handling.
- Added M365 builds and publishing for Intune and Nerdio.
- Added native light/dark form styling and Fluent confirmation dialogs.
- Validated configuration IDs and rejected incompatible pinned/rolling configurations.
- Fixed M365 application naming and the default uninstall template value.

#### Intune publishing

- Added connection, comparison, package building and confirmed sequential publishing.
- Separated new deployment imports from updates and assignment effects.
- Added version, match and duplicate validation before publishing.
- Added supersedence, dependency preservation and relationship-chain recovery.
- Added batched Graph reads, indexed supersedence and cached artifact resolution.
- Added partial-outcome preservation and explicit uncertain-write review.
- Fixed nested subfolder package builds and the single-match inspector exception.

#### Nerdio publishing

- Added independent Azure and Nerdio API setup and storage discovery.
- Added Shell App plans, publishing, partial outcomes and version pruning.
- Added API-only authentication and session reuse across background jobs.
- Added persistent unresolved publish/delete outcomes and reconnection safeguards.
- Added automatic destination rechecks and manual review for uncertain operations.
- Added standalone and post-publish pruning with exact-version previews.

#### Jobs and recovery

- Fixed background completion results appearing before they were available.
- Added active-operation protection, duplicate-write warnings and explicit acknowledgements.
- Added safe recovery details and blocked automatic retries for uncertain writes.
- Added persistent provider operation identifiers and partial-outcome reporting.

#### Settings and maintenance

- Added saved folder management and confirmed defaults reset.
- Added Evergreen updates and confirmed cache clearing.
- Added cache maintenance with process/runspace invalidation and stale-write protection.
- Added window-layout reset and cache folder access.
- Added About metadata and refreshed local dependency status.

#### Workbench UI

- Added adaptive icon navigation, themed actions and a resizable activity log.
- Added fluent light, dark and system-theme dialogs and form controls.
- Added tab, navigation and accent-colour indicators with animation settings respected.
- Added keyboard-only sidebar focus outlines.
- Added persistent window state, page selection and application selection.
- Added standard Windows 11 chrome, Mica support and taskbar-safe maximisation.
- Added Evergreen bulb window icon and consistent grid styling.
- Added fixed, content-sized dialogs with scrolling and visible actions.
- Added wrapped status messages with tooltips and two-line limits.

#### Bug fixes and consistency

- Corrected architecture views for local detection and ARM64.
- Corrected application-name and package-metadata generation.
- Corrected Nerdio private-helper resolution in background workers.
- Corrected package, review and pruning failures caused by output subfolders or missing helpers.
- Corrected Apps, Settings and Library resize and browsing failures.
- Added consistent spacing, alignment and header widths across the Workbench.

## [2.0.8-preview]

- Show one Intune comparison entry per definition with a closable inspector drawer, resolved import versions, architecture details and named supersedence relationships.
- Separate deployment imports from updates for existing installations, with explicit assignment effects in one publishing confirmation.
- Block duplicate or older imports, require reviewed ambiguous predecessors, and enforce application-presence requirements for update-only imports.
- Revalidate confirmed import versions and Intune matches, and show app creation, assignment and supersedence outcomes separately.
- Reduce Intune comparison delays with batched Graph reads, indexed supersedence lookups and cached Artifact resolution, and avoid repeated inspector rebuilds while checked rows render.
- Fix the Intune inspector exception when selecting a definition with exactly one matching app.
- Reduce delays before Intune packaging by refreshing only selected definitions during publishing review and validation, while retaining duplicate GUID and current Intune match checks.
- Add Intune connection and comparison guidance, improve filter and action layout, and align Intune-only app columns with their headers.
- Show a configuration summary card on the Intune and Nerdio Microsoft 365 Apps tabs that translates the selected ODT XML into the primary product, included and excluded apps, additional products, deployment settings and install behaviour, reflecting the channel, session type and company chosen in the form.
- Add a Summary property to `Get-EwM365Configuration` output with a readable translation of each configuration.
- Apply exact OS architecture requirements consistently to local installation and Intune publishing, and require declared Artifact variants to match.
- Correct local file and registry detection architecture views and require approval for unknown Artifact architecture on ARM64.
- Load the configured Definitions folder on first entry to Packages and provide a Reload definitions button.

## [2.0.5-preview]

- Connect Azure and the Nerdio API independently in either order; select storage to enable Shell App comparison and publishing.
- Prompt for Azure sign-in when a matching cached context has expired or unavailable credentials.
- Show safe Nerdio validation details when a publish request fails, without automatically retrying uncertain writes.
- Resolve a newly created Microsoft 365 Nerdio Shell App after a completed response omits its ID, while keeping ambiguous outcomes blocked for review.
- Add explicit acknowledgment of unresolved Nerdio operations from both Nerdio workflows and PowerShell, with active-operation protection and duplicate-write warnings.
- Expand Settings with a confirmed defaults reset, window-layout reset, and Evergreen and cache maintenance actions. Place Saved folders first, followed by Maintenance and Window layout, and remove the Startup view control.
- Keep the Apps navigation label visible when its tooltip opens.
- Keep the Apps download destination picker on the Apps page and label its button "Change destination".
- Apply Fluent styling to the Clear Workbench cache confirmation dialog.
- Show sidebar focus outlines only for keyboard navigation, not mouse selection.
- Animate the sidebar selection indicator between navigation items, respecting Windows animation settings.
- Animate the selected tab indicator on the Packages, Intune and Nerdio pages.

## [2.0.2-preview]

- Fix confirmed Microsoft 365 builds replacing the application name with a preview field name. Calculate names from products, Outlook exclusions, Desktop or VDI licensing, channel and architecture, retaining the Office version when published to Intune.
- Use Intune's `updateRelationships` action for supersedence instead of the unsupported relationship POST route. Preserve existing dependencies and supersedence relationships, include the relationship direction, and retain Graph error details when a request fails.
- Fix Microsoft 365 Intune publishing failing when the template omits `Program.AllowAvailableUninstall`; omitted values default to false.
- Show install status and recovery guidance in the shared status instead of a duplicate label.
- Match the selected navigation indicator to the theme accent colour.

## [2.0.1-preview]

- Remove the obsolete test suite and update project guidance.
- Fix background jobs occasionally reporting completion before their results were available, which could mark install reviews as failed.
- Show all properties returned for the selected app in the Apps version table, with app-specific columns supported by column visibility preferences and CSV export.
- Manage the Packages definitions, Microsoft 365 configurations, and Nerdio Shell App definitions folders in Settings.
- Limit header status messages to two wrapped lines with an ellipsis and show the full message in a tooltip.
- Show the publisher beside each definition in the Intune Win32 Apps comparison table.
- Apply Fluent styling to Intune and shared Microsoft 365 confirmation dialogs.
- Make Microsoft 365 form labels follow native light and dark themes in Intune and Nerdio.
- Use the Evergreen bulb as the Workbench window icon.
- Size the confirmation, Library removal and Nerdio pruning dialogs to their content, with fixed non-resizable borders. Long content scrolls with the actions visible.
- Show local installer paths in the Library versions table.
- Add an **Open folder** right-click action to the Library applications and versions tables.
- Fix Intune package builds failing when Evergreen saves the installer in channel, version or architecture subfolders. Packages are now built from the installer's download folder.

- Add confirmed Library removal for a selected application or selected artifact
  rows, independently of Evergreen's retention command. Preserve shared and
  unrecorded files, reject stale selections and unsafe paths, and refresh
  inventory after full or partial outcomes without automatic retries. The
  confirmation follows the Workbench's Fluent light, dark and system themes.

- Combine and right-align the Intune Win32 connection and comparison controls,
  with consistent horizontal spacing, one Connect/Disconnect button and the
  signed-in UPN on the left.
- Add icons to the Packages, Intune, and Nerdio tabs while retaining their text labels.
- Remember the 10 most recently saved Library locations and offer them in a dropdown on the Library page. `Set-EwSetting -Name LibraryPath` records each non-empty path in the new `LibraryPathHistory` setting.
- Move Nerdio Azure storage and API setup to a Settings tab.
- Move the Nerdio Shell App definitions folder, Browse and Save setup controls above the Shell Apps table. The Settings tab has its own Save setup button.
- Reduce the height of Nerdio publishing results to give the Shell Apps table more space.
- Show Nerdio version pruning actions beside Review outcome instead of in an expander.
- Apply Fluent light and dark styling to Nerdio publishing, outcome review and version pruning dialogs.
- Fix Nerdio Review outcome failing to resolve its private recovery helper in a background job.
- Fix Nerdio version pruning previews and deletions failing to resolve private destination and recovery helpers in background jobs.
- Show each definition's application architecture in the Packages Definitions tab.
- Fix definition updates rejecting `Application.Filter` values that pass literal `-ErrorAction` or `-WarningAction` arguments to `Get-EvergreenApp` or `Get-VcList`.
- Left-align the Intune and Nerdio Microsoft 365 forms and the Settings and About pages.
- Centre the Update app check boxes in the Intune Win32 Apps comparison grid.
- Combine Packages and local Install into Definitions and Install tabs under one sidebar destination. Refresh local detection after definition changes, defer refresh during active operations, and retain legacy Install startup navigation and installation safeguards.
- Right-align the download queue toggle and path, with 16 pixels above the queue table and consistent header spacing when the queue is shown or hidden.
- Export the current filtered Apps artifact grid and visible columns to CSV.
- Match the Apps Actions menu to the Columns menu's light and dark styling.
- Add an Apps Columns menu to hide or show optional artifact columns and remember choices between sessions. Version and URI always remain visible.
- Give Intune and Nerdio tabs a WinUI-style accent underline and matching content-sized header widths.
- Cache `Get-EvergreenApp` results as one JSON file per application in the Workbench cache folder for 24 hours. `Get-EwApp -Force` and `-NoCache` lookups refresh the cache, Clear Workbench cache and Update Evergreen remove it, and the Apps menu adds Reload selected app versions.
- Begin the PowerShell 7.6 v2 rewrite with headless settings, bounded background jobs, Apps, downloads, and Library commands.
- Combine Apps discovery and downloads in one view with a resizable queue tray, inline queue actions, navigation count, and editable saved folders in Settings.
- Group the Apps queue and download actions on one line, with separators between action groups.
- Place the Library path and its actions on one line.
- Fix the expanded Apps download queue not scrolling when it contains more rows than fit.
- Let the Packages definitions list fill the view so the output folder sits directly above the activity log.
- Add consistent cell spacing and vertically centered text to all v2 data grids.
- Centre Apps favourite stars and use native Fluent colours in light and dark modes, including while application versions load.
- Remove the Application and Favourite column headers from the Apps list.
- Remember the Apps application list width between sessions, adapting it to smaller windows.
- Fix errors when resizing the Apps queue tray, opening an artifact URI, or browsing for a folder in Settings.
- Store Workbench settings separately and load optional integration modules only when required.
- Add App.json discovery, constrained filter evaluation, artifact resolution and definition updates, local detection and installation, and Intune/Microsoft 365 package building.
- Add Intune and Nerdio authentication and publishing APIs, including Intune supersedence and Nerdio Shell App uploads.
- Keep `IntuneWin32App`, Microsoft Graph Authentication, and Az modules optional; require them only for the matching package or provider workflow.
- Add headless parity commands: favourite apps, dependency status and Evergreen updates, Microsoft 365 configuration discovery, Intune app listing and comparison, Azure resource discovery, and Nerdio definition, Shell App, comparison, and version cleanup commands.
- `Publish-EwNerdioApp` can now add a version to an existing Shell App and download the package from the definition source when `-PackagePath` is omitted.
- Add the initial v2 WPF interface for Apps, Download, and Library, with native WPF theme modes and background work through the shared job pool.
- Expand the v2 WPF shell with Intune Packages setup and local Install views, including shared App.json definitions, local detection, separate latest-version lookup, and confirmed batch installation.
- Check native Windows architecture before local installs, with per-application approval for missing requirements or x64 emulation on Arm64 and explicit unattended opt-ins. Show and optionally hide incompatible Install rows.
- Restore metadata-driven artifact filters, show Library version details and queued architecture/URI, and improve path-row sizing and theme contrast.
- Add the Intune Publish view with connection, comparison, confirmed sequential build-and-publish batches, optional update apps, and supersedence retry.
- Preserve partial Intune app IDs and Definition update failures, and distinguish linked supersedence chains from ambiguous Intune matches.
- Match the v2 title bar to the form background on Windows 11 and correct sidebar text and hover colours in light and dark modes.
- Use multi-select check box dropdowns for Apps artifact filters; values combine with OR within a property and AND across properties, and no selection means All.
- Add a Clear queue action that removes every queued row unless a download is running; Clear completed now removes only downloaded and failed rows.
- Restore the window size and maximised state, the last selected application, and the last viewed page when the Workbench starts.
- Rename the Publish view to Intune and add a dedicated Nerdio view with staged Azure/API connection, storage discovery and saved non-secret setup.
- Add read-only Nerdio publishing plans and confirmed sequential batches for Evergreen-backed Shell Apps, with source/file/target rechecks and cancellation between items.
- Share Nerdio sessions across Job workers and preserve partial blob, app and job identifiers; block pending or unknown outcomes until reviewed rather than retrying automatically.
- Persist Nerdio publish and delete attempts before provider writes, restore unresolved outcomes and pruning offers after restart, and require reconnection to the same destination.
- Add optional post-publish Shell App version pruning with a default retention of one, explicit app selection, exact-version preview and recheck, and separate confirmation.
- Add standalone version pruning for a selected, matched existing Shell App in the Nerdio view, with the same retention preview, confirmation and recovery safeguards, and automatic comparison refresh.
- Stop on pending or unknown deletion outcomes, require manual review, and skip apps with duplicate, unorderable or non-newest published versions.
- Add API-only Nerdio authentication without changing an unrelated Azure context on disconnect.
- Require valid Microsoft 365 configuration IDs and use the Office channel version for package metadata and detection. Stage rolling-channel configurations and reject `DownloadPath`, which requires a pinned version.
- Add Microsoft 365 build and confirmed publishing tabs for Intune and Nerdio, with separate Office and deployment-tool versions, input and target rechecks, and cooperative cancellation.
- Preserve partial provider outcomes and require explicit review of uncertain Intune and Nerdio writes; do not retry, roll back or remove provider resources automatically.
- Add Settings with read-only saved Download and Library paths and checked folder-opening actions.
- Add About with Workbench metadata and independently refreshed local dependency status, including versions loaded in the window runspace.
- Add Apps maintenance controls for Evergreen application-data updates, confirmed Workbench cache clearing, and opening the cache folder without upgrading the installed module.
- Add headless cache clearing with cross-runspace/process invalidation, protection against stale in-flight cache writes, targeted custom paths, and explicit partial outcomes.
- Refresh Apps after maintenance while preserving valid filters and queued Artifacts; distinguish refresh failures from maintenance outcomes and mark retained data stale.
- Refresh the WPF interface with adaptive icon navigation, themed primary
  actions, grouped provider forms, and a collapsible, resizable activity log.
  Theme selection is now in Settings.
- Restore standard Windows chrome in v2 with a solid title bar matching the
  themed form background. Retain Mica in the window body when supported, with
  an opaque fallback for accessibility settings and unavailable backdrops.
- Keep the Windows taskbar visible when the Workbench is maximised.
