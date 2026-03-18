@echo off
setlocal enabledelayedexpansion

set APP=gemini-bridge
set DIST=dist

for /f "tokens=*" %%i in ('git describe --tags --always --dirty 2^>nul') do set VERSION=%%i
if "%VERSION%"=="" set VERSION=dev

echo =^> Versao: %VERSION%
echo =^> Limpando dist...
if exist "%DIST%" rmdir /s /q "%DIST%"
mkdir "%DIST%"

echo =^> Baixando dependencias...
go mod download
if %errorlevel% neq 0 ( echo ERRO: go mod download falhou & exit /b 1 )

echo =^> Compilando para todas as plataformas...

call :build windows amd64 .exe
call :build linux   amd64 ""
call :build linux   arm64 ""
call :build darwin  amd64 ""
call :build darwin  arm64 ""

echo =^> Gerando SHA256SUMS...
cd "%DIST%"
certutil -hashfile . SHA256 > NUL 2>&1
(for %%f in (*) do (
  if not "%%f"=="SHA256SUMS" (
    for /f "skip=1 tokens=1" %%h in ('certutil -hashfile "%%f" SHA256') do (
      echo %%h  %%f >> SHA256SUMS
      goto :next_%%f
    )
    :next_%%f
  )
)) 2>NUL
cd ..

echo.
echo =^> Binarios gerados em %DIST%\:
dir /b "%DIST%"
goto :eof

:build
set GOOS=%~1
set GOARCH=%~2
set EXT=%~3
set OUT=%DIST%\%APP%-%VERSION%-%GOOS%-%GOARCH%%EXT%
echo     Compilando %OUT%...
set GOOS=%GOOS%
set GOARCH=%GOARCH%
go build -ldflags="-s -w -X main.version=%VERSION%" -o "%OUT%" .
if %errorlevel% neq 0 ( echo ERRO ao compilar %OUT% & exit /b 1 )
goto :eof
