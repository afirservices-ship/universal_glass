@echo off
setlocal EnableExtensions
title Universal Glass - GitHub

cd /d "%~dp0"

echo.
echo ==========================================
echo       UNIVERSAL GLASS - GITHUB
echo ==========================================
echo.

where git >nul 2>&1
if errorlevel 1 (
    echo ERREUR : Git n'est pas installe ou absent du PATH.
    goto erreur
)

git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
    echo ERREUR : ce fichier doit etre place a la racine du depot.
    goto erreur
)

for /f "delims=" %%B in ('git branch --show-current') do set "BRANCHE=%%B"
echo Branche actuelle : %BRANCHE%
if /i not "%BRANCHE%"=="main" (
    echo ERREUR : vous devez etre sur la branche main.
    goto erreur
)

echo.
echo [1/3] Ajout des modifications...
git add -A
if errorlevel 1 goto erreur

git diff --cached --quiet
if not errorlevel 1 (
    echo.
    echo Aucune modification a committer.
    goto succes
)

echo.
set "COMMIT_MSG="
set /p COMMIT_MSG=Message du commit : 
if not defined COMMIT_MSG (
    echo ERREUR : le message est vide. Relancez le fichier et saisissez un message.
    goto erreur
)

echo.
echo [2/3] Creation du commit...
git commit -m "%COMMIT_MSG%"
if errorlevel 1 goto erreur

echo.
echo [3/3] Envoi vers GitHub...
git push origin main
if errorlevel 1 goto erreur

echo.
echo ==========================================
echo       ENVOI TERMINE AVEC SUCCES
echo ==========================================
git status
goto succes

:erreur
echo.
echo Une erreur est survenue. Lisez le message ci-dessus.
pause
exit /b 1

:succes
echo.
pause
exit /b 0
