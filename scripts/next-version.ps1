#Requires -Version 7.0
<#
.SYNOPSIS
    Calculates the version of a commit from the branch and a keyword in the merge message.

.DESCRIPTION
    A tool such as GitVersion does the same job; this script is small enough to read in a talk.

      main         +semver: major | minor  -> next major or minor release
                   +semver: patch | fix    -> no release, fixes ship from the release branches
      release/X.Y  anything                -> next patch of X.Y

    Writes "<version> new", "<version> existing" (the commit already has a tag) or "none".

.PARAMETER Ref
    The commit to look at. Defaults to HEAD.

.PARAMETER Branch
    The branch the commit belongs to. Defaults to $env:BRANCH, then to the current branch.

.EXAMPLE
    ./scripts/next-version.ps1
    2.1.0 new
#>
[CmdletBinding()]
param(
    [string] $Ref = 'HEAD',
    [string] $Branch = $env:BRANCH
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Invoke-Git {
    $output = & git @args
    if ($LASTEXITCODE -ne 0) {
        throw "git $($args -join ' ') failed with exit code $LASTEXITCODE"
    }
    $output
}

function Get-LatestTag {
    param(
        [AllowNull()]
        [AllowEmptyCollection()]
        [string[]] $Tags
    )

    @($Tags) |
        Where-Object { $_ } |
        Sort-Object { [version] $_.Substring(1) } |
        Select-Object -Last 1
}

if (-not $Branch) {
    $Branch = Invoke-Git rev-parse --abbrev-ref $Ref
}

$existing = Get-LatestTag (Invoke-Git tag --points-at $Ref --list 'v[0-9]*')
if ($existing) {
    "$($existing.Substring(1)) existing"
    return
}

$message = (Invoke-Git log -1 '--format=%B' $Ref) -join "`n"

if ($Branch -match '^release/(\d+)\.(\d+)$') {
    $major = [int] $Matches[1]
    $minor = [int] $Matches[2]
    $last = Get-LatestTag (Invoke-Git tag --merged $Ref --list "v${major}.${minor}.*")
    if (-not $last) {
        "${major}.${minor}.0 new"
    }
    else {
        $patch = ([version] $last.Substring(1)).Build
        "${major}.${minor}.$($patch + 1) new"
    }
    return
}

if ($Branch -ne 'main') {
    'none'
    return
}

$nearest = & git describe --tags --abbrev=0 --match 'v[0-9]*' $Ref 2>$null
if ($LASTEXITCODE -ne 0) {
    $nearest = 'v0.0.0'
}
$current = [version] $nearest.Substring(1)

if ($message -match '(?i)\+semver:\s*(major|breaking)') {
    "$($current.Major + 1).0.0 new"
}
elseif ($message -match '(?i)\+semver:\s*(minor|feature)') {
    "$($current.Major).$($current.Minor + 1).0 new"
}
else {
    'none'
}
