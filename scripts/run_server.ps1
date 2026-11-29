# 부산핏 백엔드 서버 실행 (http://127.0.0.1:8000). 2_서버실행.cmd 를 더블클릭하면 실행된다.
# 서버는 .env를 자동으로 읽지 않으므로, backend\.env 가 있으면 uvicorn --env-file 로 넘긴다(Gemini 키·모델).
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root
$DbSha = 'e8bd5c5142af936e819e71036a7919fa0c847a707dceec94d9b5e6a4a219a6fc'

if (-not (Test-Path '.venv\Scripts\python.exe')) { throw '먼저 1_설치.cmd 를 실행해 주세요.' }
$db = Join-Path $Root 'data\share\busanfit_v3.sqlite3'
if (-not (Test-Path $db)) { throw "DB 파일이 없습니다: $db" }
if ((Get-FileHash -LiteralPath $db -Algorithm SHA256).Hash.ToLowerInvariant() -ne $DbSha) { throw 'DB 파일 SHA-256 불일치. 압축을 다시 풀어 주세요.' }
$env:BUSANFIT_DB_PATH = $db

$args2 = @('-m', 'uvicorn', 'app.main:app', '--app-dir', 'backend', '--host', '127.0.0.1', '--port', '8000', '--no-access-log')
if (Test-Path 'backend\.env') {
    $args2 += @('--env-file', 'backend\.env')
    Write-Host 'Gemini 설정 파일(backend\.env)을 사용합니다.'
} else {
    Write-Host 'backend\.env 가 없어 Gemini 없이 규칙 파서로 동작합니다.'
}
Write-Host '"Application startup complete." 가 보이면 준비된 것입니다. 이 창은 닫지 마세요(Ctrl+C로 종료).'
& '.venv\Scripts\python.exe' @args2
