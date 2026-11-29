#Requires -Version 7.6

BeforeAll {
    $modulePath = Join-Path -Path $PSScriptRoot -ChildPath '..\EvergreenUI\EvergreenUI.psd1'
    Import-Module -Name $modulePath -Force -ErrorAction Stop
}

AfterAll {
    Remove-Module -Name EvergreenUI -ErrorAction SilentlyContinue
}

Describe 'Evergreen package definitions' {
    BeforeEach {
        $definitionRoot = Join-Path -Path $TestDrive -ChildPath ([guid]::NewGuid().ToString())
        $definitionDirectory = Join-Path -Path $definitionRoot -ChildPath 'Example'
        New-Item -Path $definitionDirectory -ItemType Directory -Force | Out-Null
        $script:definitionPath = Join-Path -Path $definitionDirectory -ChildPath 'App.json'
        $definition = [ordered]@{
            Application = @{
                Name = 'ExampleApp'
                Filter = 'Get-EvergreenApp -Name "ExampleApp"'
                Architecture = 'x64'
                Language = 'en-US'
            }
            PackageInformation = @{
                SetupFile = 'old.intunewin'
                Version = '1.0.0'
            }
            Information = @{
                DisplayName = 'Example package'
                Publisher = 'Example publisher'
                PSPackageFactoryGuid = '9fddd581-f505-4760-9bb3-2365db204b38'
            }
            DetectionRule = @(
                @{ Type = 'File'; DetectionMethod = 'Version'; VersionValue = '1.0.0' }
                @{ Type = 'Registry'; DetectionMethod = 'VersionComparison'; Value = '1.0.0' }
            )
        }
        $definition | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $definitionPath
    }

    It 'discovers and validates App.json definitions' {
        $rows = @(Get-EwDefinition -Path $definitionRoot)
        $rows.Count | Should -Be 1
        $rows[0].Name | Should -Be 'Example package'
        $rows[0].Publisher | Should -Be 'Example publisher'
        $rows[0].Status | Should -Be 'Valid'
        $rows[0].DefinitionObject.Application.Name | Should -Be 'ExampleApp'
    }

    It 'rejects filters containing executable commands or unsupported syntax' {
        InModuleScope EvergreenUI {
            {
                ConvertFrom-EwDefinitionFilter -Filter 'Get-EvergreenApp -Name "ExampleApp"; Remove-Item C:\temp'
            } | Should -Throw '*supported Evergreen query*'
            {
                ConvertFrom-EwDefinitionFilter -Filter 'Get-EvergreenApp -Name "ExampleApp" | Where-Object { Invoke-Expression "whoami" }'
            } | Should -Throw
            {
                ConvertFrom-EwDefinitionFilter -Filter 'Get-EvergreenApp -Name $(Get-Process)'
            } | Should -Throw '*literal -Name*'
            {
                ConvertFrom-EwDefinitionFilter -Filter 'Get-EvergreenApp -Name "ExampleApp" -Verbose'
            } | Should -Throw '*not supported*'
            {
                ConvertFrom-EwDefinitionFilter -Filter 'Get-EvergreenApp -Name "ExampleApp" | Where-Object { $_.Channel -eq "Stable" -and (Get-Process) }'
            } | Should -Throw '*supported literal expression*'
            {
                ConvertFrom-EwDefinitionFilter -Filter 'Get-EvergreenApp -Name "ExampleApp" | Select-Object -First 1 | Where-Object { $_.Channel -eq "Stable" }'
            } | Should -Throw '*Unsupported Application.Filter command*'
        }
    }

    It 'accepts literal -ErrorAction and -WarningAction on the source command' {
        InModuleScope EvergreenUI {
            $parsed = ConvertFrom-EwDefinitionFilter -Filter 'Get-EvergreenApp -Name "ExampleApp" -WarningAction "SilentlyContinue" -ErrorAction SilentlyContinue | Select-Object -First 1'
            $parsed.AppName | Should -Be 'ExampleApp'
            (ConvertFrom-EwDefinitionFilter -Filter 'Get-VcList -WarningAction:SilentlyContinue').CommandName | Should -Be 'Get-VcList'
        }
    }

    It 'updates <AppName> to the version selected by Application.Filter' -ForEach @(
        @{ AppName = 'MozillaFirefox'; Channel = 'Current'; StableVersion = '161.0'; PreviewVersion = '162.0b3' }
        @{ AppName = 'MicrosoftEdge'; Channel = 'Stable'; StableVersion = '158.0.4370.45'; PreviewVersion = '160.0.4416.0' }
    ) {
        $definition = Get-Content -LiteralPath $definitionPath -Raw | ConvertFrom-Json
        $definition.Application.Name = $AppName
        $definition.Application.Filter = 'Get-EvergreenApp -Name "' + $AppName + '" | Where-Object { $_.Channel -eq "' + $Channel + '" -and $_.Architecture -eq "x64" -and $_.Type -eq "msi" -and $_.Language -eq "en-US" }'
        $definition | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $definitionPath
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath; Channel = $Channel; StableVersion = $StableVersion; PreviewVersion = $PreviewVersion } {
            Mock Get-EwAppVersion {
                @(
                    [PSCustomObject]@{ Channel = 'Beta'; Architecture = 'x64'; Type = 'msi'; Language = 'en-US'; Version = $PreviewVersion; URI = 'https://example.test/preview.msi' }
                    [PSCustomObject]@{ Channel = $Channel; Architecture = 'x64'; Type = 'msi'; Language = 'en-US'; Version = $StableVersion; URI = 'https://example.test/stable.msi' }
                )
            }
            $result = Update-EwDefinition -DefinitionPath $Definition -NoCache -Confirm:$false
            $result.Succeeded | Should -BeTrue
            $result.NewVersion | Should -Be $StableVersion
            $updated = Get-Content -LiteralPath $Definition -Raw | ConvertFrom-Json
            $updated.PackageInformation.Version | Should -Be $StableVersion
            $updated.PackageInformation.SetupFile | Should -Be 'stable.msi'
            $updated.DetectionRule[0].VersionValue | Should -Be $StableVersion
            $updated.DetectionRule[1].Value | Should -Be $StableVersion
        }
    }

    It 'applies the stored filter and caches the highest matching version by definition content' {
        $definition = Get-Content -LiteralPath $definitionPath -Raw | ConvertFrom-Json
        $definition.Application.Filter += ' | Where-Object { $_.Type -eq "intunewin" }'
        $definition | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $definitionPath
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath; Cache = $TestDrive } {
            Mock Get-EwAppVersion {
                @(
                    [PSCustomObject]@{ Type = 'intunewin'; Architecture = 'x64'; Language = 'en-US'; Version = '1.2.0'; URI = 'https://example.test/one.intunewin' }
                    [PSCustomObject]@{ Type = 'msi'; Architecture = 'x64'; Language = 'en-US'; Version = '9.0.0'; URI = 'https://example.test/latest.msi' }
                    [PSCustomObject]@{ Type = 'intunewin'; Architecture = 'x64'; Language = 'en-US'; Version = '2.0.1'; URI = 'https://example.test/two.intunewin' }
                    [PSCustomObject]@{ Type = 'intunewin'; Architecture = 'x86'; Language = 'en-US'; Version = '3.0.0'; URI = 'https://example.test/wrong-arch.intunewin' }
                    [PSCustomObject]@{ Type = 'msi'; Architecture = 'x64'; Language = 'de-DE'; Version = '10.0.0'; URI = 'https://example.test/wrong-language.msi' }
                )
            }

            $first = Resolve-EwArtifact -DefinitionPath $Definition -CachePath $Cache
            $second = Resolve-EwArtifact -DefinitionPath $Definition -CachePath $Cache
            $first.Succeeded | Should -BeTrue
            $first.Version | Should -Be '2.0.1'
            $first.URI | Should -Be 'https://example.test/two.intunewin'
            $first.FilterExpression | Should -Match 'Where-Object'
            $second.IsFromCache | Should -BeTrue
            $second.FilterExpression | Should -Be $first.FilterExpression
            Should -Invoke Get-EwAppVersion -Exactly 1 -ParameterFilter { $Name -eq 'ExampleApp' }

            $content = Get-Content -LiteralPath $Definition -Raw | ConvertFrom-Json
            $content.PackageInformation.Version = '2.1.0'
            $content | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $Definition
            $third = Resolve-EwArtifact -DefinitionPath $Definition -CachePath $Cache
            $third.IsFromCache | Should -BeFalse
            Should -Invoke Get-EwAppVersion -Exactly 2
        }
    }

    It 'does not update a definition when its filter is <Case>' -ForEach @(
        @{ Case = 'unsupported'; Filter = 'Get-EvergreenApp -Name "ExampleApp"; Remove-Item C:\temp'; ExpectedError = 'supported Evergreen query'; ExpectedQueries = 0 }
        @{ Case = 'unmatched'; Filter = 'Get-EvergreenApp -Name "ExampleApp" | Where-Object { $_.Channel -eq "Stable" }'; ExpectedError = 'No artifact matches Application.Filter'; ExpectedQueries = 1 }
    ) {
        $definition = Get-Content -LiteralPath $definitionPath -Raw | ConvertFrom-Json
        $definition.Application.Filter = $Filter
        $definition | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $definitionPath
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath; ExpectedError = $ExpectedError; ExpectedQueries = $ExpectedQueries } {
            Mock Get-EwAppVersion {
                [PSCustomObject]@{ Channel = 'Beta'; Architecture = 'x64'; Version = '2.0'; URI = 'https://example.test/preview.msi' }
            }
            $result = Update-EwDefinition -DefinitionPath $Definition -NoCache -Confirm:$false
            $result.Succeeded | Should -BeFalse
            $result.Error | Should -Match $ExpectedError
            (Get-Content -LiteralPath $Definition -Raw | ConvertFrom-Json).PackageInformation.Version | Should -Be '1.0.0'
            Should -Invoke Get-EwAppVersion -Exactly $ExpectedQueries
        }
    }

    It 'uses the filter source name and honors Select-Object -First 1' {
        $definition = Get-Content -LiteralPath $definitionPath -Raw | ConvertFrom-Json
        $definition.Application.Name = 'Friendly name'
        $definition.Application.Filter = 'Get-EvergreenApp -Name "ExampleApp" -ErrorAction Stop -WarningAction SilentlyContinue | Where-Object { ($_.Channel -eq "Stable") -and ($_.Architecture -eq "x64") } | Select-Object -First 1'
        $definition | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $definitionPath
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath } {
            Mock Get-EwAppVersion {
                @(
                    [PSCustomObject]@{ Channel = 'Beta'; Architecture = 'x64'; Version = '3.0'; URI = 'https://example.test/preview.msi' }
                    [PSCustomObject]@{ Channel = 'Stable'; Architecture = 'x64'; Version = '1.0'; URI = 'https://example.test/first.msi' }
                    [PSCustomObject]@{ Channel = 'Stable'; Architecture = 'x64'; Version = '2.0'; URI = 'https://example.test/latest.msi' }
                )
            }
            $result = Resolve-EwArtifact -DefinitionPath $Definition -NoCache
            $result.Succeeded | Should -BeTrue
            $result.Version | Should -Be '1.0'
            Should -Invoke Get-EwAppVersion -Exactly 1 -ParameterFilter { $Name -eq 'ExampleApp' }
        }
    }

    It 'resolves a supported Get-VcList filter through its private wrapper' {
        $definition = Get-Content -LiteralPath $definitionPath -Raw | ConvertFrom-Json
        $definition.Application.Filter = 'Get-VcList | Where-Object { $_.Architecture -eq "x64" }'
        $definition | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $definitionPath
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath } {
            Mock Get-EwAppVersion {}
            Mock Get-EwVcList {
                [PSCustomObject]@{ Architecture = 'x64'; Version = '14.0'; URI = 'https://example.test/vc.exe' }
            }
            $result = Resolve-EwArtifact -DefinitionPath $Definition -NoCache
            $result.Succeeded | Should -BeTrue
            $result.Version | Should -Be '14.0'
            Should -Invoke Get-EwVcList -Exactly 1
            Should -Invoke Get-EwAppVersion -Exactly 0
        }
    }

    It 'resolves by application name without parsing <Case> filters' -ForEach @(
        @{ Case = 'missing'; Filter = $null }
        @{ Case = 'empty'; Filter = '' }
    ) {
        $definition = Get-Content -LiteralPath $definitionPath -Raw | ConvertFrom-Json
        if ($null -eq $Filter) {
            $definition.Application.PSObject.Properties.Remove('Filter')
        }
        else { $definition.Application.Filter = $Filter }
        $definition | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $definitionPath
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath } {
            Mock ConvertFrom-EwDefinitionFilter { throw 'The stored filter must not be parsed.' }
            Mock Get-EwAppVersion {
                [PSCustomObject]@{ Architecture = 'x64'; Version = '2.0'; URI = 'https://example.test/installer' }
            }
            $result = Resolve-EwArtifact -DefinitionPath $Definition -NoCache
            $result.Succeeded | Should -BeTrue
            $result.FilterExpression | Should -BeNullOrEmpty
            Should -Invoke Get-EwAppVersion -Exactly 1 -ParameterFilter { $Name -eq 'ExampleApp' }
            Should -Invoke ConvertFrom-EwDefinitionFilter -Exactly 0
        }
    }

    It 'reports a missing application name when no filter is supplied' {
        $definition = Get-Content -LiteralPath $definitionPath -Raw | ConvertFrom-Json
        $definition.Application.PSObject.Properties.Remove('Name')
        $definition.Application.PSObject.Properties.Remove('Filter')
        $definition | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $definitionPath
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath } {
            Mock Get-EwAppVersion {}
            $result = Resolve-EwArtifact -DefinitionPath $Definition -NoCache
            $result.Succeeded | Should -BeFalse
            $result.Error | Should -Match 'Application.Name'
            Should -Invoke Get-EwAppVersion -Exactly 0
        }
    }

    It 'does not use the OS architecture requirement to select the artifact variant' {
        $definition = Get-Content -LiteralPath $definitionPath -Raw | ConvertFrom-Json
        $definition | Add-Member -NotePropertyName RequirementRule -NotePropertyValue ([PSCustomObject]@{ Architecture = 'arm64' })
        $definition | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $definitionPath
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath } {
            Mock Get-EwAppVersion {
                [PSCustomObject]@{ Architecture = 'x64'; Version = '2.0'; URI = 'https://example.test/x64' }
                [PSCustomObject]@{ Architecture = 'arm64'; Version = '3.0'; URI = 'https://example.test/arm64' }
            }
            $result = Resolve-EwArtifact -DefinitionPath $Definition -NoCache
            $result.Succeeded | Should -BeTrue
            $result.ResolvedArtifact.Architecture | Should -Be 'x64'
        }
    }

    It 'does not reuse a legacy cached <Case> result' -ForEach @(
        @{ Case = 'filter-based success'; Succeeded = $true; Policy = $null }
        @{ Case = 'filter-based failure'; Succeeded = $false; Policy = $null }
        @{ Case = 'missing-architecture failure'; Succeeded = $false; Policy = 'ApplicationNameArchitecture' }
        @{ Case = 'name-only success'; Succeeded = $true; Policy = 'ApplicationNameArchitectureFallback' }
    ) {
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath; Cache = $TestDrive; Succeeded = $Succeeded; Policy = $Policy } {
            Mock Get-EwAppVersion {
                [PSCustomObject]@{ Architecture = 'x64'; Version = '2.0'; URI = 'https://example.test/installer' }
            }
            $null = Resolve-EwArtifact -DefinitionPath $Definition -CachePath $Cache
            $snapshot = Invoke-EwDefinitionCache -Action Read -CachePath $Cache
            $entry = @($snapshot.Entries | Where-Object { $_.DefinitionPath -eq [System.IO.Path]::GetFullPath($Definition) })[0]
            if ($null -eq $Policy) {
                $entry.PSObject.Properties.Remove('ResolutionPolicy')
            }
            else { $entry.ResolutionPolicy = $Policy }
            $entry.Succeeded = $Succeeded
            $entry.Version = '1.0'
            Invoke-EwDefinitionCache -Action Write -CachePath $Cache -Epoch $snapshot.Epoch -Entry $entry
            $result = Resolve-EwArtifact -DefinitionPath $Definition -CachePath $Cache
            $result.Succeeded | Should -BeTrue
            $result.IsFromCache | Should -BeFalse
            $result.Version | Should -Be '2.0'
            Should -Invoke Get-EwAppVersion -Exactly 2
        }
    }

    It 'rejects an explicitly mismatched artifact architecture' {
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath } {
            Mock Get-EwAppVersion {
                [PSCustomObject]@{ Type = 'intunewin'; Architecture = 'x86'; Version = '2.0'; URI = 'https://example.test/installer' }
            }
            $result = Resolve-EwArtifact -DefinitionPath $Definition -NoCache
            $result.Succeeded | Should -BeFalse
            $result.Error | Should -Match 'Application.Architecture'
        }
    }

    It 'uses declared architecture for <Case> Evergreen metadata without changing the source artifact' -ForEach @(
        @{ Case = 'absent'; ArtifactArchitecture = $null }
        @{ Case = 'empty'; ArtifactArchitecture = '' }
        @{ Case = 'whitespace'; ArtifactArchitecture = ' ' }
    ) {
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath; Cache = $TestDrive; ArtifactArchitecture = $ArtifactArchitecture } {
            $sourceArtifact = [PSCustomObject]@{ Version = '2.0'; URI = 'https://example.test/installer' }
            if ($null -ne $ArtifactArchitecture) {
                $sourceArtifact | Add-Member -NotePropertyName Architecture -NotePropertyValue $ArtifactArchitecture
            }
            Mock Get-EwAppVersion { $sourceArtifact }

            $first = Resolve-EwArtifact -DefinitionPath $Definition -CachePath $Cache
            $second = Resolve-EwArtifact -DefinitionPath $Definition -CachePath $Cache
            $first.Succeeded | Should -BeTrue
            $first.ResolvedArtifact.Architecture | Should -Be 'x64'
            $second.IsFromCache | Should -BeTrue
            $second.ResolvedArtifact.Architecture | Should -Be 'x64'
            Get-EwObjectPropertyValue -Object $sourceArtifact -Name Architecture | Should -Be $ArtifactArchitecture
            Should -Invoke Get-EwAppVersion -Exactly 1
            $definitionObject = Get-Content -LiteralPath $Definition -Raw | ConvertFrom-Json
            $definitionObject | Add-Member -NotePropertyName RequirementRule -NotePropertyValue ([PSCustomObject]@{ Architecture = 'All' })
            $compatibility = Get-EwInstallArchitectureCompatibility -DefinitionObject $definitionObject -Artifact $second.ResolvedArtifact -OperatingSystemArchitecture arm64
            $compatibility.ArtifactArchitecture | Should -Be 'x64'
            $compatibility.RequiresX64OnArm64Approval | Should -BeTrue
        }
    }

    It 'does not infer application architecture from the OS requirement when both sources omit it' {
        $definition = Get-Content -LiteralPath $definitionPath -Raw | ConvertFrom-Json
        $definition.Application.PSObject.Properties.Remove('Architecture')
        $definition | Add-Member -NotePropertyName RequirementRule -NotePropertyValue ([PSCustomObject]@{ Architecture = 'All' })
        $definition | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $definitionPath
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath } {
            Mock Get-EwAppVersion { [PSCustomObject]@{ Version = '2.0'; URI = 'https://example.test/installer' } }
            $result = Resolve-EwArtifact -DefinitionPath $Definition -NoCache
            $result.Succeeded | Should -BeTrue
            Get-EwObjectPropertyValue -Object $result.ResolvedArtifact -Name Architecture | Should -BeNullOrEmpty
        }
    }

    It 'does not reuse a cached artifact with a mismatched declared architecture' {
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath; Cache = $TestDrive } {
            Mock Get-EwAppVersion {
                [PSCustomObject]@{ Type = 'intunewin'; Architecture = 'x64'; Version = '2.0'; URI = 'https://example.test/installer' }
            }
            $first = Resolve-EwArtifact -DefinitionPath $Definition -CachePath $Cache
            $first.Succeeded | Should -BeTrue
            $snapshot = Invoke-EwDefinitionCache -Action Read -CachePath $Cache
            $entry = @($snapshot.Entries | Where-Object { $_.DefinitionPath -eq [System.IO.Path]::GetFullPath($Definition) })[0]
            $entry.ResolvedArtifact.Architecture = 'x86'
            Invoke-EwDefinitionCache -Action Write -CachePath $Cache -Epoch $snapshot.Epoch -Entry $entry
            $second = Resolve-EwArtifact -DefinitionPath $Definition -CachePath $Cache
            $second.IsFromCache | Should -BeFalse
            $second.ResolvedArtifact.Architecture | Should -Be 'x64'
            Should -Invoke Get-EwAppVersion -Exactly 2
        }
    }

    It 'retains cached resolution failures for a declared architecture' {
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath; Cache = $TestDrive } {
            Mock Get-EwAppVersion {
                [PSCustomObject]@{ Type = 'intunewin'; Architecture = 'x86'; Version = '2.0'; URI = 'https://example.test/installer' }
            }
            $first = Resolve-EwArtifact -DefinitionPath $Definition -CachePath $Cache
            $second = Resolve-EwArtifact -DefinitionPath $Definition -CachePath $Cache
            $first.Succeeded | Should -BeFalse
            $second.IsFromCache | Should -BeTrue
            $second.Succeeded | Should -BeFalse
            Should -Invoke Get-EwAppVersion -Exactly 1
        }
    }

    It 'keeps selection unconstrained when the architecture preference is a dash' {
        $definition = Get-Content -LiteralPath $definitionPath -Raw | ConvertFrom-Json
        $definition.Application.Architecture = '-'
        $definition | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $definitionPath
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath } {
            Mock Get-EwAppVersion {
                [PSCustomObject]@{ Type = 'intunewin'; Architecture = 'x86'; Version = '2.0'; URI = 'https://example.test/installer' }
            }
            $result = Resolve-EwArtifact -DefinitionPath $Definition -NoCache
            $result.Succeeded | Should -BeTrue
            $result.ResolvedArtifact.Architecture | Should -Be 'x86'
        }
    }

    It 'updates package and version detection values and honors WhatIf' {
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath; Cache = $TestDrive } {
            Mock Resolve-EwArtifact {
                [PSCustomObject]@{
                    Succeeded = $true
                    Version = '2.0.1'
                    URI = 'https://example.test/updated%20setup.intunewin'
                    ResolvedArtifact = $null
                    Error = ''
                }
            }
            Update-EwDefinition -DefinitionPath $Definition -CachePath $Cache -WhatIf | Should -Not -BeNullOrEmpty
            $unchanged = Get-Content -LiteralPath $Definition -Raw | ConvertFrom-Json
            $unchanged.PackageInformation.Version | Should -Be '1.0.0'
            Should -Invoke Resolve-EwArtifact -Exactly 1

            $result = Update-EwDefinition -DefinitionPath $Definition -CachePath $Cache -Confirm:$false
            $result.Succeeded | Should -BeTrue
            $updated = Get-Content -LiteralPath $Definition -Raw | ConvertFrom-Json
            $updated.PackageInformation.Version | Should -Be '2.0.1'
            $updated.PackageInformation.SetupFile | Should -Be 'updated setup.intunewin'
            $updated.DetectionRule[0].VersionValue | Should -Be '2.0.1'
            $updated.DetectionRule[1].Value | Should -Be '2.0.1'
        }
    }

    It 'reports an Install.json failure and the already updated definition' {
        $source = Join-Path -Path $definitionDirectory -ChildPath 'Source'
        New-Item -Path $source -ItemType Directory -Force | Out-Null
        Set-Content -LiteralPath (Join-Path -Path $source -ChildPath 'Install.json') -Value '{invalid json'
        InModuleScope EvergreenUI -Parameters @{ Definition = $definitionPath } {
            Mock Resolve-EwArtifact {
                [PSCustomObject]@{ Succeeded = $true; Version = '2.0.1'; URI = 'https://example.test/setup.exe'; Error = '' }
            }
            $result = Update-EwDefinition -DefinitionPath $Definition -Confirm:$false
            $result.Succeeded | Should -BeFalse
            $result.Error | Should -Match 'Failed to update definition'
            $result.ChangedPaths | Should -Contain $Definition
            (Get-Content -LiteralPath $Definition -Raw | ConvertFrom-Json).PackageInformation.Version | Should -Be '2.0.1'
        }
    }
}
