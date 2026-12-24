$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$GeminiDir = Join-Path $env:USERPROFILE ".gemini\config"
$SkillsDir = Join-Path $env:USERPROFILE ".agents\skills"

New-Item -ItemType Directory -Force -Path $GeminiDir, $SkillsDir | Out-Null

$GeminiTarget = Join-Path $GeminiDir "GEMINI.md"
if (Test-Path $GeminiTarget) { Remove-Item $GeminiTarget -Force }
New-Item -ItemType SymbolicLink -Path $GeminiTarget -Target (Join-Path $RepoDir "GEMINI.md") | Out-Null

Get-ChildItem -Path (Join-Path $RepoDir "skills") -Directory | ForEach-Object {
    $Target = Join-Path $SkillsDir $_.Name
    if (Test-Path $Target) { Remove-Item $Target -Recurse -Force }
    New-Item -ItemType SymbolicLink -Path $Target -Target $_.FullName | Out-Null
    Write-Host "Linked skill: $($_.Name)"
}

Write-Host "Done! All skills and GEMINI.md are linked."
