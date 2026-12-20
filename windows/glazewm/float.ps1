param([Parameter(Mandatory)][string]$Action)
$ErrorActionPreference = 'Stop'
$window = (glazewm.exe query focused | ConvertFrom-Json).data.focused
if ($window.type -ne 'window') { return }

function Invoke-Window {
    $result = glazewm.exe command --id $window.id @args | ConvertFrom-Json
    if (!$result.success) { throw $result.error }
}

$floating = $window.state.type -eq 'floating'
if ($Action -in 'large', 'half') {
    if ($floating) {
        Invoke-Window set-tiling
        return
    }
    $size = if ($Action -eq 'large') { '90%' } else { '50%' }
    Invoke-Window set-floating
    Invoke-Window size --width $size --height $size
    Invoke-Window position --centered
} elseif ($Action -eq 'pip') {
    $spaces = (glazewm.exe query workspaces | ConvertFrom-Json).data.workspaces
    $space = $spaces | Where-Object hasFocus
    Invoke-Window set-floating --shown-on-top
    Invoke-Window size --width 20% --height 20%
    $width = (glazewm.exe query windows | ConvertFrom-Json).data.windows |
        Where-Object id -eq $window.id | Select-Object -ExpandProperty width
    Invoke-Window position --x-pos ($space.x + $space.width - $width) --y-pos $space.y
} elseif ($floating) {
    $rect = $window.floatingPlacement
    switch ($Action) {
        left  { Invoke-Window position --x-pos ($rect.left - 20) }
        right { Invoke-Window position --x-pos ($rect.left + 20) }
        up    { Invoke-Window position --y-pos ($rect.top - 20) }
        down  { Invoke-Window position --y-pos ($rect.top + 20) }
    }
}
