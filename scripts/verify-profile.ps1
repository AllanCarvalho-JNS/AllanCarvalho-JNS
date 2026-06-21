$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$required = @(
    "README.md",
    "SECURITY.md",
    "assets/allcarv-labs-banner.png",
    "assets/allcarv-labs-icon.png",
    "assets/engineering-status.svg"
)

foreach ($relativePath in $required) {
    $path = Join-Path $root $relativePath
    if (-not (Test-Path -LiteralPath $path)) {
        throw "Required profile asset not found: $relativePath"
    }
}

$forbiddenExtensions = @(".pdf", ".dwg", ".dwt", ".dll", ".exe", ".pfx", ".pem")
$forbiddenFiles = Get-ChildItem -Path $root -Recurse -File |
    Where-Object {
        $_.FullName -notmatch "\\.git\\" -and
        ($_.Extension.ToLowerInvariant() -in $forbiddenExtensions -or $_.Name -eq ".env")
    }

if ($forbiddenFiles) {
    $names = $forbiddenFiles.FullName -join [Environment]::NewLine
    throw "Forbidden public profile artifacts detected:$([Environment]::NewLine)$names"
}

[xml](Get-Content -LiteralPath (Join-Path $root "assets/engineering-status.svg") -Raw) | Out-Null
Write-Host "ALLCARV Labs profile verification passed." -ForegroundColor Cyan

