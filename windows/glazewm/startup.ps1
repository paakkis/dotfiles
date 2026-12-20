# Use managed windows, since Discord, Steam and Spotify may start in the tray.
$state = glazewm.exe query windows | ConvertFrom-Json
if (!$state.success) { throw 'Could not query GlazeWM windows.' }
$windows = $state.data.windows

function Open-App([string[]]$Names, [scriptblock]$Launch) {
    $existing = @($windows | Where-Object { $_.processName -in $Names })
    if (!$existing.Count) {
        & $Launch
    } elseif (!($existing | Where-Object { $_.state.type -ne 'minimized' })) {
        glazewm.exe command --id $existing[0].id set-tiling
    }
}

Open-App 'zen' { Start-Process "$env:ProgramFiles\Zen Browser\zen.exe" }
Open-App 'WindowsTerminal' {
    # Use a non-elevated Terminal profile to avoid the WSL profile's UAC prompt.
    # The explicit command replaces cmd.exe and starts Ubuntu in its home.
    Start-Process wt.exe '-w new --focus new-tab -p "{0caa0dad-35be-5f56-a8ff-afceeeaa6101}" --title Ubuntu wsl.exe -d Ubuntu --cd ~'
}
Open-App 'Discord' { Start-Process "$env:LOCALAPPDATA\Discord\Discord.exe" '--processStart Discord.exe' }
Open-App 'ts3client_win64','TeamSpeak' {
    Start-Process "$env:ProgramFiles\TeamSpeak 3 Client\ts3client_win64.exe"
}
Open-App 'steam','steamwebhelper' { Start-Process 'steam://open/main' }
Open-App 'Spotify' { Start-Process explorer.exe 'shell:AppsFolder\SpotifyAB.SpotifyMusic_zpdnekdrzrea0!Spotify' }
