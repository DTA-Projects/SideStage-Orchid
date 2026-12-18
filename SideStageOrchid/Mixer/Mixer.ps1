param([string]$SettingsFile = (Join-Path $PSScriptRoot '..\@Resources\Settings.inc'))
$ErrorActionPreference = 'Stop'
$state = Join-Path $PSScriptRoot 'Levels.txt'
$part = 'INIT'
try {
    [IO.File]::WriteAllText($state,'STARTING')
    $part = 'SOURCE'
    $src = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'OrchidCore.cs'))
    $part = 'BUILD'
    [IO.File]::WriteAllText($state,'COMPILING')
    Add-Type -TypeDefinition $src -Language CSharp
    $part = 'WORKER'
    [OrchidAudio.Mixer]::Start($PSScriptRoot, $SettingsFile)
} catch {
    $msg = 'ERROR ' + $part + ' ' + $_.Exception.HResult.ToString('X8')
    [IO.File]::WriteAllText($state,$msg)
    Write-Output $msg
}
