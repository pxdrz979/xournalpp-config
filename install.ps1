# Instala a configuracao do Xournal++ (Samsung Tab S10 Dark + Plugin FitWidthCenter)
# Uso: .\install.ps1

$ErrorActionPreference = "Stop"

$Running = Get-Process -Name "xournalpp" -ErrorAction SilentlyContinue
if ($Running) {
    Write-Warning "O Xournal++ esta aberto. Feche o Xournal++ antes de rodar o install.ps1 para evitar que settings.xml seja sobrescrito ao fechar."
    exit 1
}

$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceDir = Join-Path $RepoDir "config"
$TargetDir = Join-Path $env:LOCALAPPDATA "xournalpp"

if (Test-Path $TargetDir) {
    $Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $BackupDir = "$TargetDir.backup-$Stamp"
    Copy-Item -Path $TargetDir -Destination $BackupDir -Recurse -Force
    Write-Host "Backup da config anterior salvo em: $BackupDir" -ForegroundColor DarkGray
}

New-Item -ItemType Directory -Force -Path (Join-Path $TargetDir "palettes") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TargetDir "plugins\FitWidthCenter") | Out-Null

Copy-Item -Path (Join-Path $SourceDir "toolbar.ini") -Destination (Join-Path $TargetDir "toolbar.ini") -Force
Copy-Item -Path (Join-Path $SourceDir "palettes\samsung-tab-s10-dark.gpl") -Destination (Join-Path $TargetDir "palettes\samsung-tab-s10-dark.gpl") -Force
Copy-Item -Path (Join-Path $SourceDir "plugins\FitWidthCenter\*") -Destination (Join-Path $TargetDir "plugins\FitWidthCenter\") -Force

# Ajusta o caminho da paleta para o usuario atual deste PC
$SettingsContent = Get-Content -Path (Join-Path $SourceDir "settings.xml") -Raw -Encoding UTF8
$SettingsContent = $SettingsContent.Replace("{{XOURNALPP_DIR}}", $TargetDir)
[System.IO.File]::WriteAllText((Join-Path $TargetDir "settings.xml"), $SettingsContent, [System.Text.UTF8Encoding]::new($false))

Write-Host "Configuracao do Xournal++ aplicada com sucesso em: $TargetDir" -ForegroundColor Green
Write-Host "Agora basta abrir o Xournal++!" -ForegroundColor Cyan
