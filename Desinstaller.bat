@echo off
setlocal EnableExtensions DisableDelayedExpansion
title LeonUber
echo.
echo  ============================================
echo    LeonUber 1.0 - Desinstallation / Uninstall
echo  ============================================
echo.

set "ICI=%~dp0"
set "T="
if exist "%ICI%scripts\lib\ui_kit_draw.luau" set "T=%ICI%"
if not defined T if exist "%USERPROFILE%\Desktop\tequila\scripts\lib\ui_kit_draw.luau" set "T=%USERPROFILE%\Desktop\tequila"
if not defined T goto demander
echo  Dossier trouve / Folder found :
echo    "%T%"
echo.
set "R="
set /p "R= Utiliser ce dossier ? / Use this folder? (O/Y = oui, N = non) : "
if /i "%R%"=="N" goto demander
goto verifier

:demander
echo.
echo  Glisse ici le dossier de Tequila, celui qui contient tequila.exe,
echo  puis appuie sur Entree. (Q pour quitter)
echo  Drag your Tequila folder here, the one with tequila.exe in it,
echo  then press Enter. (Q to quit)
echo.
set "T="
set /p "T= > "
if not defined T goto demander
set "T=%T:"=%"
if not defined T goto demander
if /i "%T%"=="Q" exit /b 1

:verifier
if "%T:~-1%"=="\" set "T=%T:~0,-1%"
if not exist "%T%\scripts\" if exist "%T%\..\scripts\lib\ui_kit_draw.luau" set "T=%T%\.."
if not exist "%T%\scripts\leonuber.luau" goto absent

del /q "%T%\scripts\leonuber.luau"
if exist "%T%\scripts\leonuber\ecran1.png" del /q "%T%\scripts\leonuber\ecran1.png"
if exist "%T%\scripts\leonuber\ecran2.png" del /q "%T%\scripts\leonuber\ecran2.png"
if exist "%T%\scripts\leonuber\icone.png" del /q "%T%\scripts\leonuber\icone.png"
if exist "%T%\scripts\leonuber\pieces.png" del /q "%T%\scripts\leonuber\pieces.png"
if exist "%T%\scripts\leonuber\" rmdir "%T%\scripts\leonuber" 2>nul
if exist "%T%\scripts\leonuber.luau" goto erreur
echo.
echo  LeonUber est retire. / LeonUber has been removed.
echo.
pause
exit /b 0

:absent
echo.
echo  LeonUber n'est pas installe dans ce dossier :
echo  LeonUber is not installed in this folder:
echo    "%T%"
goto demander

:erreur
echo.
echo  La suppression a echoue. Ferme le jeu et reessaie.
echo  Could not remove it. Close the game and try again.
echo.
pause
exit /b 1
