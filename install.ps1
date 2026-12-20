# Kit Montage IA de Thévada Dek : installation complète sur Windows 10 / 11
# À lancer dans PowerShell :
#   irm https://raw.githubusercontent.com/thevadadek-cpu/montage-ia/main/install.ps1 | iex
# Relançable sans risque : ce qui est déjà installé est gardé, tes fichiers ne sont jamais écrasés.
# Les fichiers du kit (CLAUDE.md, ETAPES.md, ERREURS.md, styles) sont lus dans install.sh : une seule source pour Mac et Windows.

& {
$ErrorActionPreference = "Stop"
$H   = $env:USERPROFILE
$KIT = Join-Path $H "Montage-IA"
$RAW = "https://raw.githubusercontent.com/thevadadek-cpu/montage-ia/main"
$utf8 = New-Object System.Text.UTF8Encoding $false

function Ok($m)    { Write-Host "OK  $m" -ForegroundColor Green }
function Etape($m) { Write-Host ""; Write-Host "== $m ==" -ForegroundColor Cyan }
function Refresh-Path {
  $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
}
function Add-UserPath($p) {
  $u = [Environment]::GetEnvironmentVariable("Path", "User"); if (-not $u) { $u = "" }
  if ($u -notlike "*$p*") { [Environment]::SetEnvironmentVariable("Path", (($u.TrimEnd(';') + ";" + $p).TrimStart(';')), "User") }
  if ($env:Path -notlike "*$p*") { $env:Path = $env:Path + ";" + $p }
}
function Native {
  # Lance un programme externe sans que ses messages d'erreur arrêtent le script (Windows PowerShell 5.1)
  # (pas de bloc param : les options comme -e ou -m doivent arriver telles quelles au programme)
  $exe = $args[0]; $rest = @($args | Select-Object -Skip 1)
  $old = $ErrorActionPreference; $ErrorActionPreference = "Continue"
  try { & $exe @rest 2>&1 | Out-Null; $code = $LASTEXITCODE } finally { $ErrorActionPreference = $old }
  return $code
}
function Find-Python {
  foreach ($c in @("$env:LOCALAPPDATA\Programs\Python\Python312\python.exe", "$env:ProgramFiles\Python312\python.exe")) {
    if (Test-Path $c) { return $c }
  }
  $g = Get-Command python -ErrorAction SilentlyContinue
  if ($g -and $g.Source -notlike "*WindowsApps*") { return $g.Source }
  return $null
}

try { Set-ExecutionPolicy -Scope CurrentUser RemoteSigned -Force -ErrorAction Stop } catch { }

if (-not $env:SKIP_INSTALL) {
  Etape "1/5 Outils vidéo (ffmpeg complet, yt-dlp, Python, Node, Git)"
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw "winget est introuvable. Ouvre le Microsoft Store, mets à jour « Programme d'installation d'application » (App Installer), puis relance ce bloc."
  }
  foreach ($id in @("Gyan.FFmpeg", "yt-dlp.yt-dlp", "Python.Python.3.12", "OpenJS.NodeJS.LTS", "Git.Git")) {
    Write-Host "  installation de $id ..."
    $null = Native winget install -e --id $id --silent --accept-source-agreements --accept-package-agreements
  }
  Refresh-Path
  Add-UserPath "$env:LOCALAPPDATA\Microsoft\WinGet\Links"
  $py = Find-Python
  if ($py) { Add-UserPath (Split-Path $py); Add-UserPath (Join-Path (Split-Path $py) "Scripts") }
  foreach ($t in @("ffmpeg", "ffprobe", "yt-dlp", "node", "git")) {
    if (Get-Command $t -ErrorAction SilentlyContinue) { Ok $t } else { Write-Host "  $t pas encore visible : il le sera après redémarrage de PowerShell." -ForegroundColor Yellow }
  }

  Etape "2/5 Claude Code"
  if (-not (Get-Command claude -ErrorAction SilentlyContinue) -and -not (Test-Path "$H\.local\bin\claude.exe")) {
    powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://claude.ai/install.ps1 | iex"
  }
  Add-UserPath "$H\.local\bin"
  Ok "Claude Code"
}

Etape "3/5 Dossier de travail Montage-IA"
foreach ($d in @("moteur", "styles\references", "musiques", "sfx", "projets")) {
  New-Item -ItemType Directory -Force (Join-Path $KIT $d) | Out-Null
}
# Les fichiers du kit sont dans install.sh : à côté de ce script (zip de secours) ou sur GitHub
$local = if ($PSScriptRoot) { Join-Path $PSScriptRoot "install.sh" } else { $null }
if ($local -and (Test-Path $local)) {
  $sh = [System.IO.File]::ReadAllText($local, $utf8)
} else {
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $wc = New-Object System.Net.WebClient
  $wc.Encoding = [System.Text.Encoding]::UTF8
  $sh = $wc.DownloadString("$RAW/install.sh")
}
$blocs = [regex]::Matches($sh, "(?s)ecrire ""\`$KIT/([^""]+)"" <<'KIT_FILE_END'\r?\n(.*?)\r?\nKIT_FILE_END")
if ($blocs.Count -lt 5) { throw "Les fichiers du kit n'ont pas pu être lus (connexion ?). Relance ce bloc." }
foreach ($b in $blocs) {
  $f = Join-Path $KIT ($b.Groups[1].Value -replace "/", "\")
  if (Test-Path $f) { Write-Host "  (gardé, déjà présent) $f" }
  else { [System.IO.File]::WriteAllText($f, $b.Groups[2].Value + "`n", $utf8); Write-Host "  créé $f" }
}
$claudeMd = Join-Path $KIT "CLAUDE.md"
$win = @'

## Sur Windows (cet ordinateur)
Ces règles remplacent celles du dessus quand elles parlent du Mac.
- Le Terminal = PowerShell. Tes commandes passent par Git Bash (installé avec le kit) ou par PowerShell : jamais de commande propre au Mac (brew, open, osascript, pbcopy, say, caffeinate).
- Python : toujours .venv/Scripts/python.exe (Git Bash) ou .venv\Scripts\python.exe (PowerShell), jamais python3 ni .venv/bin/python.
- ffmpeg : version complète (Gyan.FFmpeg). Export H.264 : à la place de h264_videotoolbox, prends l'encodeur matériel disponible (h264_nvenc pour une carte NVIDIA, h264_qsv pour Intel, h264_amf pour AMD) après l'avoir vérifié avec `ffmpeg -hide_banner -encoders` et un test de 2 s. À défaut : libx264, preset medium, crf 18.
- Polices : Helvetica Neue et Didot n'existent pas sur Windows. Prends les plus proches sur Google Fonts (Inter pour Helvetica Neue, Bodoni Moda pour Didot, Montserrat existe), télécharge-les dans moteur/fonts/ et donne ce dossier à ffmpeg (fontsdir) pour les sous-titres ASS.
- Chemins dans les filtres ffmpeg (subtitles, ass) : des / et le « : » du lecteur échappé (C\:/Users/...).
- Rendus en parallèle : 3 maximum, 2 si l'ordinateur a 8 Go de mémoire.
- Google Drive : le dossier Drive est le lecteur G: de Google Drive pour ordinateur (dans l'Explorateur de fichiers, pas le Finder).
- Instagram avec yt-dlp : sur Windows, --cookies-from-browser chrome échoue souvent (Chrome protège ses cookies). Essaie --cookies-from-browser firefox ou edge, sinon demande-moi d'exporter un fichier cookies.txt.
- Ouvrir une vidéo ou la page de revue : Start-Process "<fichier>".
- Les clés ELEVENLABS_API_KEY et GROQ_API_KEY sont des variables d'environnement de l'utilisateur Windows.
'@
$cur = [System.IO.File]::ReadAllText($claudeMd, $utf8)
if ($cur -notlike "*## Sur Windows*") { [System.IO.File]::WriteAllText($claudeMd, $cur + $win, $utf8); Write-Host "  règles Windows ajoutées à CLAUDE.md" }

if (-not $env:SKIP_INSTALL) {
  $py = Find-Python
  if (-not (Test-Path "$KIT\.venv\Scripts\python.exe")) {
    if ($py) { & $py -m venv "$KIT\.venv" }
    elseif (Get-Command py -ErrorAction SilentlyContinue) { & py -3 -m venv "$KIT\.venv" }
    else { throw "Python est introuvable. Ferme PowerShell, rouvre-le et relance ce bloc." }
  }
  $null = Native "$KIT\.venv\Scripts\python.exe" -m pip install -q --upgrade pip
  if ((Native "$KIT\.venv\Scripts\python.exe" -m pip install -q numpy pillow opencv-python requests) -ne 0) {
    Write-Host "  Les modules Python ne se sont pas tous installés : Claude les réinstallera au premier message de vérification." -ForegroundColor Yellow
  }
}
Ok "Dossier prêt : $KIT"

Etape "4/5 Raccourci cc et skills de méthode"
# Raccourci : taper cc dans PowerShell ouvre Claude dans le dossier de montage, sans demandes d'autorisation
if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Force $PROFILE | Out-Null }
if (-not (Select-String -Path $PROFILE -Pattern "function cc" -Quiet)) {
  Add-Content $PROFILE 'function cc { Set-Location "$env:USERPROFILE\Montage-IA"; claude --dangerously-skip-permissions @args }'
}
Ok "Raccourci cc créé"
if (-not $env:SKIP_INSTALL) {
  $cl = Get-Command claude -ErrorAction SilentlyContinue
  $CL = if ($cl) { $cl.Source } else { "$H\.local\bin\claude.exe" }
  if (Test-Path $CL) {
    if ((Native $CL plugin marketplace add yousseni08-hue/kit-montage-ia-savoire) -ne 0) { $null = Native $CL plugin marketplace update savoire }
    $rc = Native $CL plugin install montage-savoire@savoire
    if ($rc -ne 0) { $rc = Native $CL plugin update montage-savoire@savoire }
    if ($rc -eq 0) { Ok "Skills de méthode et de style installés" }
    else { Write-Host "  Skills de méthode et de style : à installer dans Claude avec /plugin install montage-savoire --marketplace yousseni08-hue/kit-montage-ia-savoire" -ForegroundColor Yellow }
  }
}

if (-not $env:SKIP_KEYS) {
  Etape "5/5 Clés API (tape Entrée pour passer, tu pourras relancer plus tard)"
  foreach ($k in @(@("ELEVENLABS_API_KEY", "ElevenLabs (elevenlabs.io > Developers > API Keys)"), @("GROQ_API_KEY", "Groq (console.groq.com > API Keys, optionnel)"))) {
    if ([Environment]::GetEnvironmentVariable($k[0], "User")) { Ok "$($k[0]) déjà enregistrée"; continue }
    $s = Read-Host "Colle ta clé $($k[1]) puis Entrée" -AsSecureString
    $v = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
    if ($v) { [Environment]::SetEnvironmentVariable($k[0], $v, "User"); Ok "$($k[0]) enregistrée" } else { Write-Host "  passée" }
  }
}

Write-Host ""
Write-Host "Terminé. Tu peux fermer cette fenêtre." -ForegroundColor Green
Write-Host ""
Write-Host "Ensuite : quitte complètement l'appli Claude (clic droit sur son icône dans la barre des tâches, Fermer la fenêtre), rouvre-la,"
Write-Host "onglet Code, Nouvelle session sur le dossier Montage-IA, et colle le message de vérification du cours."
Write-Host "(Si tu préfères PowerShell : ouvre-en un nouveau et tape cc)"
Write-Host ""
}
