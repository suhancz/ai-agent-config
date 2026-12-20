# What this checks: the memory step of setup.ps1. Setup links the shared memory file into the
# private memory folder, creates the private local memory file once, and never overwrites it.
# Every case runs setup.ps1 with its own temporary profile folder and an empty list of agents,
# so that nothing outside the temporary folder changes. It runs on Windows, where the link
# types and the profile paths are the ones that users have. File modes exist only on Linux and
# macOS, so the mode checks run there only.
$ErrorActionPreference = 'Stop'

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$setup = Join-Path $root 'setup.ps1'
$sharedMemory = Join-Path $root 'memory/MEMORY.md'
$hostExe = (Get-Process -Id $PID).Path
$isUnix = [System.Environment]::OSVersion.Platform -eq 'Unix'
$script:passed = 0
$script:failed = 0

function Write-Pass([string]$Message) { $script:passed++; Write-Output "ok   - $Message" }
function Write-Fail([string]$Message) { $script:failed++; Write-Output "FAIL - $Message" }
function Confirm-That([bool]$Condition, [string]$Good, [string]$Bad) {
  if ($Condition) { Write-Pass $Good } else { Write-Fail $Bad }
}

$hasPython = (Get-Command python3.12 -ErrorAction SilentlyContinue) -or (Get-Command python -ErrorAction SilentlyContinue)
if (-not $hasPython -or -not (Get-Command git -ErrorAction SilentlyContinue)) {
  if ($env:CI) { Write-Output 'FAIL - python or git is missing in CI'; exit 1 }
  Write-Output 'skip - python or git is missing on this machine'
  exit 0
}

function Add-TestProfile([string]$Name) {
  $profileDir = Join-Path $tmp $Name
  $configDir = Join-Path $profileDir '.config/ai-agent-config'
  New-Item -ItemType Directory -Force -Path $configDir | Out-Null
  [System.IO.File]::WriteAllText((Join-Path $configDir 'agents'), '')
  return $profileDir
}

function Invoke-Setup([string]$ProfileDir, [string[]]$Options = @()) {
  $env:USERPROFILE = $ProfileDir
  $env:HOME = $ProfileDir
  $env:XDG_CONFIG_HOME = Join-Path $ProfileDir '.config'
  $env:AI_AGENT_CONFIG_NO_WSL_CALLBACK = '1'
  $previous = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $text = & $hostExe -NoProfile -ExecutionPolicy Bypass -File $setup @Options 2>&1 | Out-String
  $code = $LASTEXITCODE
  $ErrorActionPreference = $previous
  [System.IO.File]::WriteAllText((Join-Path $ProfileDir 'setup.out'), $text)
  return $code
}

function Test-SharedMemoryLink([string]$Path) {
  $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
  if (-not $item -or -not $item.LinkType) { return $false }
  return ((Get-Content -Raw -LiteralPath $Path) -eq (Get-Content -Raw -LiteralPath $sharedMemory))
}

function Get-ModeText([string]$Path) {
  return [Convert]::ToString([int][System.IO.File]::GetUnixFileMode($Path), 8)
}

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('memory-setup-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

try {
  # A first run in an empty profile.
  $profileDir = Add-TestProfile 'first'
  $mem = Join-Path $profileDir '.config/ai-agent-config/memory'
  $code = Invoke-Setup $profileDir
  Confirm-That -Condition ($code -eq 0) -Good 'Setup with no agent selected still finishes' -Bad "setup exited $code"
  Confirm-That -Condition (Test-SharedMemoryLink (Join-Path $mem 'MEMORY.md')) -Good 'The shared memory is linked into the private memory folder and leads to the memory file of this checkout' -Bad 'no working link to the shared memory'
  Confirm-That -Condition (Test-Path -LiteralPath (Join-Path $mem 'LOCAL-MEMORY.md')) -Good 'A private local memory file is created' -Bad 'no local memory file'
  if ($isUnix) {
    Confirm-That -Condition ((Get-ModeText (Join-Path $mem 'LOCAL-MEMORY.md')) -eq '600') -Good 'The local memory file can be read and written by its owner only' -Bad 'the mode of the local memory file is not 600'
  } else {
    Write-Output 'skip - file modes do not exist on Windows'
  }

  # A second run keeps what the first run and the user left behind.
  Add-Content -LiteralPath (Join-Path $mem 'LOCAL-MEMORY.md') -Value '2026-12-20 pending a test entry'
  $before = Get-Content -Raw -LiteralPath (Join-Path $mem 'LOCAL-MEMORY.md')
  $code = Invoke-Setup $profileDir
  Confirm-That -Condition ($code -eq 0) -Good 'A second setup run finishes' -Bad "the second run exited $code"
  Confirm-That -Condition ((Get-Content -Raw -LiteralPath (Join-Path $mem 'LOCAL-MEMORY.md')) -eq $before) -Good 'A second setup run keeps the entries of the local memory file' -Bad 'the local memory file changed'
  Confirm-That -Condition (Test-SharedMemoryLink (Join-Path $mem 'MEMORY.md')) -Good 'A second setup run keeps the link' -Bad 'the link is gone or wrong'

  # The request mode links the memory too.
  $profileDir = Add-TestProfile 'request'
  $mem = Join-Path $profileDir '.config/ai-agent-config/memory'
  $code = Invoke-Setup $profileDir @('-Request')
  Confirm-That -Condition ($code -eq 0) -Good 'Setup in request mode finishes' -Bad "request mode exited $code"
  Confirm-That -Condition (Test-SharedMemoryLink (Join-Path $mem 'MEMORY.md')) -Good 'Setup in request mode links the shared memory' -Bad 'no working link to the shared memory'

  # A local memory file that already exists is not touched.
  $profileDir = Add-TestProfile 'existing'
  $mem = Join-Path $profileDir '.config/ai-agent-config/memory'
  New-Item -ItemType Directory -Force -Path $mem | Out-Null
  $localFile = Join-Path $mem 'LOCAL-MEMORY.md'
  [System.IO.File]::WriteAllText($localFile, "an old entry`n")
  if ($isUnix) { & chmod 640 $localFile }
  $code = Invoke-Setup $profileDir
  Confirm-That -Condition ($code -eq 0) -Good 'Setup finishes when a local memory file exists' -Bad "setup exited $code"
  Confirm-That -Condition ((Get-Content -Raw -LiteralPath $localFile).Trim() -eq 'an old entry') -Good 'An existing local memory file keeps its text' -Bad 'the text changed'
  if ($isUnix) {
    Confirm-That -Condition ((Get-ModeText $localFile) -eq '640') -Good 'An existing local memory file keeps its mode' -Bad 'the mode changed'
  }

  # A different file where the link belongs is refused, and replaced only on request.
  $profileDir = Add-TestProfile 'conflict'
  $mem = Join-Path $profileDir '.config/ai-agent-config/memory'
  New-Item -ItemType Directory -Force -Path $mem | Out-Null
  $linkPath = Join-Path $mem 'MEMORY.md'
  [System.IO.File]::WriteAllText($linkPath, "my own notes`n")
  $code = Invoke-Setup $profileDir
  Confirm-That -Condition ($code -ne 0) -Good 'A different file in place of the link stops setup' -Bad 'setup finished although a different file was in the way'
  Confirm-That -Condition ((Get-Content -Raw -LiteralPath $linkPath).Trim() -eq 'my own notes') -Good 'A different file in place of the link is kept' -Bad 'the different file changed'
  Confirm-That -Condition (-not (Get-Item -LiteralPath $linkPath -Force).LinkType) -Good 'A different file in place of the link is not turned into a link' -Bad 'the different file became a link'
  $code = Invoke-Setup $profileDir @('-BackupExisting')
  Confirm-That -Condition ($code -eq 0) -Good 'Setup with the backup option finishes' -Bad "setup exited $code"
  Confirm-That -Condition (Test-SharedMemoryLink $linkPath) -Good 'Setup with the backup option puts the link in place' -Bad 'no working link to the shared memory'
  $backups = @(Get-ChildItem -LiteralPath $mem -Filter 'MEMORY.md.backup.*' -Force)
  Confirm-That -Condition ($backups.Count -eq 1) -Good 'Setup with the backup option keeps the different file as a backup' -Bad "found $($backups.Count) backups"
  if ($backups.Count -eq 1) {
    Confirm-That -Condition ((Get-Content -Raw -LiteralPath $backups[0].FullName).Trim() -eq 'my own notes') -Good 'The backup has the old text' -Bad 'the backup text is wrong'
  }

  Write-Output "passed=$($script:passed) failed=$($script:failed)"
  if ($script:failed -gt 0) {
    Get-ChildItem -Path $tmp -Recurse -Filter 'setup.out' | ForEach-Object {
      Write-Output "== $($_.FullName)"
      Get-Content -LiteralPath $_.FullName
    }
  }
} finally {
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
if ($script:failed -gt 0) { exit 1 }
exit 0
