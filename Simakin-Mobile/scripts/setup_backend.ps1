#Requires -Version 5.1
<#
.SYNOPSIS
    Setup dan jalankan Back-End Laravel untuk proyek SimakIn.

.DESCRIPTION
    Script ini akan:
      1. Clone repo Laravel dari GitHub (jika folder backend belum ada)
      2. Copy .env.example ke .env (jika belum ada)
      3. Generate APP_KEY Laravel
      4. Install Composer dependencies
      5. Jalankan: php artisan serve --host=127.0.0.1 --port=8000

.NOTES
    Prasyarat (harus sudah terinstall):
      - PHP >= 8.1    (cek: php -v)
      - Composer      (cek: composer -V)
      - Git           (cek: git --version)

    Cara pakai:
      .\scripts\setup_backend.ps1
#>

# --- KONFIGURASI ------------------------------------------------------------
$REPO_URL     = "https://github.com/Proyek-Aplikasi-Dasar/simakin-api.git"
$REPO_BRANCH  = "develop"
$BACKEND_DIR  = "backend"
$BACKEND_PORT = 8000
$BACKEND_HOST = "127.0.0.1"
# ----------------------------------------------------------------------------

$ErrorActionPreference = "Stop"
$RootDir = Split-Path -Parent $PSScriptRoot

function Write-Step { param($msg) Write-Host "" ; Write-Host ">>> $msg" -ForegroundColor Cyan }
function Write-Ok   { param($msg) Write-Host "    [OK]   $msg" -ForegroundColor Green }
function Write-Warn { param($msg) Write-Host "    [WARN] $msg" -ForegroundColor Yellow }
function Write-Err  { param($msg) Write-Host "    [ERR]  $msg" -ForegroundColor Red }

# --- 0. Validasi prasyarat --------------------------------------------------
Write-Step "Memeriksa prasyarat..."

$missing = @()
foreach ($cmd in @("php", "composer", "git")) {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        $missing += $cmd
    }
}

if ($missing.Count -gt 0) {
    Write-Err "Perintah berikut tidak ditemukan: $($missing -join ', ')"
    Write-Host "    Silakan install terlebih dahulu:" -ForegroundColor Yellow
    if ($missing -contains "php")      { Write-Host "      PHP:      https://www.php.net/downloads" }
    if ($missing -contains "composer") { Write-Host "      Composer: https://getcomposer.org/download/" }
    if ($missing -contains "git")      { Write-Host "      Git:      https://git-scm.com/downloads" }
    exit 1
}
Write-Ok "PHP, Composer, dan Git tersedia"

$BackendPath = Join-Path $RootDir $BACKEND_DIR

# --- 1. Clone repo (jika belum ada) -----------------------------------------
Write-Step "Memeriksa folder backend ($BACKEND_DIR)..."
if (Test-Path $BackendPath) {
    Write-Ok "Folder '$BACKEND_DIR' sudah ada -- skip clone"
    Write-Host "    (untuk memperbarui: cd $BACKEND_DIR && git pull)" -ForegroundColor DarkGray
} else {
    Write-Host "    Clone dari: $REPO_URL (branch: $REPO_BRANCH)" -ForegroundColor DarkGray
    Set-Location $RootDir
    git clone --branch $REPO_BRANCH $REPO_URL $BACKEND_DIR
    Write-Ok "Clone selesai -> $BackendPath (branch: $REPO_BRANCH)"
}

Set-Location $BackendPath

# --- 2. Buat .env dari .env.example -----------------------------------------
Write-Step "Memeriksa file .env..."
if (-not (Test-Path ".env")) {
    if (Test-Path ".env.example") {
        Copy-Item ".env.example" ".env"
        Write-Ok ".env dibuat dari .env.example"

        # Ganti ke SQLite agar tidak butuh MySQL server untuk development
        (Get-Content ".env") `
            -replace "DB_CONNECTION=mysql",   "DB_CONNECTION=sqlite" `
            -replace "DB_HOST=.*",            "# DB_HOST=127.0.0.1" `
            -replace "DB_PORT=.*",            "# DB_PORT=3306" `
            -replace "DB_DATABASE=.*",        "# DB_DATABASE=simakin" `
            -replace "DB_USERNAME=.*",        "# DB_USERNAME=root" `
            -replace "DB_PASSWORD=.*",        "# DB_PASSWORD=" `
            -replace "SANCTUM_STATEFUL_DOMAINS=.*", "SANCTUM_STATEFUL_DOMAINS=localhost,localhost:8000,127.0.0.1,127.0.0.1:8000,::1" `
            -replace "FRONTEND_URL=.*",       "FRONTEND_URL=http://localhost" `
            -replace "ADMIN_URL=.*",          "ADMIN_URL=http://localhost" |
            Set-Content ".env"

        # Buat file SQLite
        $sqliteFile = Join-Path $BackendPath "database\database.sqlite"
        if (-not (Test-Path $sqliteFile)) {
            New-Item -ItemType File -Path $sqliteFile -Force | Out-Null
            Write-Ok "File database SQLite dibuat: database\database.sqlite"
        }
        Write-Ok ".env dikonfigurasi untuk SQLite (tidak butuh MySQL)"
    } else {
        Write-Warn ".env.example tidak ditemukan -- buat .env secara manual"
    }
} else {
    Write-Ok ".env sudah ada"
}

# --- 3. Install Composer dependencies ----------------------------------------
Write-Step "Menginstall Composer dependencies..."
if (Test-Path "vendor") {
    Write-Ok "Folder vendor sudah ada -- skip composer install"
    Write-Host "    (untuk update: composer update)" -ForegroundColor DarkGray
} else {
    composer install --no-interaction --prefer-dist --optimize-autoloader --ignore-platform-req=ext-gd
    Write-Ok "Composer install selesai"
}

# --- 4. Generate APP_KEY -----------------------------------------------------
Write-Step "Memeriksa APP_KEY..."
$envContent = Get-Content ".env" -Raw
if ($envContent -match "APP_KEY=base64:") {
    Write-Ok "APP_KEY sudah ter-generate"
} else {
    php artisan key:generate
    Write-Ok "APP_KEY berhasil di-generate"
}

# --- 5. Jalankan migrasi & seeder ----------------------------------------
Write-Step "Migrasi dan seeding database..."
$migrateAnswer = Read-Host "    Jalankan 'php artisan migrate --seed'? (y/N)"
if ($migrateAnswer -match "^[yY]") {
    php artisan migrate --seed
    Write-Ok "Migrasi dan seeding selesai"
} else {
    Write-Warn "Migrasi dilewati -- jalankan manual: php artisan migrate --seed"
}

# --- 6. Jalankan Laravel server ----------------------------------------------
Write-Step "Menjalankan Laravel development server..."
Write-Host ""
Write-Host "  +--------------------------------------------------+" -ForegroundColor Green
Write-Host "  |  Backend aktif di: http://${BACKEND_HOST}:${BACKEND_PORT}       |" -ForegroundColor Green
Write-Host "  |  API endpoint:     http://${BACKEND_HOST}:${BACKEND_PORT}/api   |" -ForegroundColor Green
Write-Host "  |                                                  |" -ForegroundColor Green
Write-Host "  |  Flutter app sudah dikonfigurasi ke URL ini      |" -ForegroundColor Green
Write-Host "  |                                                  |" -ForegroundColor Green
Write-Host "  |  Tekan Ctrl+C untuk menghentikan server          |" -ForegroundColor Green
Write-Host "  +--------------------------------------------------+" -ForegroundColor Green
Write-Host ""

php artisan serve --host=$BACKEND_HOST --port=$BACKEND_PORT
