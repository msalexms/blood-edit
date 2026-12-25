# End-to-end check: builds edit.exe, drives it with key bytes on stdin and compares the
# saved files byte for byte.   powershell -ExecutionPolicy Bypass -File e2e.ps1
# -Blood is the command that runs the compiler; -NoBuild uses the edit.exe already there.
param([string]$Blood = 'blood', [switch]$NoBuild)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not $NoBuild) {
    & $Blood build edit.main -o edit.exe
    if ($LASTEXITCODE -ne 0) { throw 'build failed' }
}
$exe = Join-Path $PSScriptRoot 'edit.exe'
$dir = Join-Path $env:TEMP ("blood-edit-e2e-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $dir | Out-Null
$utf8 = New-Object Text.UTF8Encoding($false)
$script:failed = 0

function Invoke-Edit([string]$path, [byte[]]$keys, [string]$line = '') {
    $info = New-Object Diagnostics.ProcessStartInfo
    $info.FileName = $exe
    $info.Arguments = $line + '"' + $path + '"'
    $info.UseShellExecute = $false
    $info.RedirectStandardInput = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $info.StandardOutputEncoding = $utf8
    $p = [Diagnostics.Process]::Start($info)
    $out = $p.StandardOutput.ReadToEndAsync()
    $err = $p.StandardError.ReadToEndAsync()
    try {
        $p.StandardInput.BaseStream.Write($keys, 0, $keys.Length)
        $p.StandardInput.Close()
    } catch [IO.IOException] { }  # the editor may exit before reading everything
    if (-not $p.WaitForExit(60000)) { $p.Kill(); throw "edit.exe hung on $path" }
    @{ Code = $p.ExitCode; Out = $out.Result; Err = $err.Result.Trim() }
}

function Confirm-Case([string]$name, [bool]$ok, [string]$detail = '') {
    if ($ok) { "ok   $name" } else { "FAIL $name $detail"; $script:failed++ }
}

# Key text with \e for ESC and ^X for Ctrl+X.
function ConvertTo-Keys([string]$s) {
    $s = $s.Replace('\e', [string][char]27).Replace('\r', "`r").Replace('\n', "`n")
    $s = [regex]::Replace($s, '\^([A-Z])', { param($m) [string][char]([int][char]$m.Groups[1].Value - 64) })
    , $utf8.GetBytes($s)
}

function Test-Edit([string]$name, $before, [string]$keys, $after, [int]$code = 0, [string]$ext = '.txt') {
    $path = Join-Path $dir (($name -replace '\W', '-') + $ext)
    if ($null -ne $before) { [IO.File]::WriteAllBytes($path, $before) }
    $r = Invoke-Edit $path (ConvertTo-Keys $keys)
    $got = if (Test-Path $path) { [IO.File]::ReadAllBytes($path) } else { $null }
    $same = [Convert]::ToBase64String([byte[]]@($got)) -eq [Convert]::ToBase64String([byte[]]@($after))
    Confirm-Case $name ($same -and $r.Code -eq $code) "(exit $($r.Code); got '$(if ($got) { $utf8.GetString($got) })'; $($r.Err))"
    $script:last = $r
}

try {
    Test-Edit 'type and save CRLF' $utf8.GetBytes("one`r`ntwo`r`n") 'zero\r^S^Q' $utf8.GetBytes("zero`r`none`r`ntwo`r`n")
    Test-Edit 'JSON is laid out' $utf8.GetBytes('{"a":[1.0]}') '\e[15~^S^Q' $utf8.GetBytes("{`n  `"a`": [`n    1.0`n  ]`n}") 0 '.json'
    Test-Edit 'LF stays LF' $utf8.GetBytes("a`nb`n") '\e[F!^S^Q' $utf8.GetBytes("a!`nb`n")
    Test-Edit 'new file, UTF-8' $null "h$([char]0xF1) $([char]0x6F22)^S^Q" $utf8.GetBytes("h$([char]0xF1) $([char]0x6F22)")
    Test-Edit 'bracketed paste' $utf8.GetBytes('') '\e[200~x\r\ny\e[201~^S^Q' $utf8.GetBytes("x`ny")
    Test-Edit 'find, replace all, goto, duplicate' $utf8.GetBytes("aa`nbb aa`n") '^Haa\rcc\ra^G2\r^D^S^Q' $utf8.GetBytes("cc`nbb cc`nbb cc`n")
    Test-Edit 'quit refuses once, then discards' $utf8.GetBytes('keep') 'x^Q^Q' $utf8.GetBytes('keep')
    Test-Edit 'end of input discards' $utf8.GetBytes('keep') 'x' $utf8.GetBytes('keep') 2
    $lined = Join-Path $dir 'lined.txt'
    [IO.File]::WriteAllText($lined, "a`nb`nc`n")
    $r = Invoke-Edit $lined (ConvertTo-Keys '!^S^Q') '+3 '
    Confirm-Case 'opens on a line' ([IO.File]::ReadAllText($lined) -eq "a`nb`n!c`n" -and $r.Code -eq 0) $r.Err
    [IO.File]::WriteAllText($lined, "a  `nb`t")
    $r = Invoke-Edit $lined (ConvertTo-Keys 'x^S^Q') '--trim --final-newline --wrap '
    Confirm-Case 'saving tidies the text' ([IO.File]::ReadAllText($lined) -eq "xa`nb`n" -and $r.Code -eq 0) $r.Err

    $left = Join-Path $dir 'left.txt'; $places = Join-Path $dir 'places.txt'
    [IO.File]::WriteAllText($left, "a`nb`nc`n")
    $null = Invoke-Edit $left (ConvertTo-Keys '\e[B\e[B^Q') "--positions=`"$places`" "
    $null = Invoke-Edit $left (ConvertTo-Keys 'x^S^Q') "--positions=`"$places`" "
    Confirm-Case 'a file opens where it was left' ([IO.File]::ReadAllText($left) -eq "a`nb`nxc`n")
    $r = Invoke-Edit $lined (ConvertTo-Keys '\e[B^Q') '--bar --origin="This PC" --origin-color=102030 '
    Confirm-Case 'the quiet bar' ($r.Code -eq 0 -and $r.Out.Contains('38;2;16;32;48') -and $r.Out.Contains('This PC') -and $r.Out.Contains('Ln 2, Col 1') -and -not $r.Out.Contains('^S')) $r.Err
    $r = Invoke-Edit $lined (ConvertTo-Keys '^Q') '--nothing '
    Confirm-Case 'an unknown option is refused' ($r.Code -eq 1 -and $r.Err -match 'usage') $r.Err
    Test-Edit 'mouse and bookmarks' $utf8.GetBytes("a`nb`nc`n") '\e[<0;5;3M\e[1;5Q\e[<0;5;1M\eOQ!^S^Q' $utf8.GetBytes("a`nb`n!c`n")
    $bad = [byte[]](0x61, 0xFF, 0x0A)
    Test-Edit 'invalid UTF-8 refused' $bad 'x^S^Q' $bad 1
    $big = New-Object byte[] (10MB + 1)
    Test-Edit 'over 10 MB is edited where it is' $big 'x^S^Q' ($big + [byte]0x78) 0
    $log = [Text.StringBuilder]::new()
    for ($i = 0; $i -lt 200000; $i++) { [void]$log.Append("line $i some padding to make the file big enough to need a window`n") }
    $log = $utf8.GetBytes($log.ToString())
    Test-Edit 'a big file is filtered and left alone' $log '^Lline 777 some | line 150123 some\r' $log
    Confirm-Case 'the filter reads the whole file' ($script:last.Out.Contains('    778  line 777 some') -and $script:last.Out.Contains(' 150124  line 150123 some'))

    $nasty = [byte[]](0x61, 0x1B, 0x5D, 0x30, 0x3B, 0x50, 0x57, 0x4E, 0x07, 0x62, 0x0A)
    Test-Edit 'escapes in a file stay inert' $nasty '^Q' $nasty
    Confirm-Case 'no raw escape on screen' (-not $script:last.Out.Contains("$([char]27)]") -and -not $script:last.Out.Contains([string][char]7) -and $script:last.Out.Contains('PWN'))

    Confirm-Case 'plain text is not coloured' (-not ($script:last.Out -match "$([char]27)\[(3[0-79]|9[0-7])m"))

    $e = [string][char]27
    Test-Edit 'code is coloured and saved unchanged' $utf8.GetBytes("fn a() {`n    `"s`" // c`n}`n") '^S^Q' $utf8.GetBytes("fn a() {`n    `"s`" // c`n}`n") 0 '.rs'
    $out = $script:last.Out
    Confirm-Case 'keyword, string and comment colours' ($out.Contains("$e[35mfn$e[39m") -and $out.Contains("$e[32m`"s`"$e[39m") -and $out.Contains("$e[90m// c$e[39m"))
    Test-Edit 'typing a comment opener recolours below' $utf8.GetBytes("`nfn a() {}`n") '/*^S' $utf8.GetBytes("/*`nfn a() {}`n") 0 '.rs'
    Confirm-Case 'line below turns into comment' ($script:last.Out.Contains("$e[90mfn a() {}$e[39m"))
    Test-Edit 'Blood files are coloured' $utf8.GetBytes("pub fn a() {}`n") '^Q' $utf8.GetBytes("pub fn a() {}`n") 0 '.blood'
    Confirm-Case 'Blood keywords' ($script:last.Out.Contains("$e[35mpub$e[39m"))

    $code = [byte[]](0x2F, 0x2F, 0x20, 0x1B, 0x5D, 0x30, 0x3B, 0x50, 0x57, 0x4E, 0x07, 0x0A, 0x22, 0x1B, 0x5B, 0x32, 0x4A, 0x22, 0x0A)
    Test-Edit 'escapes in coloured code stay inert' $code '^Q' $code 0 '.rs'
    $out = $script:last.Out
    Confirm-Case 'no raw escape in coloured code' (-not $out.Contains("$e]") -and -not $out.Contains("$e[2J") -and -not $out.Contains([string][char]7) -and $out.Contains('PWN'))

    # Two editors on a file: one is typed in, without saving, and the other shows it. A pipe is
    # only read when something comes, so the view gets an arrow key each time.
    $twin = Join-Path $dir 'twin.txt'
    $shared = Join-Path $dir 'shared.mirror'
    [IO.File]::WriteAllText($twin, "one`ntwo`n")
    $pair = foreach ($option in 'mirror', 'view') {
        $info = New-Object Diagnostics.ProcessStartInfo -Property @{ FileName = $exe; Arguments = "--$option=`"$shared`" `"$twin`""; UseShellExecute = $false; RedirectStandardInput = $true; RedirectStandardOutput = $true; StandardOutputEncoding = $utf8 }
        [Diagnostics.Process]::Start($info)
    }
    $shown = $pair[1].StandardOutput.ReadToEndAsync(); [void]$pair[0].StandardOutput.ReadToEndAsync()
    Start-Sleep -Milliseconds 800
    $pair[0].StandardInput.Write('unsaved '); $pair[0].StandardInput.Flush()
    Start-Sleep -Milliseconds 800
    $pair[1].StandardInput.Write("$([char]27)[A"); $pair[1].StandardInput.Flush()
    Start-Sleep -Milliseconds 400
    $open = -not $pair[1].HasExited
    $pair[0].StandardInput.Write([string][char]17 + [char]17); $pair[0].StandardInput.Flush()
    $ended = $pair[0].WaitForExit(5000)
    $pair[1].StandardInput.Write("$([char]27)[A"); $pair[1].StandardInput.Flush()
    $ended = $ended -and $pair[1].WaitForExit(5000)
    $pair | Where-Object { -not $_.HasExited } | ForEach-Object { $_.Kill() }
    Confirm-Case 'a view shows what is not saved and closes with its editor' ($open -and $ended -and $shown.Result.Contains('unsaved one') -and [IO.File]::ReadAllText($twin) -eq "one`ntwo`n" -and -not (Test-Path $shared)) "($open $ended)"

    $ro = Join-Path $dir 'ro.txt'
    [IO.File]::WriteAllText($ro, 'locked')
    Set-ItemProperty $ro IsReadOnly $true
    $r = Invoke-Edit $ro (ConvertTo-Keys 'x^S')
    Confirm-Case 'read-only file is not replaced' ([IO.File]::ReadAllText($ro) -eq 'locked' -and $r.Out.Contains('cannot save') -and $r.Code -eq 2)
    Set-ItemProperty $ro IsReadOnly $false

    $leftovers = @(Get-ChildItem $dir -File | Where-Object { $_.Extension -notin '.txt', '.rs', '.blood', '.json' })
    Confirm-Case 'no temporary files left' ($leftovers.Count -eq 0) ($leftovers.Name -join ' ')
} finally {
    Remove-Item -Recurse -Force $dir
}
if ($script:failed) { "e2e: $script:failed failed"; exit 1 }
'e2e: all passed'
