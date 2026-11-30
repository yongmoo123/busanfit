# 부산핏 화면 실행 (http://127.0.0.1:5173). 3_화면실행.cmd 를 더블클릭하면 실행된다.
# 지도 키는 frontend\.env 의 VITE_KAKAO_JS_KEY 를 Vite가 스스로 읽는다. 없으면 지도만 보이지 않는다.
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

if (-not (Test-Path 'frontend\node_modules')) { throw '먼저 1_설치.cmd 를 실행해 주세요.' }
if (-not (Test-Path 'frontend\.env')) { Write-Host 'frontend\.env 가 없어 지도는 표시되지 않습니다(타임라인·코스는 동작).' }
Write-Host '잠시 후 브라우저에서 http://127.0.0.1:5173 이 열립니다. 이 창은 닫지 마세요(Ctrl+C로 종료).'
Start-Job -ScriptBlock { Start-Sleep -Seconds 5; Start-Process 'http://127.0.0.1:5173' } | Out-Null
& npm.cmd --prefix frontend run dev -- --host 127.0.0.1 --port 5173
