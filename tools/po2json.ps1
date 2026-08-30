# 用法: pwsh -File po2json.ps1 <输入.po> <输出.json>
# 极简 GNU gettext .po 解析：msgid/msgstr 键值对（跳过 msgctxt 词条和空翻译），输出 JSON。
param([string]$InFile, [string]$OutFile)

$lines = [IO.File]::ReadAllLines($InFile)
$result = [ordered]@{}
$curId = $null
$curStr = $null
$target = $null

function Unescape([string]$s) {
    $s = $s -replace '\\"', '"' -replace '\\\\', '\' -replace '\\n', "`n" -replace '\\t', "`t"
    return $s
}

foreach ($raw in $lines) {
    $line = $raw.TrimEnd()
    if ($line -match '^msgid "(.*)"$') {
        # 新条目开始：先落盘上一条
        if ($null -ne $curId -and $null -ne $curStr -and $curId -ne "" -and $curStr -ne "") {
            $result[$curId] = $curStr
        }
        $curId = Unescape $Matches[1]
        $curStr = $null
        $target = "id"
    }
    elseif ($line -match '^msgstr "(.*)"$') {
        $curStr = Unescape $Matches[1]
        $target = "str"
    }
    elseif ($line -match '^"(.*)"$' -and $null -ne $target) {
        $chunk = Unescape $Matches[1]
        if ($target -eq "id") { $curId += $chunk }
        else { $curStr += $chunk }
    }
    elseif ($line -match '^msgctxt') {
        # 带 context 的词条整体跳过，但先把上一条挂起的完整词条落盘
        if ($null -ne $curId -and $null -ne $curStr -and $curId -ne "" -and $curStr -ne "") {
            $result[$curId] = $curStr
        }
        $curId = $null; $curStr = $null; $target = $null
    }
    elseif ($line -eq "") {
        # 空行不处理
    }
}
if ($null -ne $curId -and $null -ne $curStr -and $curId -ne "" -and $curStr -ne "") {
    $result[$curId] = $curStr
}

$json = $result | ConvertTo-Json -Depth 3
[IO.File]::WriteAllText($OutFile, $json, [Text.UTF8Encoding]::new($false))
Write-Host "entries=$($result.Count) -> $OutFile"
