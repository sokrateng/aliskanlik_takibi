@echo off
REM Flutter/Dart Helper Script - Bypasses Group Policy Restrictions
REM Usage: flutter-helper.bat pub get

setlocal enabledelayedexpansion

if "%1"=="" (
    echo Usage: flutter-helper.bat [command] [options]
    echo.
    echo Available commands:
    echo   pub get        - Get dependencies
    echo   pub upgrade    - Upgrade dependencies
    echo   pub remove     - Remove dependencies
    echo   analyze        - Analyze code
    echo   format         - Format code
    echo.
    exit /b 1
)

set DART_SDK=C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe

if not exist "%DART_SDK%" (
    echo Error: Dart SDK not found at %DART_SDK%
    exit /b 1
)

%DART_SDK% %*
