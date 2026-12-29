$ErrorActionPreference = 'Stop'

$RepoRoot = Split-Path -Parent $PSScriptRoot
$ConfigDir = Join-Path $RepoRoot 'config'
$Timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false

$Mappings = @(
    @{
        Source = Join-Path $ConfigDir 'aider.model.settings.yml'
        Target = Join-Path $env:USERPROFILE '.aider.model.settings.yml'
    },
    @{
        Source = Join-Path $ConfigDir 'aider.model.metadata.json'
        Target = Join-Path $env:USERPROFILE '.aider.model.metadata.json'
    }
)

foreach ($item in $Mappings) {
    if (-not (Test-Path $item.Source)) {
        throw "Missing template file: $($item.Source)"
    }
    if (Test-Path $item.Target) {
        $backup = "$($item.Target).bak.$Timestamp"
        Copy-Item -Path $item.Target -Destination $backup -Force
        Write-Host "Backed up existing file to: $backup"
    }
    $content = [System.IO.File]::ReadAllText($item.Source, [System.Text.Encoding]::UTF8)
    [System.IO.File]::WriteAllText($item.Target, $content, $Utf8NoBom)
    Write-Host "Installed: $($item.Target)"
}

Write-Host "`nDone. Aider is now configured for openai/qwen3.8-27b-colab."
