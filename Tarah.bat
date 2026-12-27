@echo off
title Tarah va Barnameh Nevis - Mahdi Dehghani 09306842424
cd /d "%~dp0"
start "" powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Tarah-GUI.ps1"
