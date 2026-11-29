# 제출용 docx를 교수님 템플릿 서식(표지·표 머리글)에 맞춘다. format-tables.ps1 다음에 실행 (Windows + Word)
# 사용: powershell -ExecutionPolicy Bypass -File docs/templates/format-template.ps1 build/01_...docx [...]
param([Parameter(Mandatory = $true, ValueFromRemainingArguments = $true)][string[]]$Paths)
$NAVY = 7949855      # RGB(31,78,121) #1F4E79
$BLUE = 12419407     # RGB(79,129,189) #4F81BD
$GRAY = 6710886      # #666666
$LIGHT = 16247513    # RGB(217,234,247) #D9EAF7
$WHITE = 16777215
$word = New-Object -ComObject Word.Application
$word.Visible = $false
try {
    foreach ($p in $Paths) {
        $full = (Resolve-Path $p).Path
        $doc = $word.Documents.Open($full)
        # 표지 제목 3줄
        $specs = @(@(24, $true, $NAVY, 90), @(15, $false, $BLUE, 0), @(10, $false, $GRAY, 22))
        for ($i = 1; $i -le 3; $i++) {
            $para = $doc.Paragraphs.Item($i)
            $s = $specs[$i - 1]
            $para.Alignment = 1
            $para.Range.Font.Size = $s[0]; $para.Range.Font.Bold = [int]$s[1]; $para.Range.Font.Color = $s[2]
            $para.SpaceBefore = $s[3]; $para.SpaceAfter = 4
        }
        # 표지 표: 첫 칸 하늘색, 굵게 하지 않음, 머리글 반복 없음
        $cover = $doc.Tables.Item(1)
        $cover.Rows.Item(1).HeadingFormat = $false
        foreach ($row in $cover.Rows) {
            $row.Range.Font.Bold = $false; $row.Range.Font.Size = 10; $row.Range.Font.Color = -16777216
            $row.Cells.Item(1).Shading.BackgroundPatternColor = $LIGHT
            try { $row.Cells.Item(2).Shading.BackgroundPatternColor = -16777216 } catch {}
        }
        # 표지 다음 '문서 관리'는 새 쪽에서 시작
        foreach ($para in $doc.Paragraphs) {
            if ($para.Range.Text.Trim() -eq '문서 관리') { $para.PageBreakBefore = $true; break }
        }
        # 나머지 표: 남색 머리글·흰 글씨, 본문 9pt
        # 단, 유스케이스 명세처럼 '항목 | 내용' 표는 원본처럼 왼쪽 칸 하늘색·머리글 없음
        for ($k = 2; $k -le $doc.Tables.Count; $k++) {
            $t = $doc.Tables.Item($k)
            $t.Range.Font.Size = 9
            $first = $t.Cell(1, 1).Range.Text.Trim([char]7, [char]13, ' ')
            if ($first -eq 'Use Case ID') {
                $t.Rows.Item(1).HeadingFormat = $false
                $t.AllowAutoFit = $false
                # 모든 유스케이스 표를 같은 너비·같은 칸 크기로(쪽 너비, 20:80)
                $ups = $doc.Sections.Item(1).PageSetup
                $uw = $ups.PageWidth - $ups.LeftMargin - $ups.RightMargin
                $t.PreferredWidthType = 3; $t.PreferredWidth = $uw
                foreach ($row in $t.Rows) {
                    $row.Range.Font.Color = -16777216
                    $row.Cells.Item(1).Range.Font.Bold = $false
                    $row.Cells.Item(1).Shading.BackgroundPatternColor = $LIGHT
                    try { $row.Cells.Item(2).Shading.BackgroundPatternColor = -16777216 } catch {}
                    $row.Cells.Item(1).Width = [Math]::Round($uw * 0.2, 1)
                    try { $row.Cells.Item(2).Width = [Math]::Round($uw * 0.8, 1) } catch {}
                }
                continue
            }
            $h = $t.Rows.Item(1)
            $h.Shading.BackgroundPatternColor = $NAVY
            $h.Range.Font.Color = $WHITE
            $h.Range.Font.Bold = $true
            # 칸 너비 지정(%): 설명이 긴 칸을 넓혀 표 길이를 줄인다
            $heads = @(); foreach ($c in $h.Cells) { $heads += $c.Range.Text.Trim([char]7, [char]13, ' ') }
            $plan = $null
            if ($heads.Count -eq 9 -and $heads[0] -eq 'TC ID') { $plan = @(7, 7, 9, 8, 10, 13, 27, 7, 12) }
            elseif ($heads.Count -eq 7 -and $heads[0] -eq 'AC ID') { $plan = @(7, 15, 9, 12, 8, 7, 42) }
            elseif ($heads.Count -eq 6 -and $heads[0] -eq 'NFR ID') { $plan = @(8, 10, 15, 13, 34, 20) }
            if ($plan -ne $null) {
                $t.AllowAutoFit = $false
                $t.PreferredWidthType = 2; $t.PreferredWidth = 100
                foreach ($row in $t.Rows) {
                    for ($ci = 1; $ci -le $row.Cells.Count -and $ci -le $plan.Count; $ci++) {
                        $row.Cells.Item($ci).PreferredWidthType = 2
                        $row.Cells.Item($ci).PreferredWidth = $plan[$ci - 1]
                    }
                }
            }
        }
        # 쪽을 넘는 그림은 쪽 안에 맞게 줄인다(예: SDD 그림 AD-01 활동 다이어그램)
        $ps = $doc.Sections.Item(1).PageSetup
        $maxW = $ps.PageWidth - $ps.LeftMargin - $ps.RightMargin
        $maxH0 = $ps.PageHeight - $ps.TopMargin - $ps.BottomMargin - 150   # 제목·그림 설명 줄이 같은 쪽에 들어가게
        foreach ($sh in $doc.InlineShapes) {
            $sh.LockAspectRatio = -1
            if ($sh.Width -gt $maxW) { $sh.Width = $maxW }
            if ($sh.Height -gt $maxH0) { $sh.Height = $maxH0 }
        }
        # 가로로 긴 그림(SDD 4-1(c)·4-2(b))은 그 쪽만 가로 방향으로
        $wide = @('그림 4-1(c)', '그림 4-2(b)')
        foreach ($prefix in $wide) {
            $cap = $null
            foreach ($para in $doc.Paragraphs) { if ($para.Range.Text.Trim().StartsWith($prefix)) { $cap = $para; break } }
            if ($cap -eq $null) { continue }
            $img = $cap.Previous()
            while ($img -ne $null -and $img.Range.InlineShapes.Count -eq 0) { $img = $img.Previous() }
            if ($img -eq $null) { continue }
            $r = $img.Range; $r.Collapse(1); $r.InsertBreak(2)
            $r2 = $cap.Range; $r2.Collapse(0); $r2.InsertBreak(2)
            $sec = $img.Range.Sections.Item(1)
            $next = $doc.Sections.Item($sec.Index + 1)
            $next.PageSetup.Orientation = 0
            $sec.PageSetup.Orientation = 1
            $usable = $sec.PageSetup.PageWidth - $sec.PageSetup.LeftMargin - $sec.PageSetup.RightMargin
            $maxH = $sec.PageSetup.PageHeight - $sec.PageSetup.TopMargin - $sec.PageSetup.BottomMargin - 90
            $shape = $img.Range.InlineShapes.Item(1)
            $shape.LockAspectRatio = -1
            $shape.Width = $usable
            if ($shape.Height -gt $maxH) { $shape.Height = $maxH }
        }
        $doc.Save()
        $doc.Close()
        Write-Output "template: $full"
    }
} finally { $word.Quit() }
