<#
.SYNOPSIS
    File suggestion script for Antigravity (PowerShell)
    Uses rg + fzf for fuzzy matching with enhanced features, or native PowerShell fallback.

.DESCRIPTION
    finds files based on query and ranks them by relevance.
#>

param(
    [string]$Query = "",
    [string]$ProjectDir = ".",
    [int]$MaxResults = 20
)

# Validate project directory
if (-not (Test-Path $ProjectDir)) {
    Write-Error "Project directory '$ProjectDir' does not exist."
    exit 1
}

Push-Location $ProjectDir

function Get-FileList {
    # Use ripgrep if available
    if (Get-Command rg -ErrorAction SilentlyContinue) {
        rg --files --follow --hidden --no-ignore-vcs `
            --type-add 'config:*.{json,yaml,yml,toml,ini,cfg}' `
            --type-add 'docs:*.{md,txt,doc,docx,pdf}' `
            --type-add 'scripts:*.{sh,bash,fish,zsh,ps1,py,js,ts}' `
            --type-add 'styles:*.{css,scss,sass,less}' `
            2>$null
            
        # Add manually some files that might be ignored or skipped
        $CommonFiles = @(
            "package.json", "package-lock.json", "yarn.lock", "pnpm-lock.yaml", 
            "tsconfig.json", ".gitignore", "README.md", "LICENSE", 
            "CHANGELOG.md", "CONTRIBUTING.md", "AGENTS.md"
        )
        foreach ($File in $CommonFiles) {
            if (Test-Path $File) { $File }
        }
        
        if (Test-Path ".gemini") {
            Get-ChildItem ".gemini" -Recurse -Filter "*.md" | ForEach-Object { $_.FullName.Replace($PWD.Path + "\", "") }
        }
        if (Test-Path ".agent") {
            Get-ChildItem ".agent" -Recurse -Filter "*.md" | ForEach-Object { $_.FullName.Replace($PWD.Path + "\", "") }
        }
    }
    else {
        # Fallback to Get-ChildItem
        Get-ChildItem -Recurse -File -Force | ForEach-Object { $_.FullName.Replace($PWD.Path + "\", "") }
    }
}

function Get-RankedResults {
    param(
        [string[]]$Files,
        [string]$SearchQuery
    )
    
    $RankedFiles = @()
    
    foreach ($File in $Files) {
        $Score = 0
        
        # Rankings
        if ($File -like "*$SearchQuery*") { $Score += 100 }
        
        $FileName = Split-Path $File -Leaf
        if ($FileName -like "*$SearchQuery*") { $Score += 50 }
        
        $DirName = Split-Path $File -Parent
        if ($DirName -like "*$SearchQuery*") { $Score += 25 }
        
        if ($File -like "*.$SearchQuery") { $Score += 10 }
        
        # File type preferences
        if ($File -match "\.(md|txt)$") { $Score += 5 }
        if ($File -match "\.(json|yaml|yml)$") { $Score += 5 }
        if ($File -match "\.(js|ts|jsx|tsx)$") { $Score += 3 }
        if ($File -match "\.(py|sh|bash|ps1)$") { $Score += 3 }
        
        # Penalty for length (prefer shorter paths)
        $Score -= ([math]::Floor($File.Length / 10))
        
        if ($Score -gt 0) {
            $RankedFiles += [PSCustomObject]@{
                Unformatted = $File
                Score       = $Score
            }
        }
    }
    
    $RankedFiles | Sort-Object Score -Descending | Select-Object -ExpandProperty Unformatted
}

$AllFiles = Get-FileList | Sort-Object -Unique

if ([string]::IsNullOrEmpty($Query)) {
    # No query
    $AllFiles | Select-Object -First $MaxResults
}
else {
    # Check for fzf
    if (Get-Command fzf -ErrorAction SilentlyContinue) {
        $AllFiles | fzf --filter "$Query" | Select-Object -First $MaxResults
    }
    else {
        # Custom ranking
        Get-RankedResults -Files $AllFiles -SearchQuery $Query | Select-Object -First $MaxResults
    }
}

Pop-Location
