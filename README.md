# System Health Reporter

A PowerShell tool that collects useful Windows system information and creates JSON and HTML reports.

## What it reports

- Computer name, manufacturer, and model
- Windows version and last boot time
- Processor and installed memory
- Fixed disk space
- Network adapter status and link speed
- Up to 10 critical system events from the last 7 days

## Project files

- `Get-SystemHealthReport.ps1` — collects the information and generates the reports.
- `report-template.html` — HTML layout with placeholders filled by the script.
- `report.css` — styling for the HTML report.
- `.gitignore` — excludes generated reports from Git.

## Requirements

- Windows 10 or Windows 11
- Windows PowerShell 5.1 or later

## Run the report

Open PowerShell in the project folder and run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\Get-SystemHealthReport.ps1
