@echo off

setlocal & cd /d %~dp0

REM :::::::::::::::::::::::::
REM START
REM :::::::::::::::::::::::::
 
REM kill all python tasks
powershell -Command "Get-Process python* | Stop-Process -Force"

REM flash connected arduino board, place REM in front if you don't want to
powershell.exe -ExecutionPolicy Bypass -File .\flash_firmata_express.ps1

REM start arduino to scratch3 interface services
start /min "" powershell.exe -WindowStyle Hidden -ExecutionPolicy Bypass -File .\run_scratch3_arduino_interface.ps1

REM run scratch3 in default browser
powershell.exe -ExecutionPolicy Bypass -File .\run_scratch3_with_arduino_support.ps1
