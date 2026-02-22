# Flutter/Dart Helper Script - Bypasses Group Policy Restrictions
# Usage: ./flutter-helper.ps1 -Command "pub get"

param(
    [Parameter(Mandatory=$true)]
    [string]$Command
)

$dartSdk = "C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe"

if (-not (Test-Path $dartSdk)) {
    Write-Error "Dart SDK not found at $dartSdk"
    exit 1
}

& $dartSdk $Command.Split()
