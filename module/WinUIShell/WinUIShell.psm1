
param(
    [bool]$IsForegroundRunspace = $true,
    [String]$ServerModuleRoot
)

$privateScripts = @(Get-ChildItem $PSScriptRoot/Private/*.ps1 -Exclude _*)
$publicScripts = @(Get-ChildItem $PSScriptRoot/Public/*.ps1)
foreach ($private:script in ($privateScripts + $publicScripts)) {
    . $script.FullName
}

if (WriteErrorIfRidNotSupported) {
    return
}

$clientDll = "$PSScriptRoot/bin/$($script:clientNetVersion)/WinUIShell.dll"
Import-Module $clientDll

$script:isMainRunspace = $false
if ($IsForegroundRunspace) {
    $script:isMainRunspace = [WinUIShell.Engine]::Get().AcquireMainRunspace()
}

$MyInvocation.MyCommand.ScriptBlock.Module.OnRemove = {
    [WinUIShell.Engine]::Get().TermRunspace()
    if ($script:isMainRunspace) {
        [WinUIShell.Engine]::Get().ReleaseMainRunspace()
    }
}

$serverPath = $null
if ($script:isMainRunspace) {
    $serverPath = GetServerExePath $ServerModuleRoot
    if ($null -eq $serverPath) {
        return
    }
}

$modulePath = $MyInvocation.MyCommand.Path
$useTimerEvent = $IsForegroundRunspace
if ($script:isMainRunspace) {
    [WinUIShell.Engine]::Get().InitMainRunspace($serverPath, $host, $modulePath, $useTimerEvent)
} else {
    [WinUIShell.Engine]::Get().InitSubRunspace($useTimerEvent)
}
