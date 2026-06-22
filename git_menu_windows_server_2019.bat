@echo off
setlocal EnableDelayedExpansion
chcp 850 >nul

title GIT MENU

where git >nul 2>&1
if errorlevel 1 (
    echo.
    echo [ERRO] Git nao encontrado no PATH.
    echo Instale o Git e habilite a opcao de adicionar ao PATH.
    pause
    exit /b 1
)

set "PASTA_ATUAL=%CD%"
set "PASTA_DEFINIDA="

:MENU
cls
echo.
echo ==================================================
echo              GIT MENU - CONFIGURACAO
echo ==================================================
echo.
if defined PASTA_DEFINIDA (
    echo Pasta selecionada: !PASTA_DEFINIDA!
) else (
    echo Pasta selecionada: [Nenhuma]
)
echo.
echo 1 - Definir pasta manualmente
echo 2 - Usar pasta atual
echo 3 - git init
echo 4 - git remote add/set origin
echo 5 - git checkout
 echo 6 - git pull
echo 7 - Executar tudo
echo 0 - Sair
echo.
set /p OPCAO=Escolha: 

if "%OPCAO%"=="1" goto DEFINIR
if "%OPCAO%"=="2" goto ATUAL
if "%OPCAO%"=="3" goto INIT
if "%OPCAO%"=="4" goto REMOTE
if "%OPCAO%"=="5" goto CHECKOUT
if "%OPCAO%"=="6" goto PULL
if "%OPCAO%"=="7" goto TUDO
if "%OPCAO%"=="0" goto FIM

goto MENU

:VERIFICA
if not defined PASTA_DEFINIDA (
    echo.
    echo Defina uma pasta primeiro.
    pause
    goto MENU
)
goto :EOF

:DEFINIR
set /p NOVA=Digite a pasta: 
if "%NOVA%"=="" goto MENU
if not exist "%NOVA%" (
    mkdir "%NOVA%" || (
        echo Nao foi possivel criar.
        pause
        goto MENU
    )
)
set "PASTA_DEFINIDA=%NOVA%"
goto MENU

:ATUAL
set "PASTA_DEFINIDA=%PASTA_ATUAL%"
goto MENU

:INIT
call :VERIFICA
cd /d "!PASTA_DEFINIDA!"
git init
pause
goto MENU

:REMOTE
call :VERIFICA
cd /d "!PASTA_DEFINIDA!"
set /p URL=URL do repositorio: 
if "%URL%"=="" goto MENU

git remote get-url origin >nul 2>&1
if errorlevel 1 (
    git remote add origin "%URL%"
) else (
    git remote set-url origin "%URL%"
)

git remote -v
pause
goto MENU

:CHECKOUT
call :VERIFICA
cd /d "!PASTA_DEFINIDA!"
git branch -a
set /p BRANCH=Branch [master]: 
if "!BRANCH!"=="" set "BRANCH=master"

git checkout -b "!BRANCH!" 2>nul
if errorlevel 1 git checkout "!BRANCH!"
pause
goto MENU

:PULL
call :VERIFICA
cd /d "!PASTA_DEFINIDA!"
set /p BRANCH=Branch [master]: 
if "!BRANCH!"=="" set "BRANCH=master"

echo Aguarde... se pedir credenciais informe usuario e token.
git branch --set-upstream-to=origin/!BRANCH! !BRANCH! >nul 2>&1
git pull origin !BRANCH! --allow-unrelated-histories
pause
goto MENU

:TUDO
call :VERIFICA
cd /d "!PASTA_DEFINIDA!"
set /p URL=URL do repositorio: 
if "%URL%"=="" goto MENU
set /p BRANCH=Branch [master]: 
if "!BRANCH!"=="" set "BRANCH=master"

git init

git remote get-url origin >nul 2>&1
if errorlevel 1 (
    git remote add origin "%URL%"
) else (
    git remote set-url origin "%URL%"
)

git checkout -b "!BRANCH!" 2>nul
if errorlevel 1 git checkout "!BRANCH!"

git branch --set-upstream-to=origin/!BRANCH! !BRANCH! >nul 2>&1
git pull origin !BRANCH! --allow-unrelated-histories
pause
goto MENU

:FIM
endlocal
exit /b 0
