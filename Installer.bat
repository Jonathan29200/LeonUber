@echo off
setlocal EnableExtensions DisableDelayedExpansion
title LeonUber
echo.
echo  ============================================
echo    LeonUber 1.0 - Installation / Install
echo  ============================================
echo.
if not exist "%~dp0scripts\leonuber.luau" goto pas_extrait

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
if not exist "%T%\scripts\lib\ui_kit_draw.luau" goto pas_vise
if not exist "%T%\scripts\lib\world_nav.luau" goto pas_vise
if not exist "%T%\scripts\lib\npc_director.luau" goto pas_vise

if not exist "%T%\scripts\leonuber\" mkdir "%T%\scripts\leonuber"
copy /y "%ICI%scripts\leonuber\ecran1.png" "%T%\scripts\leonuber\ecran1.png" >nul
if errorlevel 1 goto erreur
copy /y "%ICI%scripts\leonuber\ecran2.png" "%T%\scripts\leonuber\ecran2.png" >nul
if errorlevel 1 goto erreur
copy /y "%ICI%scripts\leonuber\icone.png" "%T%\scripts\leonuber\icone.png" >nul
if errorlevel 1 goto erreur
copy /y "%ICI%scripts\leonuber\pieces.png" "%T%\scripts\leonuber\pieces.png" >nul
if errorlevel 1 goto erreur
copy /y "%ICI%scripts\leonuber.luau" "%T%\scripts\leonuber.luau" >nul
if errorlevel 1 goto erreur
echo.
echo  C'est installe ! Lance le jeu, sors le telephone et ouvre LeonUber.
echo  Installed! Start the game, take out your phone and open LeonUber.
echo.
pause
exit /b 0

:pas_extrait
echo  Extrais d'abord tout le fichier zip, puis relance Installer.bat.
echo  Extract the whole zip first, then run Installer.bat again.
echo.
pause
exit /b 1

:pas_vise
echo.
echo  VISE n'a pas ete trouve dans ce dossier :
echo  VISE was not found in this folder:
echo    "%T%"
echo.
echo  Verifie le dossier. Si VISE n'est pas installe (1.2.2 ou plus recent) :
echo  Check the folder. If VISE is not installed yet (1.2.2 or newer):
echo    https://github.com/letilav0/VISE/releases/latest
goto demander

:erreur
echo.
echo  La copie a echoue. Ferme le jeu et reessaie.
echo  The copy failed. Close the game and try again.
echo.
pause
exit /b 1
