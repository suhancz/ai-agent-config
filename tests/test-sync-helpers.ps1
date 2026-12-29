#!/usr/bin/env pwsh
# Test of scripts/sync-helpers.ps1 with a fake gh: the same cases as tests/test-sync-helpers.sh.
# It runs on Windows with the PowerShell setup test (category setup-powershell).
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$realText = [System.IO.File]::ReadAllText((Join-Path $root 'scripts/sync-helpers.ps1'))
$utf8 = New-Object System.Text.UTF8Encoding($false)
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([System.IO.Path]::GetRandomFileName())
New-Item -ItemType Directory -Path $tmp | Out-Null

$files = @(
  'scripts/check-changelog.sh'
  'scripts/compile-changelog.sh'
  'scripts/fix-exec-perms.sh'
  'scripts/sync-helpers.sh'
  'scripts/sync-helpers.ps1'
  'helpers/mask-log.sh'
  'helpers/publish-ci-log.sh'
  'helpers/split_lint_log.py'
  'changelog.d/TEMPLATE.md'
  '.github/workflows/changelog-check.yml'
  '.github/workflows/exec-permissions.yml'
  '.github/workflows/duplicates.yml'
  '.github/workflows/commit-messages.yml'
  '.github/linters/.jscpd.json'
  '.commitlintrc.yml'
)
$executable = @(
  'scripts/check-changelog.sh'
  'scripts/compile-changelog.sh'
  'scripts/fix-exec-perms.sh'
  'scripts/sync-helpers.sh'
  'scripts/sync-helpers.ps1'
  'helpers/mask-log.sh'
  'helpers/publish-ci-log.sh'
)

$script:pass = 0
$script:fail = 0
function Write-Ok([string]$Message) { $script:pass++; Write-Host "ok   - $Message" }
function Write-Bad([string]$Message) { $script:fail++; Write-Host "FAIL - $Message" }
function Test-Case([bool]$Condition, [string]$Good, [string]$Bad) {
  if ($Condition) { Write-Ok $Good } else { Write-Bad $Bad }
}

# The fake gh answers from the folder in the environment variable SYNC_TEST_UPSTREAM and sets
# the exit code as gh does. It runs inside sync-helpers.ps1, where a script-scope variable of
# this test is not visible, so the folder cannot be a script variable.
$env:SYNC_TEST_UPSTREAM = ''
function gh {
  $path = $args[-1] -replace '^repos/suhancz/ai-agent-config/contents/', ''
  $file = Join-Path $env:SYNC_TEST_UPSTREAM $path
  if (-not (Test-Path -LiteralPath $file)) {
    [Console]::Error.WriteLine("gh: Not Found: $path")
    Set-Variable -Name LASTEXITCODE -Value 1 -Scope Global
    return
  }
  Set-Variable -Name LASTEXITCODE -Value 0 -Scope Global
  Get-Content -LiteralPath $file
}

function New-UpstreamFolder([string]$Dir) {
  foreach ($f in $files) {
    $p = Join-Path $Dir $f
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $p) | Out-Null
    [System.IO.File]::WriteAllText($p, "upstream content of $f`n", $utf8)
  }
  $self = Join-Path $Dir 'scripts/sync-helpers.ps1'
  [System.IO.File]::WriteAllText($self, $realText + "`n# upstream-marker`n", $utf8)
}

function New-LocalRepository([string]$Dir, [bool]$Old) {
  New-Item -ItemType Directory -Force -Path (Join-Path $Dir 'scripts') | Out-Null
  Push-Location $Dir
  try {
    git init -q
    git config user.name test
    git config user.email test@example.com
    git config core.autocrlf false
    [System.IO.File]::WriteAllText((Join-Path $Dir 'scripts/sync-helpers.ps1'), $realText, $utf8)
    if ($Old) {
      foreach ($f in $files) {
        if ($f -eq 'scripts/sync-helpers.ps1') { continue }
        $p = Join-Path $Dir $f
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $p) | Out-Null
        [System.IO.File]::WriteAllText($p, "old content of $f`n", $utf8)
      }
    }
    git add -A
    git commit -qm init
  }
  finally {
    Pop-Location
  }
}

function Invoke-Sync([string]$Dir, [string]$Upstream) {
  $env:SYNC_TEST_UPSTREAM = $Upstream
  Push-Location $Dir
  try {
    & (Join-Path $Dir 'scripts/sync-helpers.ps1') | Out-Null
    return $true
  }
  catch {
    Write-Host "sync error: $($_.Exception.Message)"
    return $false
  }
  finally {
    Pop-Location
  }
}

function Get-FolderHash([string]$Dir) {
  $hashes = Get-ChildItem -Recurse -File -Force -Path $Dir |
    Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' } |
    Sort-Object FullName |
    Get-FileHash |
    ForEach-Object { $_.Hash }
  return ($hashes -join ',')
}

function Get-LeftoverCount([string]$Dir) {
  $left = Get-ChildItem -Recurse -File -Force -Path $Dir -Filter '*.new' |
    Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' }
  return @($left).Count
}

# The Windows script and this test list the same files
$listed = [regex]::Match($realText, '(?ms)^\$files = @\((.*?)^\)').Groups[1].Value
$names = [regex]::Matches($listed, "'([^']+)'") | ForEach-Object { $_.Groups[1].Value }
$sameList = (($names | Sort-Object) -join ',') -eq (($files | Sort-Object) -join ',')
Test-Case -Condition $sameList -Good 'sync-helpers.ps1 and this test list the same files' -Bad 'the list of sync-helpers.ps1 differs from the test'

$up = Join-Path $tmp 'upstream'
New-UpstreamFolder $up
$loc = Join-Path $tmp 'local1'
New-LocalRepository $loc $false
Test-Case -Condition (Invoke-Sync $loc $up) -Good 'sync succeeds' -Bad 'sync failed'

foreach ($f in $files) {
  if ($f -eq 'scripts/sync-helpers.ps1') { continue }
  $here = Join-Path $loc $f
  $same = (Test-Path -LiteralPath $here) -and ([System.IO.File]::ReadAllText($here) -eq [System.IO.File]::ReadAllText((Join-Path $up $f)))
  Test-Case -Condition $same -Good "fetched: $f" -Bad "missing or different: $f"
}

$self = [System.IO.File]::ReadAllText((Join-Path $loc 'scripts/sync-helpers.ps1'))
Test-Case -Condition $self.Contains('upstream-marker') -Good 'script updated itself' -Bad 'script did not update itself'

foreach ($f in $files) {
  $mode = (git -C $loc ls-files -s -- $f) -split '\s+' | Select-Object -First 1
  if ($executable -contains $f) {
    Test-Case -Condition ($mode -eq '100755') -Good "index mode 100755: $f" -Bad "index mode ${mode}: $f"
  }
  else {
    Test-Case -Condition ($mode -ne '100755') -Good "not executable: $f" -Bad "wrongly executable: $f"
  }
}

Test-Case -Condition ((Get-LeftoverCount $loc) -eq 0) -Good 'no leftover .new files' -Bad 'leftover .new files'
Test-Case -Condition (Invoke-Sync $loc $up) -Good 'second run (using the updated script) succeeds' -Bad 'second run failed'

$up2 = Join-Path $tmp 'upstream-incomplete'
New-UpstreamFolder $up2
Remove-Item -LiteralPath (Join-Path $up2 '.github/workflows/exec-permissions.yml')
$loc2 = Join-Path $tmp 'local2'
New-LocalRepository $loc2 $true
$before = Get-FolderHash $loc2
Test-Case -Condition (-not (Invoke-Sync $loc2 $up2)) -Good 'failed download makes sync fail' -Bad 'sync succeeded despite failed download'
Test-Case -Condition ($before -eq (Get-FolderHash $loc2)) -Good 'failed download leaves repo unchanged' -Bad 'repo changed after failed download'
Test-Case -Condition ((Get-LeftoverCount $loc2) -eq 0) -Good 'no .new files after failure' -Bad 'leftover .new after failure'

Remove-Item -Recurse -Force -LiteralPath $tmp -ErrorAction SilentlyContinue
Write-Host "passed=$($script:pass) failed=$($script:fail)"
if ($script:fail -ne 0) { exit 1 }
