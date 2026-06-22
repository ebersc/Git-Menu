@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul 2>&1

:: ============================================================
::  GIT MENU - Ferramenta de inicialização e configuração Git
:: ============================================================

set "PASTA_ATUAL=%CD%"
set "PASTA_DEFINIDA="

:MENU_PRINCIPAL
cls
echo.
echo  ╔══════════════════════════════════════════════╗
echo  ║           GIT MENU - Configuração           ║
echo  ╚══════════════════════════════════════════════╝
echo.
if defined PASTA_DEFINIDA (
    echo  Pasta selecionada: !PASTA_DEFINIDA!
) else (
    echo  Pasta selecionada: [Nenhuma - use opção 1 ou 2]
)
echo.
echo  ── Configurar Pasta ──────────────────────────
echo   1. Definir pasta manualmente
echo   2. Usar pasta atual  [%PASTA_ATUAL%]
echo.
echo  ── Operações Git ─────────────────────────────
echo   3. git init
echo   4. git remote add origin
echo   5. git checkout (branch)
echo   6. git pull
echo.
echo   7. Executar tudo em sequência
echo   0. Sair
echo.
set /p "OPCAO= Escolha uma opção: "

if "%OPCAO%"=="1" goto DEFINIR_PASTA
if "%OPCAO%"=="2" goto USAR_PASTA_ATUAL
if "%OPCAO%"=="3" goto GIT_INIT
if "%OPCAO%"=="4" goto GIT_REMOTE
if "%OPCAO%"=="5" goto GIT_CHECKOUT
if "%OPCAO%"=="6" goto GIT_PULL
if "%OPCAO%"=="7" goto SEQUENCIA_COMPLETA
if "%OPCAO%"=="0" goto SAIR

echo  [ERRO] Opção inválida.
pause
goto MENU_PRINCIPAL

:: ============================================================
:: 1. DEFINIR PASTA MANUALMENTE
:: ============================================================
:DEFINIR_PASTA
cls
echo.
echo  ── Definir Pasta ─────────────────────────────
echo.
echo  Pasta atual: %PASTA_ATUAL%
echo.
set /p "NOVA_PASTA= Digite o caminho da pasta (ou Enter para cancelar): "

if "!NOVA_PASTA!"=="" (
    echo  [INFO] Cancelado.
    pause
    goto MENU_PRINCIPAL
)

if not exist "!NOVA_PASTA!" (
    echo.
    echo  [AVISO] Pasta não encontrada. Deseja criá-la?
    set /p "CRIAR= (S/N): "
    if /i "!CRIAR!"=="S" (
        mkdir "!NOVA_PASTA!" 2>nul
        if errorlevel 1 (
            echo  [ERRO] Não foi possível criar a pasta.
            pause
            goto MENU_PRINCIPAL
        )
        echo  [OK] Pasta criada com sucesso.
    ) else (
        goto MENU_PRINCIPAL
    )
)

set "PASTA_DEFINIDA=!NOVA_PASTA!"
echo  [OK] Pasta definida: !PASTA_DEFINIDA!
pause
goto MENU_PRINCIPAL

:: ============================================================
:: 2. USAR PASTA ATUAL
:: ============================================================
:USAR_PASTA_ATUAL
set "PASTA_DEFINIDA=%PASTA_ATUAL%"
echo.
echo  [OK] Pasta definida para a pasta atual:
echo       %PASTA_DEFINIDA%
pause
goto MENU_PRINCIPAL

:: ============================================================
:: VERIFICAR SE PASTA ESTÁ DEFINIDA
:: ============================================================
:VERIFICAR_PASTA
if not defined PASTA_DEFINIDA (
    echo.
    echo  [ERRO] Nenhuma pasta definida.
    echo         Use a opção 1 ou 2 primeiro.
    pause
    goto MENU_PRINCIPAL
)
goto :EOF

:: ============================================================
:: 3. GIT INIT
:: ============================================================
:GIT_INIT
call :VERIFICAR_PASTA
cls
echo.
echo  ── git init ──────────────────────────────────
echo  Pasta: !PASTA_DEFINIDA!
echo.
cd /d "!PASTA_DEFINIDA!"
git init
if errorlevel 1 (
    echo.
    echo  [ERRO] Falha ao executar git init.
) else (
    echo.
    echo  [OK] Repositório inicializado com sucesso.
)
pause
goto MENU_PRINCIPAL

:: ============================================================
:: 4. GIT REMOTE ADD ORIGIN
:: ============================================================
:GIT_REMOTE
call :VERIFICAR_PASTA
cls
echo.
echo  ── git remote add origin ─────────────────────
echo  Pasta: !PASTA_DEFINIDA!
echo.
set /p "REMOTE_URL= URL do repositório remoto: "

if "!REMOTE_URL!"=="" (
    echo  [ERRO] URL não informada.
    pause
    goto MENU_PRINCIPAL
)

cd /d "!PASTA_DEFINIDA!"

:: Verifica se já existe remote 'origin'
git remote get-url origin >nul 2>&1
if not errorlevel 1 (
    echo.
    echo  [AVISO] Remote 'origin' já existe:
    git remote get-url origin
    echo.
    set /p "SOBRESCREVER= Deseja substituir? (S/N): "
    if /i "!SOBRESCREVER!"=="S" (
        git remote set-url origin "!REMOTE_URL!"
        echo  [OK] Remote atualizado.
    ) else (
        echo  [INFO] Operação cancelada.
    )
) else (
    git remote add origin "!REMOTE_URL!"
    if errorlevel 1 (
        echo  [ERRO] Falha ao adicionar remote.
    ) else (
        echo  [OK] Remote adicionado: !REMOTE_URL!
    )
)
pause
goto MENU_PRINCIPAL

:: ============================================================
:: 5. GIT CHECKOUT
:: ============================================================
:GIT_CHECKOUT
call :VERIFICAR_PASTA
cls
echo.
echo  ── git checkout ──────────────────────────────
echo  Pasta: !PASTA_DEFINIDA!
echo.
cd /d "!PASTA_DEFINIDA!"

:: Lista branches disponíveis
echo  Branches disponíveis:
git branch -a 2>nul
echo.
set /p "BRANCH= Nome da branch (ou Enter para 'main'): "

if "!BRANCH!"=="" set "BRANCH=main"

echo.
echo  Criando/alternando para a branch '!BRANCH!'...
git checkout -b "!BRANCH!" 2>nul
if errorlevel 1 (
    git checkout "!BRANCH!"
    if errorlevel 1 (
        echo  [ERRO] Falha ao executar checkout.
    ) else (
        echo  [OK] Branch '!BRANCH!' ativada.
    )
) else (
    echo  [OK] Branch '!BRANCH!' criada e ativada.
)
pause
goto MENU_PRINCIPAL

:: ============================================================
:: 6. GIT PULL
:: ============================================================
:GIT_PULL
call :VERIFICAR_PASTA
cls
echo.
echo  ── git pull ──────────────────────────────────
echo  Pasta: !PASTA_DEFINIDA!
echo.
cd /d "!PASTA_DEFINIDA!"

set "REMOTE_PULL=origin"

set /p "BRANCH_PULL= Branch (Enter para 'main'): "
if "!BRANCH_PULL!"=="" set "BRANCH_PULL=main"

echo.
echo  Executando: git pull !REMOTE_PULL! !BRANCH_PULL!
echo.
git pull "!REMOTE_PULL!" "!BRANCH_PULL!"
if errorlevel 1 (
    echo.
    echo  [ERRO] Falha ao executar git pull.
) else (
    echo.
    echo  [OK] Pull concluído com sucesso.
)
pause
goto MENU_PRINCIPAL

:: ============================================================
:: 7. SEQUÊNCIA COMPLETA
:: ============================================================
:SEQUENCIA_COMPLETA
call :VERIFICAR_PASTA
cls
echo.
echo  ── Sequência Completa ────────────────────────
echo  Pasta: !PASTA_DEFINIDA!
echo.
echo  Serão executados em ordem:
echo    1) git init
echo    2) git remote add origin
echo    3) git checkout -b ^<branch^>
echo    4) git pull origin ^<branch^>
echo.
set /p "CONFIRMAR= Continuar? (S/N): "
if /i not "!CONFIRMAR!"=="S" goto MENU_PRINCIPAL

echo.
set /p "SEQ_URL=  URL do remote: "
if "!SEQ_URL!"=="" (
    echo  [ERRO] URL obrigatória para a sequência completa.
    pause
    goto MENU_PRINCIPAL
)

set /p "SEQ_BRANCH= Branch (Enter para 'main'): "
if "!SEQ_BRANCH!"=="" set "SEQ_BRANCH=main"

cd /d "!PASTA_DEFINIDA!"
echo.

:: -- git init
echo  [1/4] git init...
git init
if errorlevel 1 ( echo  [ERRO] git init falhou. & pause & goto MENU_PRINCIPAL )
echo.

:: -- git remote add
echo  [2/4] git remote add origin !SEQ_URL!...
git remote get-url origin >nul 2>&1
if errorlevel 1 (
    git remote add origin "!SEQ_URL!"
) else (
    git remote set-url origin "!SEQ_URL!"
)
if errorlevel 1 ( echo  [ERRO] Remote falhou. & pause & goto MENU_PRINCIPAL )
echo.

:: -- git checkout
echo  [3/4] git checkout -b !SEQ_BRANCH!...
git checkout -b "!SEQ_BRANCH!" 2>nul
if errorlevel 1 git checkout "!SEQ_BRANCH!"
echo.

:: -- git pull
echo  [4/4] git pull origin !SEQ_BRANCH!...
git pull origin "!SEQ_BRANCH!"
if errorlevel 1 ( echo  [AVISO] Pull pode não ter funcionado ^(remote vazio?^) )
echo.

echo  ── Concluído ─────────────────────────────────
pause
goto MENU_PRINCIPAL

:: ============================================================
:: SAIR
:: ============================================================
:SAIR
cls
echo.
echo  Até mais!
echo.
endlocal
exit /b 0
