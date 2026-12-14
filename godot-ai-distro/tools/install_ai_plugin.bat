@echo off
setlocal enabledelayedexpansion

if "%~1"=="" (
    echo Uso: install_ai_plugin.bat "C:\caminho\do\projeto"
    exit /b 1
)

set "PROJECT=%~1"
set "PROJECT=%PROJECT:"=%"

if not exist "%PROJECT%\project.godot" (
    echo ERRO: project.godot nao encontrado em %PROJECT%
    exit /b 1
)

set "SRC=%~dp0..\plugins\ai_assistant"
set "DST=%PROJECT%\addons\ai_assistant"

if not exist "%SRC%" (
    echo ERRO: pasta do plugin nao encontrada em %SRC%
    exit /b 1
)

if not exist "%PROJECT%\addons" mkdir "%PROJECT%\addons"
if exist "%DST%" rmdir /s /q "%DST%"
xcopy /e /i /q "%SRC%" "%DST%" >nul
if errorlevel 1 (
    echo ERRO ao copiar o plugin.
    exit /b 1
)

findstr /c:"res://addons/ai_assistant/plugin.cfg" "%PROJECT%\project.godot" >nul 2>&1
if errorlevel 1 (
    findstr /c:"[editor_plugins]" "%PROJECT%\project.godot" >nul 2>&1
    if errorlevel 1 (
        echo.>>"%PROJECT%\project.godot"
        echo [editor_plugins]>>"%PROJECT%\project.godot"
        echo.>>"%PROJECT%\project.godot"
    )
    echo enabled=PackedStringArray("res://addons/ai_assistant/plugin.cfg")>>"%PROJECT%\project.godot"
)

echo Plugin instalado em %DST%
echo Plugin habilitado em %PROJECT%\project.godot
echo Abra o projeto no Godot e o painel AI Assistant aparecera.
endlocal