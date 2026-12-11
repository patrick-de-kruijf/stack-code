#Requires -Version 7.0
<#
.SYNOPSIS
    Creates a GitHub Release, with generated notes, for every v* tag that has none yet.

.DESCRIPTION
    Needs the GitHub CLI (gh), authenticated with permission to write releases.
    Run it from a clone of the repository that has all tags.

.EXAMPLE
    ./scripts/backfill-releases.ps1
#>
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$tags = & git tag --list 'v[0-9]*' | Sort-Object { [version] $_.Substring(1) }

foreach ($tag in $tags) {
    & gh release view $tag *> $null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "exists  $tag"
        continue
    }

    $arguments = @('--title', $tag, '--generate-notes', '--verify-tag')

    $major = ([version] $tag.Substring(1)).Major
    $guide = "docs/upgrade-guides/v${major}.0.md"
    if ($tag -eq "v${major}.0.0" -and (Test-Path $guide)) {
        $arguments += @('--notes', "Breaking release. Read the upgrade guide first: $guide")
    }

    & gh release create $tag @arguments
    if ($LASTEXITCODE -ne 0) {
        throw "gh release create $tag failed with exit code $LASTEXITCODE"
    }
    Write-Host "created $tag"
}
