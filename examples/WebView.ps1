using namespace WinUIShell
using namespace WinUIShell.Microsoft.UI.Xaml
using namespace WinUIShell.Microsoft.UI.Xaml.Controls

if (-not (Get-Module WinUIShell)) {
    Import-Module WinUIShell
}

$defaultAddress = 'https://learn.microsoft.com/en-us/'

$resources = [Application]::Current.Resources
$win = [Window]::new()
$win.Title = 'WebView'

$backButton = [Button]::new()
$backButton.Content = [SymbolIcon]::new('Back')
$backButton.IsEnabled = $false
[Grid]::SetRow($backButton, 0)
[Grid]::SetColumn($backButton, 0)

$addressBar = [TextBox]::new()
$addressBar.Text = $defaultAddress
[Grid]::SetRow($addressBar, 0)
[Grid]::SetColumn($addressBar, 1)

$goButton = [Button]::new()
$goButton.Content = 'Go'
$goButton.Style = $resources['AccentButtonStyle']
[Grid]::SetRow($goButton, 0)
[Grid]::SetColumn($goButton, 2)

$webView = [WebView2]::new()
$webView.Source = $defaultAddress
[Grid]::SetRow($webView, 1)
[Grid]::SetColumnSpan($webView, 3)

$webView.AddNavigationStarting({
        param ($argumentList, $s, $navigationStartingEventArgs)
        $addressBar.Text = $navigationStartingEventArgs.Uri
    })

$webView.AddNavigationCompleted({
        $backButton.IsEnabled = $webView.CanGoBack
    })

$backButton.AddClick({
        $webView.GoBack()
    })

$goButton.AddClick({
        $webView.Source = $addressBar.Text
    })

$row0 = [RowDefinition]::new()
$row0.Height = [GridLength]::Auto
$row1 = [RowDefinition]::new()
$row1.Height = [GridLength]::new(1, 'Star')
$col0 = [ColumnDefinition]::new()
$col0.Width = [GridLength]::Auto
$col1 = [ColumnDefinition]::new()
$col1.Width = [GridLength]::new(1, 'Star')
$col2 = [ColumnDefinition]::new()
$col2.Width = [GridLength]::Auto

$grid = [Grid]::new()
$grid.Margin = 4
$grid.RowSpacing = 16
$grid.ColumnSpacing = 4
$grid.RowDefinitions.Add($row0)
$grid.RowDefinitions.Add($row1)
$grid.ColumnDefinitions.Add($col0)
$grid.ColumnDefinitions.Add($col1)
$grid.ColumnDefinitions.Add($col2)
$grid.Children.Add($backButton)
$grid.Children.Add($addressBar)
$grid.Children.Add($goButton)
$grid.Children.Add($webView)

$win.Content = $grid
$win.Activate()
$win.WaitForClosed()
