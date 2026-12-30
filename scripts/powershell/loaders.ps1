# Read from hosts.yml directly so the prompt never has to start a process.
function Invoke-Starship-PreCommand {
    $env:PROMPT_GH_USER = $null
    if ($PWD.Provider.Name -ne 'FileSystem') { return }
    $dir = $PWD.ProviderPath
    while ($dir -and -not (Test-Path -LiteralPath (Join-Path $dir '.git'))) { $dir = Split-Path $dir -Parent }
    if (-not $dir) { return }

    $configDir = if ($env:GH_CONFIG_DIR) { $env:GH_CONFIG_DIR }
        elseif ($env:XDG_CONFIG_HOME) { Join-Path $env:XDG_CONFIG_HOME 'gh' }
        elseif ($IsWindows) { Join-Path $env:APPDATA 'GitHub CLI' }
        else { Join-Path $HOME '.config/gh' }
    $hostsFile = Join-Path $configDir 'hosts.yml'
    if (-not (Test-Path -LiteralPath $hostsFile)) { return }

    $inGitHub = $false
    foreach ($line in [IO.File]::ReadLines($hostsFile)) {
        if ($line -match '^\S') { $inGitHub = $line -eq 'github.com:' }
        elseif ($inGitHub -and $line -match '^ {4}user: (\S+)') { $env:PROMPT_GH_USER = $Matches[1]; return }
    }
}

Invoke-Expression (&starship init powershell)
