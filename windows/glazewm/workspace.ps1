param([Parameter(Mandatory)][string]$Target)
$ErrorActionPreference = 'Stop'
$monitors = (glazewm.exe query monitors | ConvertFrom-Json).data.monitors
$current = $monitors | Where-Object hasFocus
if (!$current) { return }

if ($Target -in 'new', 'send') {
    $name = 1..10 | Where-Object { "$_" -notin $monitors.children.name } | Select-Object -First 1
} else {
    $index = [array]::IndexOf($monitors, $current)
    $dest = switch ($Target) {
        'prev' { $monitors[$index - 1] }
        'next' { $monitors[($index + 1) % $monitors.Count] }
        default { $monitors[[int]$Target - 1] }
    }
    if (!$dest -or $dest.id -eq $current.id) { return }
    $name = ($dest.children | Where-Object isDisplayed).name
}
if (!$name) { return }
if ($Target -ne 'new') {
    $result = glazewm.exe command move --workspace $name | ConvertFrom-Json
    if (!$result.success) { return }
}
glazewm.exe command focus --workspace $name
