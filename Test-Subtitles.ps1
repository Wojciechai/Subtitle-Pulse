$rows = @(& "$PSScriptRoot/Measure-Subtitles.ps1")
if ($rows.Count -ne 2 -or $rows[0].Issues -ne 'Overlap, Too fast' -or $rows[1].Issues -ne 'Invalid duration') { throw 'Regression' }
'OK'
