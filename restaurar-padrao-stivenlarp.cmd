@echo off
rem Volta o StivenLVDK para a configuracao padrao salva em padrao-stivenlarp\ (2026-12-07).
rem Feche o jogo antes. Copia: settings.ini, launch.ps1, vodka.exe, options.ini e menu_style.ini (F10 com o menu novo).
cd /d "%~dp0"
tasklist /FI "IMAGENAME eq vodka.exe" | find /I "vodka.exe" >nul && (
    echo Feche o jogo antes de restaurar o padrao.
    pause
    exit /b 1
)
tasklist /FI "IMAGENAME eq larp.exe" | find /I "larp.exe" >nul && (
    echo Feche o jogo antes de restaurar o padrao.
    pause
    exit /b 1
)
copy /Y "padrao-stivenlarp\settings.ini" "data\7952987A\settings.ini" >nul || goto erro
copy /Y "padrao-stivenlarp\launch.ps1"   "bin\launch.ps1"            >nul || goto erro
copy /Y "padrao-stivenlarp\vodka.exe"    "bin\vodka.exe"              >nul || goto erro
copy /Y "padrao-stivenlarp\options.ini"  "options.ini"               >nul || goto erro
copy /Y "padrao-stivenlarp\menu_style.ini" "data\7952987A\menu_style.ini" >nul || goto erro
echo Padrao do StivenLVDK restaurado.
pause
exit /b 0
:erro
echo Erro ao copiar. Nada mais foi alterado depois do erro.
pause
exit /b 1
