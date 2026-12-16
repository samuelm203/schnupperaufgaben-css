@echo off
rem Startet PDFs_erstellen.ps1 per Doppelklick (umgeht die PowerShell-Script-Sperre nur fuer diesen Aufruf)
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0PDFs_erstellen.ps1"
echo.
pause
