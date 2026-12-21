param([string]$Path = (Join-Path $PSScriptRoot 'sample.srt'),
      [ValidateRange(1,100)][int]$MaxCps = 17)
$ErrorActionPreference = 'Stop'
$text = (Get-Content -LiteralPath $Path -Raw -Encoding UTF8).Trim()
$lastEnd = 0
foreach ($block in ($text -split '\r?\n[ \t]*\r?\n')) {
    $parts = $block -split '\r?\n',3
    if ($parts.Count -ne 3 -or $parts[1] -notmatch '^(\d{2}:\d{2}:\d{2},\d{3}) --> (\d{2}:\d{2}:\d{2},\d{3})$') {
        throw "Invalid SRT block: $($parts[0])"
    }
    $start = [timespan]::ParseExact($Matches[1], 'hh\:mm\:ss\,fff', $null).TotalMilliseconds
    $end = [timespan]::ParseExact($Matches[2], 'hh\:mm\:ss\,fff', $null).TotalMilliseconds
    $line = ($parts[2] -replace '<[^>]*>','' -replace '\s+',' ').Trim()
    $issues = @()
    $speed = $null
    if ($start -lt $lastEnd) { $issues += 'Overlap' }
    if ($end -le $start) { $issues += 'Invalid duration' }
    else {
        $speed = 1000 * [Globalization.StringInfo]::new($line).LengthInTextElements / ($end - $start)
        if ($speed -gt $MaxCps) { $issues += 'Too fast' }
        $speed = [math]::Round($speed,1)
    }
    if ($issues.Count) {
        [pscustomobject]@{Cue=$parts[0]; CPS=$speed; Issues=$issues -join ', '; Text=$line}
    }
    $lastEnd = [math]::Max([double]$lastEnd,[double]$end)
}
