param (
    [String]$ApiKey
)

$privateScripts = @(Get-ChildItem $PSScriptRoot/../module/WinUIShell/Private/*.ps1 -Exclude _*)
foreach ($private:script in $privateScripts) {
    . $script.FullName
}

Write-Host 'Publishing WinUIShell...'
Publish-PSResource -Path './module/WinUIShell' -ApiKey $ApiKey

foreach ($rid in $script:supportedServerRids) {
    Write-Host "Publishing server $rid..."
    Publish-PSResource -Path "./module/WinUIShell.Server.$rid" -ApiKey $ApiKey
}
