param(
    [Parameter(Mandatory = $true)][string]$SelfPath,
    [Parameter(Mandatory = $true)][string]$OutDir
)
$ErrorActionPreference = 'Stop'
$text = [IO.File]::ReadAllText($SelfPath, [Text.Encoding]::UTF8)
$names = @('plink.exe', 'prompt.ps1', 'k40-powerkey', 'k40-powerkey.service', '99-k40-powerkey.conf', 'server.py', 'k40-ups-policy', 'k40-ups-policy.service', 'Setting-k40hw.js', 'index-D1auxRov.js', 'k40-allinone-install.sh')
foreach ($name in $names) {
    $beginTag = ':::K40-BEGIN ' + $name
    $endTag = ':::K40-END ' + $name
    $start = $text.IndexOf($beginTag)
    if ($start -lt 0) { throw ('missing begin marker: ' + $name) }
    $start = $text.IndexOf("`n", $start)
    if ($start -lt 0) { throw ('bad begin marker: ' + $name) }
    $start += 1
    $end = $text.IndexOf($endTag, $start)
    if ($end -lt 0) { throw ('missing end marker: ' + $name) }
    $b64 = $text.Substring($start, $end - $start).Trim()
    $bytes = [Convert]::FromBase64String($b64)
    $target = Join-Path $OutDir $name
    [IO.File]::WriteAllBytes($target, $bytes)
}
exit 0