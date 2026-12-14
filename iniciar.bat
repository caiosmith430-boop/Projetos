@echo off
chcp 65001 >nul
title Iniciando NEXUS_COMERCIO...

set "PASTA_ATUAL=%~dp0"
set "MYSQL_BIN="
set "MYSQLD_BIN="
set "MYSQL_USER=root"
set "MYSQL_PASS="

:: Detecta MySQL Server ou XAMPP
if exist "C:\Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe" set "MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe"
if exist "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" set "MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
if exist "C:\xampp\mysql\bin\mysql.exe" (
    set "MYSQL_BIN=C:\xampp\mysql\bin\mysql.exe"
    set "MYSQLD_BIN=C:\xampp\mysql\bin\mysqld.exe"
)

if "%MYSQL_BIN%"=="" (
    echo [ERRO] mysql.exe nao encontrado neste computador.
    pause
    exit /b 1
)

:: Tenta iniciar servico do Windows
net start MySQL80 >nul 2>&1
if errorlevel 1 net start MySQL >nul 2>&1
if errorlevel 1 net start mysql >nul 2>&1

:: Se nao houver servico ativo e for XAMPP, sobe o mysqld em segundo plano
"%MYSQL_BIN%" -h 127.0.0.1 -P 3306 -u %MYSQL_USER% -e "SELECT 1;" >nul 2>&1
if errorlevel 1 (
    if not "%MYSQLD_BIN%"=="" (
        echo Iniciando MySQL do XAMPP...
        start "" "%MYSQLD_BIN%" --defaults-file=C:\xampp\mysql\bin\my.ini --standalone
        timeout /t 4 /nobreak >nul
    )
)

:: Aguarda o MySQL aceitar conexoes na porta 3306
set /a TENTATIVAS=0
:AGUARDAR_MYSQL
"%MYSQL_BIN%" -h 127.0.0.1 -P 3306 -u %MYSQL_USER% -e "SELECT 1;" >nul 2>&1
if not errorlevel 1 goto EXECUTAR_SCHEMA
set /a TENTATIVAS+=1
if %TENTATIVAS% GEQ 10 (
    echo [ERRO] O servidor MySQL nao respondeu na porta 3306.
    echo Abra o XAMPP ou o servico do MySQL manualmente e tente novamente.
    pause
    exit /b 1
)
timeout /t 1 /nobreak >nul
goto AGUARDAR_MYSQL

:EXECUTAR_SCHEMA
echo Preparando banco de dados 'comercio'...
if "%MYSQL_PASS%"=="" (
    "%MYSQL_BIN%" -h 127.0.0.1 -P 3306 -u %MYSQL_USER% < "%PASTA_ATUAL%schema.sql"
) else (
    "%MYSQL_BIN%" -h 127.0.0.1 -P 3306 -u %MYSQL_USER% -p%MYSQL_PASS% < "%PASTA_ATUAL%schema.sql"
)

if errorlevel 1 (
    echo [ERRO] Falha ao executar schema.sql. Verifique usuario e senha no .bat.
    pause
    exit /b 1
)

echo Banco pronto! Iniciando NEXUS_COMERCIO.exe...
start "" "%PASTA_ATUAL%NEXUS_COMERCIO.exe"
exit /b 0