# 부산핏 처음 설치 (DEC-031·037). 1_설치.cmd 를 더블클릭하면 실행된다.
# Python 가상환경(.venv)과 백엔드 패키지, 프론트 패키지(node_modules)를 설치하고 DB 파일을 확인한다.
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root
$DbSha = 'e8bd5c5142af936e819e71036a7919fa0c847a707dceec94d9b5e6a4a219a6fc'

function Find-Python {
    foreach ($c in @(@('py', '-3.12'), @('py', '-3.11'), @('python'))) {
        try {
            $v = & $c[0] $c[1..($c.Count - 1)] --version 2>&1
            if ($v -match 'Python 3\.(1[1-3])') { return $c }
        } catch {}
    }
    return $null
}

Write-Host '== 1/4 Python 확인'
$py = Find-Python
if ($py -eq $null) { throw 'Python 3.12(또는 3.11~3.13)을 찾지 못했습니다. https://www.python.org 에서 설치한 뒤 다시 실행해 주세요.' }
& $py[0] $py[1..($py.Count - 1)] --version

Write-Host '== 2/4 백엔드 패키지 설치 (.venv, 처음 한 번, 인터넷 필요)'
if (-not (Test-Path '.venv\Scripts\python.exe')) { & $py[0] $py[1..($py.Count - 1)] -m venv .venv }
& '.venv\Scripts\python.exe' -m pip install --disable-pip-version-check -q -r backend\requirements-lock.txt
if ($LASTEXITCODE -ne 0) { throw '백엔드 패키지 설치에 실패했습니다. 인터넷 연결을 확인해 주세요.' }

Write-Host '== 3/4 프론트 패키지 설치 (node_modules, 처음 한 번, 인터넷 필요)'
try { $nv = & node --version } catch { throw 'Node.js(24 권장)를 찾지 못했습니다. https://nodejs.org 에서 설치한 뒤 다시 실행해 주세요.' }
Write-Host "Node.js $nv"
& npm.cmd --prefix frontend ci --no-audit --no-fund
if ($LASTEXITCODE -ne 0) { throw '프론트 패키지 설치에 실패했습니다. 인터넷 연결을 확인해 주세요.' }

Write-Host '== 4/4 DB 파일 확인'
$db = Join-Path $Root 'data\share\busanfit_v3.sqlite3'
if (-not (Test-Path $db)) { throw "DB 파일이 없습니다: $db" }
$actual = (Get-FileHash -LiteralPath $db -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actual -ne $DbSha) { throw 'DB 파일이 손상됐거나 다른 버전입니다(SHA-256 불일치). 압축을 다시 풀어 주세요.' }
Write-Host 'DB v3 확인 완료 (4개 권역 630곳)'

Write-Host ''
Write-Host '설치가 끝났습니다. 이제 2_서버실행.cmd 를 실행하고, 그 창을 켜 둔 채 3_화면실행.cmd 를 실행하세요.'
