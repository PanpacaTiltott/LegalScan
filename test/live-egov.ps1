param(
    [string]$Perl = '',
    [string]$LogPath = ''
)
$ErrorActionPreference = 'Stop'
if (!$Perl) {
    $found = Get-Command perl -ErrorAction SilentlyContinue
    $Perl = if ($found) { $found.Source } else { 'C:\Program Files\Git\usr\bin\perl.exe' }
}
$scriptPath = (Join-Path $PSScriptRoot '../legal-scan/scripts/egov.pl').Replace('\', '/')
$results = [Collections.Generic.List[object]]::new()

function Invoke-Case([string]$Name, [string[]]$ToolArgs, [int]$Expected, [string]$OutPattern, [string]$ErrPattern = '', [bool]$EmptyOutput = $false) {
    $info = [Diagnostics.ProcessStartInfo]::new()
    $info.FileName = $Perl
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $info.StandardOutputEncoding = [Text.Encoding]::UTF8
    $info.StandardErrorEncoding = [Text.Encoding]::UTF8
    $info.ArgumentList.Add($scriptPath)
    foreach ($arg in $ToolArgs) { $info.ArgumentList.Add($arg) }
    $process = [Diagnostics.Process]::Start($info)
    $stdoutTask = $process.StandardOutput.ReadToEndAsync()
    $stderrTask = $process.StandardError.ReadToEndAsync()
    if (!$process.WaitForExit(240000)) { $process.Kill($true); throw "Timeout: $Name" }
    $stdout = $stdoutTask.GetAwaiter().GetResult()
    $stderr = $stderrTask.GetAwaiter().GetResult()
    $passed = $process.ExitCode -eq $Expected -and (!$OutPattern -or $stdout -match $OutPattern) -and (!$ErrPattern -or $stderr -match $ErrPattern) -and (!$EmptyOutput -or $stdout.Length -eq 0)
    if ($Expected -eq 0 -and $stderr) { $passed = $false }
    $record = [pscustomobject]@{name=$Name; args=$ToolArgs; expectedExit=$Expected; exitCode=$process.ExitCode; passed=$passed; stdout=$stdout; stderr=$stderr}
    $results.Add($record)
    Write-Host "$Name : $(if ($passed) {'PASS'} else {'FAIL'}) (exit=$($process.ExitCode))"
    $process.Dispose()
    return $record
}

$law = '415AC0000000057'
$null = Invoke-Case 'current paragraphs' @('art', $law, '2:1', '16:1,2') 0 '第十六条'
$null = Invoke-Case 'branch article' @('art', '359AC0000000086', '27_12') 0 '第二十七条の十二'
$null = Invoke-Case 'missing article' @('art', $law, '99999') 1 '' '99999' $true
$null = Invoke-Case 'missing paragraph' @('art', $law, '2:99999') 1 '' '99999' $true
$null = Invoke-Case 'partly missing paragraphs' @('art', $law, '2:1,99999') 1 '' '99999' $true
$null = Invoke-Case 'failure then success' @('art', $law, '99999', '2:1') 1 '第二条' '99999'
$null = Invoke-Case 'success then failure' @('art', $law, '2:1', '99999') 1 '第二条' '99999'
$history = Invoke-Case 'revision history' @('rev', $law) 0 '(?m)^現行\s'
foreach ($state in @(@('過去', 'past revision'), @('未施行', 'future revision'))) {
    $line = $history.stdout -split "`n" | Where-Object { $_ -match "^$($state[0])\s" } | Select-Object -First 1
    if (!$line) { throw "No revision for $($state[0]); fixture law must be reviewed" }
    $revisionId = ($line.Trim() -split "`t")[-1]
    $null = Invoke-Case $state[1] @('art', $revisionId, '2:1') 0 "$($state[0])の版[\s\S]*版ID $revisionId"
}
$null = Invoke-Case 'law search' @('find', '個人情報の保護に関する法律') 0 $law
$null = Invoke-Case 'text search' @('grep', '359AC0000000086', '情報送信指令通信') 0 '\[第27_12条\]'
if ($LogPath) { $results | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $LogPath -Encoding utf8 }
if ($results.Where({!$_.passed}).Count) { throw 'Live e-Gov tests failed; inspect the saved log.' }
Write-Host "All $($results.Count) live cases passed."
