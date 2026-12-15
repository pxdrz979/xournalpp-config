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

    $EmergencySave = Join-Path $TargetDir "emergencysave.xopp"
    if (Test-Path $EmergencySave) {
        Remove-Item -Path $EmergencySave -Force
        Write-Host "Arquivo emergencysave.xopp antigo removido (preservado no backup) para aplicar o template escuro na abertura." -ForegroundColor Yellow
    }
}

New-Item -ItemType Directory -Force -Path (Join-Path $TargetDir "palettes") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TargetDir "plugins\FitWidthCenter") | Out-Null

Copy-Item -Path (Join-Path $SourceDir "toolbar.ini") -Destination (Join-Path $TargetDir "toolbar.ini") -Force
Copy-Item -Path (Join-Path $SourceDir "palettes\samsung-tab-s10-dark.gpl") -Destination (Join-Path $TargetDir "palettes\samsung-tab-s10-dark.gpl") -Force
Copy-Item -Path (Join-Path $SourceDir "plugins\FitWidthCenter\*") -Destination (Join-Path $TargetDir "plugins\FitWidthCenter\") -Force

# Detecta automaticamente o template padrao do LaTeX instalado neste PC
$LatexTemplateCandidates = @(
    (Join-Path $env:LOCALAPPDATA "Programs\Xournal++\share\xournalpp\resources\default_template.tex"),
    "C:\Program Files\Xournal++\share\xournalpp\resources\default_template.tex",
    "C:\Program Files (x86)\Xournal++\share\xournalpp\resources\default_template.tex"
)
$LatexTemplatePath = ""
foreach ($Candidate in $LatexTemplateCandidates) {
    if (Test-Path $Candidate) {
        $LatexTemplatePath = $Candidate
        break
    }
}

# Ajusta os caminhos para o usuario e instalacao atuais deste PC
$SettingsContent = Get-Content -Path (Join-Path $SourceDir "settings.xml") -Raw -Encoding UTF8
$SettingsContent = $SettingsContent.Replace("{{XOURNALPP_DIR}}", $TargetDir)
$SettingsContent = $SettingsContent.Replace("{{LATEX_TEMPLATE_PATH}}", $LatexTemplatePath)
[System.IO.File]::WriteAllText((Join-Path $TargetDir "settings.xml"), $SettingsContent, [System.Text.UTF8Encoding]::new($false))

Write-Host "Configuracao do Xournal++ aplicada com sucesso em: $TargetDir" -ForegroundColor Green
Write-Host "Agora basta abrir o Xournal++!" -ForegroundColor Cyan
