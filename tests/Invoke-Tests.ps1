$Config = [PesterConfiguration]::Default
$Config.Run.Path = ".\tests"
$Config.Run.PassThru = $true
$Config.Output.Verbosity = "Detailed"
$Config.TestResult.Enabled = $true
$Config.TestResult.OutputFormat = "NUnitXml"
$Config.TestResult.OutputPath = ".\TestResults.xml"
Invoke-Pester -Configuration $Config
