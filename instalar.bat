@echo off
setlocal
set "SRC=%~dp0AutoLegendas"
set "D1=%ProgramFiles(x86)%\Common Files\Adobe\CEP\extensions\AutoLegendas"
set "D2=%APPDATA%\Adobe\CEP\extensions\AutoLegendas"
set "D3=%ProgramFiles%\Common Files\Adobe\CEP\extensions\AutoLegendas"

rem Pede permissao de administrador sozinho
net session >nul 2>&1
if errorlevel 1 (
    echo Pedindo permissao de administrador...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

if not exist "%SRC%\CSXS\manifest.xml" goto nosrc

echo.
echo === Auto Legendas - instalador ===
echo.

tasklist /fi "imagename eq AfterFX.exe" 2>nul | find /i "AfterFX.exe" >nul
if not errorlevel 1 (
    echo [aviso] O After Effects esta aberto. Feche-o e rode este instalador de novo.
    pause
    exit /b 1
)

rem Libera extensoes sem assinatura digital (CSXS 9 ate 14)
for %%v in (9 10 11 12 13 14) do reg add "HKCU\Software\Adobe\CSXS.%%v" /v PlayerDebugMode /t REG_SZ /d 1 /f >nul 2>&1

rem Apaga QUALQUER copia antiga da extensao (mesmo com outro nome de pasta), senao o After Effects pode abrir a velha
call :limpar "%APPDATA%\Adobe\CEP\extensions"
call :limpar "%ProgramFiles(x86)%\Common Files\Adobe\CEP\extensions"
call :limpar "%ProgramFiles%\Common Files\Adobe\CEP\extensions"

rem Instala a versao nova
xcopy "%SRC%" "%D2%\" /e /i /y >nul
if errorlevel 1 (echo [ERRO] Nao consegui copiar para: %D2%) else echo Instalado em: %D2%
xcopy "%SRC%" "%D1%\" /e /i /y >nul
if errorlevel 1 (echo [ERRO] Nao consegui copiar para: %D1%) else echo Instalado em: %D1%

rem Limpa o cache do painel
if exist "%TEMP%\cep_cache" rmdir /s /q "%TEMP%\cep_cache" >nul 2>&1
if exist "%LOCALAPPDATA%\Temp\cep_cache" rmdir /s /q "%LOCALAPPDATA%\Temp\cep_cache" >nul 2>&1

echo.
echo Versao instalada:
findstr /c:"class=\"ver\"" "%D2%\index.html"
echo.
echo Pronto! Abra o After Effects.
echo Menu Window ^> Extensions ^> Auto Legendas
echo No topo do painel deve aparecer a versao (v2.3) e o visual novo.
echo.
pause
exit /b 0

:limpar
if not exist "%~1" exit /b 0
for /d %%d in ("%~1\*") do (
    if exist "%%d\CSXS\manifest.xml" (
        findstr /m /c:"com.autolegendas.panel" "%%d\CSXS\manifest.xml" >nul 2>&1
        if not errorlevel 1 (
            echo Removendo copia antiga: %%d
            rmdir /s /q "%%d"
        )
    )
)
exit /b 0

:nosrc
echo Nao achei a pasta AutoLegendas ao lado deste arquivo.
echo Extraia o zip inteiro antes de rodar o instalar.bat.
pause
exit /b 1
