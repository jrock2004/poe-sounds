<#
Refresh sounds/ from a FilterBlade filter, then build the zip players download.

  .\build.ps1 "$HOME\Downloads\1 - League Starter.zip"

Takes the zip FilterBlade gives you, or a .filter file. Copies only the sounds
the filter uses, never anything else from the game folder.
#>
param(
    [Parameter(Mandatory = $true)][string]$Filter,
    [string]$SoundsFrom = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Path of Exile 2')
)
$ErrorActionPreference = 'Stop'

# Read the filter text, from inside the zip if that is what we were given.
$path = (Resolve-Path -LiteralPath $Filter).ProviderPath
if ($path -like '*.zip') {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($path)
    try {
        $entries = @($archive.Entries | Where-Object { $_.Name -like '*.filter' })
        if ($entries.Count -ne 1) { throw "Expected one .filter file in the zip, found $($entries.Count)." }
        $reader = New-Object IO.StreamReader($entries[0].Open())
        try { $text = $reader.ReadToEnd() } finally { $reader.Dispose() }
    } finally { $archive.Dispose() }
} else {
    $text = [IO.File]::ReadAllText($path)
}

# Commented-out lines start with #, so they don't match.
$pattern = '(?m)^[ \t]*CustomAlertSound(?:Optional)?[ \t]+"([^"]+)"'
$names = @([regex]::Matches($text, $pattern) | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
if ($names.Count -eq 0) { throw 'This filter uses no custom sounds.' }

# Check everything before changing anything.
$odd = @($names | Where-Object { $_ -notmatch '^[^\\/:]+\.mp3$' })
if ($odd.Count) { throw "Not plain .mp3 names: $($odd -join ', ')" }
$missing = @($names | Where-Object { -not (Test-Path -LiteralPath (Join-Path $SoundsFrom $_) -PathType Leaf) })
if ($missing.Count) { throw "Missing from ${SoundsFrom}: $($missing -join ', ')" }

$sounds = Join-Path $PSScriptRoot 'sounds'
$dist = Join-Path $PSScriptRoot 'dist'
New-Item -ItemType Directory -Force $sounds, $dist | Out-Null

# Drop sounds the filter no longer uses, then copy the current ones.
Get-ChildItem -LiteralPath $sounds -Filter *.mp3 | Where-Object { $names -notcontains $_.Name } |
    ForEach-Object { Write-Host "Removed $($_.Name)"; Remove-Item -LiteralPath $_.FullName }
foreach ($name in $names) { Copy-Item -LiteralPath (Join-Path $SoundsFrom $name) -Destination $sounds -Force }

$zip = Join-Path $dist 'league-starter-sounds.zip'
Compress-Archive -LiteralPath @($names | ForEach-Object { Join-Path $sounds $_ }) -DestinationPath $zip -Force
Write-Host "$($names.Count) sounds -> $zip"
