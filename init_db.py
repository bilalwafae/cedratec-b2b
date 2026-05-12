import sqlite3
import os

# Chemins absolus pour éviter les erreurs selon le dossier d'exécution
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
SQL_PATH = os.path.join(BASE_DIR, 'Cedratec_produits', 'database.sql')
DB_PATH = os.path.join(BASE_DIR, 'cedratec.db')

if not os.path.exists(SQL_PATH):
    print(f"ERREUR : Fichier SQL introuvable à : {SQL_PATH}")
else:
    try:
        with open(SQL_PATH, 'r', encoding='utf-8') as f:
            sql = f.read()

        conn = sqlite3.connect(DB_PATH)
        conn.executescript(sql)
        conn.close()
        print(f"Base de données '{DB_PATH}' créée et initialisée avec succès !")
    except Exception as e:
        print(f"ERREUR lors de l'initialisation de la base : {e}")