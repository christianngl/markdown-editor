# Startet den Markdown Editor (Ziel der Desktop-Verknuepfung):
# 1. kein git pull: den Abgleich mit GitHub macht pinx (danach ruft pinx dieses Skript mit -NurBauen auf)
# 2. baut bin\MarkdownEditor.exe neu, wenn Quellcode, Assets, build.ps1 oder csproj neuer sind als die exe
# 3. startet die exe (Argumente, z. B. eine .md-Datei, werden durchgereicht)
param([switch]$NurBauen)   # nur bauen, nicht starten (pinx nach dem Abgleich)
$ErrorActionPreference = 'Continue'
$root = $PSScriptRoot
$exe = Join-Path $root 'bin\MarkdownEditor.exe'


$quellen = @(Get-ChildItem (Join-Path $root 'src'), (Join-Path $root 'assets') -Recurse -File -ErrorAction SilentlyContinue) +
           @(Get-Item (Join-Path $root 'build.ps1'), (Join-Path $root 'app.manifest'), (Join-Path $root 'MarkdownEditor.csproj'), (Join-Path $root 'CHANGELOG.md') -ErrorAction SilentlyContinue)
$neueste = ($quellen | Measure-Object LastWriteTime -Maximum).Maximum
if (-not (Test-Path $exe) -or $neueste -gt (Get-Item $exe).LastWriteTime) {
    try { & (Join-Path $root 'build.ps1') | Out-Null } catch { }   # schlaegt fehl, wenn der Editor gerade laeuft: dann alte exe starten
}

if ($NurBauen) { return }
if (Test-Path $exe) {
    if ($args.Count) { Start-Process $exe -ArgumentList ($args | ForEach-Object { "`"$_`"" }) } else { Start-Process $exe }
}
