@echo off
chcp 65001 >nul
title Tarah va Barnameh Nevis - Mahdi Dehghani 09306842424
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "& ([scriptblock]::Create((Get-Content -Raw -Encoding UTF8 '%~dp0installer.ps1')))"
