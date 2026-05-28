#Requires -Version 5.1
# Start: run start-all.cmd from repo root, or:
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\start-all.ps1
param(
    [switch]$SkipFlutter,
    [string]$Device = 'windows'
)

$ErrorActionPreference = 'Stop'

if (-not $PSScriptRoot) {
    Write-Host 'Запусти скрипт из файла .ps1 (не копируй код в консоль).' -ForegroundColor Red
    exit 1
}

$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location $ProjectRoot

Write-Host ('Каталог проекта: ' + $ProjectRoot) -ForegroundColor Cyan

function Test-DockerDaemon {
    try {
        docker info 2>$null | Out-Null
        return $LASTEXITCODE -eq 0
    } catch {
        return $false
    }
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "Docker не найден в PATH. Установи Docker Desktop и перезапусти терминал." -ForegroundColor Red
    exit 1
}

if (-not (Test-DockerDaemon)) {
    Write-Host "Docker Engine не отвечает. Запусти Docker Desktop и дождись статуса running." -ForegroundColor Red
    exit 1
}

Write-Host "Сборка и запуск контейнеров (postgres + api)..." -ForegroundColor Cyan
docker compose up -d --build
if ($LASTEXITCODE -ne 0) {
    Write-Host "docker compose завершился с ошибкой." -ForegroundColor Red
    exit $LASTEXITCODE
}

$healthUrl = 'http://127.0.0.1:8080/health'
$maxAttempts = 45
$ok = $false
for ($i = 1; $i -le $maxAttempts; $i++) {
    try {
        $r = Invoke-WebRequest -Uri $healthUrl -UseBasicParsing -TimeoutSec 3
        if ($r.StatusCode -eq 200) {
            $ok = $true
            break
        }
    } catch {
    }
    $waitMsg = [string]::Format('  ожидание API {0}/{1}...', $i, $maxAttempts)
    Write-Host $waitMsg -ForegroundColor DarkGray
    Start-Sleep -Seconds 2
}

if (-not $ok) {
    Write-Host "API не ответил на $healthUrl за отведённое время. Смотри логи: docker compose logs --follow api" -ForegroundColor Red
    exit 1
}

Write-Host "API доступен: $healthUrl" -ForegroundColor Green

if ($SkipFlutter) {
    Write-Host "Готово (Flutter пропущен). Остановка: docker compose down" -ForegroundColor Cyan
    exit 0
}

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host "Flutter не найден в PATH. Добавь SDK в PATH или запусти из терминала, где flutter доступен." -ForegroundColor Yellow
    exit 1
}

Write-Host "flutter pub get..." -ForegroundColor Cyan
flutter pub get
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Write-Host ('Запуск приложения (устройство: ' + $Device + ')...') -ForegroundColor Cyan
flutter run -d $Device
