# Install the skills of this repo for the AI coding tools you use (Windows PowerShell).
#   .\scripts\install.ps1 -Scope user
#   .\scripts\install.ps1 -Scope project -Target C:\src\my-repo
#   -Tools claude,copilot,codex,gemini,cursor,windsurf  (default: all)
param(
  [ValidateSet('user','project')][string]$Scope = 'user',
  [string]$Target,
  [string[]]$Tools = @('claude','copilot','codex','gemini','cursor','windsurf')
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $PSScriptRoot
if ($Scope -eq 'project') { if (-not $Target) { throw 'Use -Target <repo-path> with -Scope project' }; $base = (Resolve-Path $Target).Path } else { $base = $HOME }
function Copy-Skills($dest) {
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  Get-ChildItem -Directory (Join-Path $here 'skills') | ForEach-Object {
    $d = Join-Path $dest $_.Name
    if (Test-Path $d) { Remove-Item -Recurse -Force $d }
    Copy-Item -Recurse $_.FullName $d; Write-Host "  $d"
  }
}
function Copy-Files($pattern, $dest) {
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  Copy-Item (Join-Path $here $pattern) $dest; Write-Host "  $dest"
}
foreach ($t in $Tools) {
  Write-Host "[$t]"
  switch ("$t`:$Scope") {
    { $_ -like 'claude:*' }  { Copy-Skills (Join-Path $base '.claude\skills') }
    'copilot:user'           { Copy-Skills (Join-Path $base '.copilot\skills') }
    'copilot:project'        { Copy-Skills (Join-Path $base '.github\skills'); Copy-Files 'adapters\copilot-prompts\*.prompt.md' (Join-Path $base '.github\prompts') }
    { $_ -like 'codex:*' }   { Copy-Skills (Join-Path $base '.agents\skills') }
    'gemini:project'         { Copy-Skills (Join-Path $base '.gemini\skills') }
    'gemini:user'            { Write-Host "  user scope: run 'gemini skills install <repo>\skills\<name>' (see README)" }
    'cursor:project'         { Copy-Files 'adapters\cursor\*.mdc' (Join-Path $base '.cursor\rules') }
    'cursor:user'            { Write-Host '  Cursor user rules live in Settings: paste adapters\cursor\<name>.mdc there, or install per project' }
    'windsurf:project'       { Copy-Files 'adapters\windsurf\*.md' (Join-Path $base '.windsurf\rules') }
    'windsurf:user'          { Write-Host '  Windsurf: install per project, or paste adapters\windsurf\<name>.md into global rules' }
    default                  { Write-Host "  unknown tool $t" }
  }
}
Write-Host 'Done. Restart the IDE or start a new chat session so the skills are picked up.'
