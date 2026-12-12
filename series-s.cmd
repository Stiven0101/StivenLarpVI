@echo off
rem Abre o jogo como Xbox Series S com o MFG Super Motion (NVIDIA) ou com o nucleo do Larp (AMD). ETAPA 39.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\launch.ps1" -SeriesS -Sm86 %*
pause
