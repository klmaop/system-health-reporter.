$projectFolder = Join-Path $HOME "Documents\SystemHealthReporter"

$computer = Get-CimInstance Win32_ComputerSystem
$operatingSystem = Get-CimInstance Win32_OperatingSystem
$processor = Get-CimInstance Win32_Processor

$disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
    ForEach-Object {
        [PSCustomObject]@{
            Drive       = $_.DeviceID
            VolumeLabel = $_.VolumeName
            TotalGB     = [math]::Round($_.Size / 1GB, 2)
            FreeGB      = [math]::Round($_.FreeSpace / 1GB, 2)
        }
    }

$networkAdapters = Get-NetAdapter |
    Select-Object Name, InterfaceDescription, Status, LinkSpeed

$recentErrors = Get-WinEvent -FilterHashtable @{
    LogName   = "System"
    Level     = 2
    StartTime = (Get-Date).AddDays(-7)
} -MaxEvents 10 -ErrorAction SilentlyContinue |
    Select-Object TimeCreated, ProviderName, Id, Message

$report = [PSCustomObject]@{
    ComputerName       = $computer.Name
    Manufacturer       = $computer.Manufacturer
    Model              = $computer.Model
    Windows            = $operatingSystem.Caption
    LastBoot           = $operatingSystem.LastBootUpTime
    CPU                = $processor.Name
    MemoryGB           = [math]::Round($computer.TotalPhysicalMemory / 1GB, 2)
    Disks              = $disks
    NetworkAdapters    = $networkAdapters
    RecentSystemErrors = $recentErrors
}

$jsonPath = Join-Path $projectFolder "system-health-report.json"
$report | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $jsonPath -Encoding UTF8
Write-Host "JSON report saved to $jsonPath"

$templatePath = Join-Path $projectFolder "report-template.html"
$htmlPath = Join-Path $projectFolder "system-health-report.html"

$diskTable = @($report.Disks) |
    Select-Object Drive, VolumeLabel, TotalGB, FreeGB |
    ConvertTo-Html -Fragment

$networkTable = @($report.NetworkAdapters) |
    Select-Object Name, Status, LinkSpeed, InterfaceDescription |
    ConvertTo-Html -Fragment

$errorTable = @($report.RecentSystemErrors) |
    Select-Object TimeCreated, ProviderName, Id, Message |
    ConvertTo-Html -Fragment

$html = Get-Content -LiteralPath $templatePath -Raw

$replacements = @{
    "{{ComputerName}}" = [string]$report.ComputerName
    "{{GeneratedAt}}"  = (Get-Date -Format "yyyy-MM-dd HH:mm")
    "{{Manufacturer}}" = [string]$report.Manufacturer
    "{{Model}}"        = [string]$report.Model
    "{{Windows}}"      = [string]$report.Windows
    "{{CPU}}"          = [string]$report.CPU
    "{{MemoryGB}}"     = [string]$report.MemoryGB
    "{{LastBoot}}"     = [string]$report.LastBoot
    "{{DiskTable}}"    = [string]$diskTable
    "{{NetworkTable}}" = [string]$networkTable
    "{{ErrorTable}}"   = [string]$errorTable
}

foreach ($placeholder in $replacements.Keys) {
    $html = $html.Replace($placeholder, $replacements[$placeholder])
}

Set-Content -LiteralPath $htmlPath -Value $html -Encoding UTF8
Write-Host "HTML report saved to $htmlPath"