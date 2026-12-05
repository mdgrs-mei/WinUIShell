$script:clientNetVersion = 'net8.0'
$script:serverNetVersion = 'net10.0'
$script:supportedServerRids = @(
    'win-x64'
    'win-arm64'
)
$script:moduleRootPath = "$PSScriptRoot/../"

function GetRid() {
    [System.Runtime.InteropServices.RuntimeInformation]::RuntimeIdentifier
}

function GetServerModuleName() {
    $rid = GetRid
    "WinUIShell.Server.$rid"
}

function GetServerExePath($ModuleRoot) {
    $serverModulePath = GetServerModuleName
    if (-not [string]::IsNullOrEmpty($ModuleRoot)) {
        $serverModulePath = "$ModuleRoot/$serverModulePath"
    }

    $winUIShellVersion = GetWinUIShellVersion

    $serverModule = Get-Module $serverModulePath -ListAvailable | Where-Object {
        $_.Version -eq $winUIShellVersion
    }
    if ($null -eq $serverModule) {
        Write-Warning "Server [$serverModulePath] Version [$winUIShellVersion] not installed."
        return
    }

    "$(Split-Path $serverModule.Path -Parent)/bin/$serverNetVersion/WinUIShell.Server.exe"
}

function WriteErrorIfRidNotSupported() {
    $rid = GetRid
    if ($supportedServerRids -contains $rid) {
        $false
    } else {
        Write-Error "Server runtime id [$rid] is not supported. Supported runtime ids are [$supportedServerRids]."
        $true
    }
}

function GetWinUIShellVersion() {
    $psd1 = Join-Path $script:moduleRootPath 'WinUIShell.psd1'
    $manifest = Import-PowerShellDataFile -Path $psd1
    $manifest.ModuleVersion
}
