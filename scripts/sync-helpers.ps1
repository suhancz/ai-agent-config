#!/usr/bin/env pwsh
# Windows form of the Linux and macOS script, with the same files from the same source,
# installed only after every download has succeeded:
# https://github.com/suhancz/ai-agent-config/blob/main/scripts/sync-helpers.sh
# Keep the list equal to the one of the bash script; the test fails when the lists differ:
# https://github.com/suhancz/ai-agent-config/blob/main/tests/test-sync-helpers.sh
# Run it from the root of the repository.
$ErrorActionPreference = 'Stop'

$repo = 'suhancz/ai-agent-config'
# Keep this list explicit: add every new shared repository helper in the same change that
# introduces it. Do not distribute agent-local helpers.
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

function Test-ExecutablePath([string]$Path) {
  # The same files that the bash script marks as executable
  return $Path -match '^(scripts/.+\.(sh|ps1)|helpers/.+\.sh)$'
}

$utf8 = New-Object System.Text.UTF8Encoding($false)
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([System.IO.Path]::GetRandomFileName())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
  foreach ($f in $files) {
    Set-Variable -Name LASTEXITCODE -Value 0 -Scope Global
    $lines = & gh api -H 'Accept: application/vnd.github.raw' "repos/$repo/contents/$f"
    if ($LASTEXITCODE) { throw "download failed: $f" }
    $target = Join-Path $tmp $f
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
    [System.IO.File]::WriteAllText($target, (($lines -join "`n") + "`n"), $utf8)
  }

  foreach ($f in $files) {
    # A file of the repository root has no folder, and New-Item rejects an empty path
    $parent = Split-Path -Parent $f
    if ($parent) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    Copy-Item -LiteralPath (Join-Path $tmp $f) -Destination "$f.new"
    Move-Item -Force -LiteralPath "$f.new" -Destination $f
    if (Test-ExecutablePath $f) {
      Set-Variable -Name LASTEXITCODE -Value 0 -Scope Global
      git update-index --add --chmod=+x -- $f
      if ($LASTEXITCODE) { throw "git update-index failed: $f" }
    }
  }

  git status --short -- scripts helpers changelog.d .github .commitlintrc.yml
}
finally {
  Remove-Item -Recurse -Force -LiteralPath $tmp -ErrorAction SilentlyContinue
}
exit 0
