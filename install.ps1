$ErrorActionPreference = "Stop"

$RepoDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$RepoSkillsDir = Join-Path $RepoDir "skills"
$GeminiDir = Join-Path $env:USERPROFILE ".gemini\config"
$GeminiSkillsDir = Join-Path $GeminiDir "skills"
$SkillsDir = Join-Path $env:USERPROFILE ".agents\skills"

New-Item -ItemType Directory -Force -Path $GeminiDir, $SkillsDir | Out-Null

function Test-SymlinkSupport {
    $probeLink = Join-Path $env:TEMP ("agent-workflow-symlink-test-" + [Guid]::NewGuid().ToString("N"))
    try {
        New-Item -ItemType SymbolicLink -Path $probeLink -Target $RepoDir | Out-Null
        [System.IO.Directory]::Delete($probeLink)
        return $true
    } catch {
        if (Test-Path -LiteralPath $probeLink) {
            [System.IO.Directory]::Delete($probeLink)
        }
        return $false
    }
}

function Remove-PathSafely {
    param([Parameter(Mandatory)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        return
    }

    $item = Get-Item -LiteralPath $Path -Force
    if ($item.LinkType) {
        if ($item.PSIsContainer) {
            [System.IO.Directory]::Delete($Path)
        } else {
            [System.IO.File]::Delete($Path)
        }
    } else {
        Remove-Item -LiteralPath $Path -Recurse -Force
    }
}

function New-LinkSafely {
    param(
        [Parameter(Mandatory)][string]$LinkPath,
        [Parameter(Mandatory)][string]$TargetPath,
        [Parameter(Mandatory)][bool]$IsDirectory,
        [Parameter(Mandatory)][bool]$UseSymlink
    )

    # Skip recreating if link already points to the exact target
    if (Test-Path -LiteralPath $LinkPath) {
        $existing = Get-Item -LiteralPath $LinkPath -Force
        if ($existing.LinkType) {
            $targets = @($existing.Target)
            if ($targets.Count -gt 0 -and ($targets[0].TrimEnd('\') -ieq $TargetPath.TrimEnd('\'))) {
                return
            }
        }
    }

    $linkType = if ($UseSymlink) {
        "SymbolicLink"
    } elseif ($IsDirectory) {
        "Junction"
    } else {
        "HardLink"
    }

    Remove-PathSafely -Path $LinkPath
    try {
        New-Item -ItemType $linkType -Path $LinkPath -Target $TargetPath | Out-Null
    } catch {
        throw "Failed to create $linkType '$LinkPath' -> '$TargetPath'. Run PowerShell as Administrator or enable Windows Developer Mode. Details: $($_.Exception.Message)"
    }
}

$canSymlink = Test-SymlinkSupport
if (-not $canSymlink) {
    Write-Host "Note: Symlink privilege unavailable (no Admin / Developer Mode). Using Junctions for skill folders and HardLink for GEMINI.md."
}

# Link global GEMINI.md
$GeminiTarget = Join-Path $GeminiDir "GEMINI.md"
New-LinkSafely -LinkPath $GeminiTarget -TargetPath (Join-Path $RepoDir "GEMINI.md") -IsDirectory $false -UseSymlink $canSymlink

# Remove dangling links in ~/.agents/skills that pointed to renamed/removed skills in this repo
Get-ChildItem -LiteralPath $SkillsDir -Force -ErrorAction SilentlyContinue | ForEach-Object {
    if ($_.LinkType -in @("SymbolicLink", "Junction")) {
        $targets = @($_.Target)
        $targetPath = if ($targets.Count -gt 0) { $targets[0] } else { "" }
        if ($targetPath -like "$RepoSkillsDir\*" -and -not (Test-Path -LiteralPath $targetPath)) {
            Remove-PathSafely -Path $_.FullName
            Write-Host "Removed stale link: $($_.Name)"
        }
    }
}

# Link every skill directory and remove any shadowing copy in ~/.gemini/config/skills
Get-ChildItem -LiteralPath $RepoSkillsDir -Directory | ForEach-Object {
    $skillName = $_.Name
    $shadowPath = Join-Path $GeminiSkillsDir $skillName
    if (Test-Path -LiteralPath $shadowPath) {
        Remove-PathSafely -Path $shadowPath
        Write-Host "Removed shadowing copy: $shadowPath"
    }

    $Target = Join-Path $SkillsDir $skillName
    New-LinkSafely -LinkPath $Target -TargetPath $_.FullName -IsDirectory $true -UseSymlink $canSymlink
    Write-Host "Linked skill: $skillName"
}

Write-Host "Done! All skills and GEMINI.md are linked."
