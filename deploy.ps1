# Install or update this Rime setup. See README_TW.md. Learned words are never touched.
param([string]$Rime = "$env:APPDATA\Rime", [switch]$CopyOnly)
$ErrorActionPreference = 'Stop'
$backup = Join-Path $Rime ('backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))

function Backup-File($name) {
    $target = Join-Path $backup $name
    New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
    Move-Item -LiteralPath (Join-Path $Rime $name) $target
}

# Files of earlier versions
foreach ($name in 'cn_dicts\tw_chars.dict.yaml', 'lua\tw_form_memory.lua', 'opencc\tw_ice.json', 'opencc\tw_keep.txt',
    'opencc\tw_st_characters.txt', 'opencc\tw_st_phrases.txt', 'opencc\tw_variants.txt') {
    if (Test-Path (Join-Path $Rime $name)) { Backup-File $name }
}

$files = @(Get-ChildItem $PSScriptRoot -File | Where-Object { $_.Extension -in '.yaml', '.txt' -and $_.Name -ne 'recipe.yaml' })
$files += Get-ChildItem (('cn_dicts', 'en_dicts', 'lua', 'opencc') | ForEach-Object { Join-Path $PSScriptRoot $_ }) -File -Recurse
$changed = 0
foreach ($file in $files) {
    $name = $file.FullName.Substring($PSScriptRoot.Length + 1)
    $target = Join-Path $Rime $name
    if (Test-Path $target) {
        if ($name -eq 'custom_phrase.txt') { continue }  # personal phrases
        if ((Get-FileHash $target).Hash -eq (Get-FileHash $file.FullName).Hash) { continue }
        Backup-File $name
    }
    New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
    Copy-Item $file.FullName $target
    $changed++
}
Write-Host "Copied $changed files to $Rime"
if (Test-Path $backup) { Write-Host "Old files: $backup" }
if ($CopyOnly) { return }

$root = (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Rime\Weasel').WeaselRoot
cmd /c "start `"`" /wait `"$root\WeaselDeployer.exe`" /deploy"
$schema = Join-Path $Rime 'build\rime_ice.schema.yaml'
if ((Test-Path $schema) -and (Select-String -Quiet 'tw_form' $schema) -and (Test-Path "$Rime\build\rime_ice_tw.table.bin")) {
    Write-Host 'Done.'
} else {
    throw 'Deployment failed. Right-click the Weasel tray icon, choose deploy, and check %TEMP%\rime.weasel.'
}
