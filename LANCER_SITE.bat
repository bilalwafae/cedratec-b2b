@echo off
echo ========================================
echo   CEDRATEC - Lancement du site...
echo ========================================
cd /d "%~dp0"

REM Demarrer le serveur Flask dans une fenetre separee (le chat a besoin de ce serveur sur le port 5000)
start "CEDRATEC - Serveur Flask" cmd /k "python server.py"

REM Laisser le temps au serveur de charger le catalogue et d ecouter sur le port 5000
echo Attente du demarrage du serveur (5 s)...
timeout /t 5 /nobreak >nul

REM Ouvrir le site une fois le serveur pret
start "" "http://127.0.0.1:5000/chat-ia.html"

echo.
echo Une fenetre noire doit afficher les logs du serveur. Ne la fermez pas tant que vous utilisez le chat.
echo Pour arreter : fermez cette fenetre ou appuyez sur Ctrl+C dans la fenetre du serveur.
pause
