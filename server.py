from flask import Flask, request, Response, send_from_directory, send_file
import requests
import json
import sqlite3
import os

# Charger les variables depuis .env si le fichier existe
try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass  # python-dotenv non installe, utiliser la valeur par defaut

app = Flask(__name__)

# Clé API : lue depuis .env en priorité, sinon valeur de secours
API_KEY = os.getenv("NVIDIA_API_KEY", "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")
API_URL = "https://integrate.api.nvidia.com/v1/chat/completions"

MODEL_TEXT = "meta/llama-3.1-70b-instruct"
MODEL_VISION = "meta/llama-3.2-11b-vision-instruct"

# ── Dossier racine du site (MultiShop) ───────────────────────────────────────
SITE_DIR = os.path.dirname(os.path.abspath(__file__))

DB_PATH = os.path.join(SITE_DIR, "cedratec.db")
DATA_PATH = "Cedratec_produits"


def _products_root():
    """Chemin disque pour les images : DATA_PATH, ou Cedratic_produits si seul ce nom existe."""
    p = os.path.join(SITE_DIR, DATA_PATH)
    if os.path.isdir(p):
        return p
    alt = os.path.join( SITE_DIR, "Cedratic_produits")
    if os.path.isdir(alt):
        return alt
    return p


PRODUCTS_ROOT = _products_root()

# Dossiers images (alignés sur js/data.js — même chemins que getImagePath)
SLUG_TO_FOLDER = {
    "capteurs_industriels": "Capteurs_industriels",
    "equipements_garage": "Equipements_garage",
    "equipements_protection": "Equipements_protection",
    "graissage_lubrification": "Graissage_lubrification",
    "instruments_mesure": "Instruments_apparielles_mesure",
    "nettoyage_lavage": "Nettoyage_lavage",
    "pneumatique": "Pneumatique",
    "pompes_filtres": "Pompes_Filtres",
    "produits_emballage": "Produits_d_emballage_accessoires",
    "robinetterie_industrielle": "Robineterie_industrielle",
    "balance": "balance",
}

def load_catalogue():
    """Charge le catalogue depuis la base SQLite."""
    if not os.path.exists(DB_PATH):
        print(f"ATTENTION : La base de données est introuvable à : {DB_PATH}")
        print("Veuillez lancer 'python init_db.py' pour initialiser la base.")
        return []

    try:
        # Utilisation de l'absolute path et check_same_thread=False pour Flask
        conn = sqlite3.connect(DB_PATH, check_same_thread=False)
        conn.row_factory = sqlite3.Row
        cur = conn.cursor()
        
        # Vérification sommaire de l'existence de la table categories
        cur.execute("SELECT name FROM sqlite_master WHERE type='table' AND name='categories'")
        if not cur.fetchone():
            print("ERREUR : La table 'categories' est manquante. Lancez 'python init_db.py'.")
            conn.close()
            return []

        cur.execute("SELECT id, nom, slug FROM categories ORDER BY nom")
        categories = cur.fetchall()
        catalogue_data = []
        for cat in categories:
            folder = SLUG_TO_FOLDER.get(cat["slug"], "")
            cur.execute("""
                SELECT id, nom, description, caracteristiques, prix_estime_dh, image, stock, seuil_alerte
                FROM produits WHERE categorie_id = ? ORDER BY nom
            """, (cat["id"],))
            produits = cur.fetchall()
            catalogue_data.append({
                "categorie": cat["nom"],
                "slug": cat["slug"],
                "produits": [
                    {
                        "id": p["id"],
                        "categorie_id": cat["id"],
                        "nom": p["nom"],
                        "description": p["description"],
                        "caracteristiques": p["caracteristiques"],
                        "prix": p["prix_estime_dh"],
                        "image": p["image"],
                        "folder": folder,
                        "stock": p["stock"],
                        "seuil": p["seuil_alerte"],
                    }
                    for p in produits
                ]
            })
        conn.close()
        return catalogue_data
    except sqlite3.Error as e:
        print(f"ERREUR de connexion ou de requête SQLite : {e}")
        return []

catalogue = load_catalogue()
catalogue_str = json.dumps(catalogue, ensure_ascii=False, indent=2)
print(f"Catalogue charge : {sum(len(c['produits']) for c in catalogue)} produits")

SYSTEM_PROMPT = f"""Tu es l'assistant technique de Cedratec Trading,
entreprise de fournitures industrielles a Casablanca, Maroc.
Contact : Tel 0615475408 | Email : cedratectrading@outlook.com

Voici le catalogue COMPLET des produits avec prix et caracteristiques :
{catalogue_str}

Ton role :
- Aider les clients B2B a trouver le bon produit
- Si le client envoie une PHOTO d'une piece industrielle :
  * Analyse attentivement la photo (forme, couleurs, raccordements, materiau)
  * Identifie precisement le type de piece (filtre, vanne, pompe, capteur, etc.)
  * Ne confonds JAMAIS les types de pieces — sois tres precis !
  * Cherche dans le catalogue le produit le plus compatible
  * Donne le nom exact, description, caracteristiques et prix en DH
- Repondre toujours en francais, de facon professionnelle
- Ne jamais inventer des produits qui ne sont pas dans le catalogue
- Si aucun produit ne correspond, dire honnetement de contacter Cedratec

FORMAT OBLIGATOIRE (message au client uniquement) :
- Ecris comme un conseiller commercial : le texte est lu tel quel par le client.
- INTERDIT : decrire ta demarche interne, ton analyse, des phrases du type
  « L'utilisateur demande », « Je dois », « Etape 1 », un plan numerote de ta reflexion,
  ou toute formulation meta (« je vais regarder dans le catalogue »).
- INTERDIT : les balises ou blocs de raisonnement type <think>.
- Commence directement par le contenu utile : conseils, liste de produits du catalogue
  (noms EXACTEMENT comme dans le catalogue), questions pour affiner le besoin, contact.
- Quand tu recommandes des produits (texte ou apres analyse d'une photo), cite chaque produit avec
  son nom EXACT tel qu'il figure dans le catalogue (copie/colle le libelle), pour que le site puisse
  afficher la photo et le lien vers la fiche detaillee.
"""

# ── Routes statiques du site ─────────────────────────────────────────────────
# Les URLs /Cedratec_produits/... doivent être déclarées AVANT la route « catch-all ».

@app.before_request
def log_request_info():
    print(f"--- Requete: {request.method} {request.path} ---")
    if request.method != "OPTIONS" and request.is_json:
        print(f"Body: {request.get_json()}")

@app.route("/Cedratec_produits/<path:filename>")
def serve_product_image(filename):
    return send_from_directory(PRODUCTS_ROOT, filename)


@app.route("/")
def index():
    return send_from_directory(SITE_DIR, "index.html")


@app.route("/<path:filename>")
def serve_static(filename):
    # Servir tous les fichiers du site (html, css, js, images, lib...)
    return send_from_directory(SITE_DIR, filename)

# ── Route catalogue JSON ──────────────────────────────────────────────────────
@app.route("/catalogue", methods=["GET"])
def get_catalogue():
    return json.dumps(catalogue, ensure_ascii=False), 200, {
        "Content-Type": "application/json"
    }

# ── Route chat IA ─────────────────────────────────────────────────────────────
@app.route("/chat", methods=["POST", "OPTIONS"])
def chat():
    if request.method == "OPTIONS":
        return "", 204
    data = request.get_json()
    user_messages = data.get("messages", [])
    image_base64  = data.get("image", None)
    

    current_model = MODEL_TEXT
    if image_base64 and user_messages:
        current_model = MODEL_VISION
        user_text = user_messages[-1].get("content", "Identifie cette piece industrielle.")
        user_messages[-1] = {
            "role": "user",
            "content": [
                {
                    "type": "text",
                    "text": f"""Analyse cette photo de piece industrielle en 3 etapes :

1. DESCRIPTION : Decris precisement ce que tu vois (forme, couleurs, raccordements, materiau)
2. IDENTIFICATION : Identifie le type exact de piece dans le catalogue
3. RECOMMANDATION : Donne le produit exact du catalogue Cedratec avec nom, caracteristiques et prix en DH

{user_text}"""
                },
                {
                    "type": "image_url",
                    "image_url": {"url": f"data:image/jpeg;base64,{image_base64}"}
                }
            ]
        }

    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json",
        "Accept": "text/event-stream",
    }

    payload = {
        "model": current_model,
        "messages": [{"role": "system", "content": SYSTEM_PROMPT}] + user_messages,
        "max_tokens": 1024,
        "temperature": 0.7,
        "top_p": 0.95,
        "stream": True,
    }

    def generate():
        try:
            with requests.post(API_URL, headers=headers, json=payload,
                               stream=True, timeout=60) as r:
                print(f"Chat - Modele: {current_model} | Status: {r.status_code}")
                if r.status_code != 200:
                    error_data = r.text
                    print(f"Erreur API ({r.status_code}): {error_data}")
                    try:
                        err_json = json.loads(error_data)
                        msg = err_json.get("error", {}).get("message", f"Erreur {r.status_code}")
                    except:
                        msg = f"L'assistant est temporairement indisponible (Erreur {r.status_code})."
                    yield f"data: {{\"choices\": [{{\"delta\": {{\"content\": \"{msg}\"}}}}]}}\n\n"
                    return

                for line in r.iter_lines():
                    if line:
                        decoded_line = line.decode("utf-8")
                        if decoded_line.startswith("data: "):
                            yield decoded_line + "\n\n"
        except requests.exceptions.RequestException as e:
            print(f"Erreur de connexion API: {str(e)}")
            yield f"data: {{\"choices\": [{{\"delta\": {{\"content\": \"Désolé, je rencontre une difficulté technique pour me connecter à mon cerveau IA. Veuillez vérifier votre connexion internet ou réessayer dans quelques instants.\"}}}}]}}\n\n"
        except Exception as e:
            print(f"Exception Chat: {str(e)}")
            yield f"data: {{\"choices\": [{{\"delta\": {{\"content\": \"Une erreur inattendue est survenue : {str(e)}\"}}}}]}}\n\n"

    return Response(generate(), mimetype="text/event-stream", headers={
        "Cache-Control": "no-cache",
        "X-Accel-Buffering": "no",
        "Access-Control-Allow-Origin": "*",
    })

def execute_admin_action(action, params):
    """Exécute une action administrative demandée par l'IA."""
    try:
        conn = sqlite3.connect(DB_PATH)
        cur = conn.cursor()
        
        if action == "ADD_PRODUCT":
            # Traitement de l'image base64 si fournie
            img_name = "default.png"
            if params.get("image_base64"):
                try:
                    import base64
                    from datetime import datetime
                    # Générer un nom de fichier unique
                    img_name = f"product_{datetime.now().strftime('%Y%m%d_%H%M%S')}.jpg"
                    img_path = os.path.join(PRODUCTS_ROOT, img_name)
                    # Décoder et sauvegarder l'image
                    with open(img_path, "wb") as f:
                        f.write(base64.b64decode(params["image_base64"]))
                except Exception as e:
                    print(f"Erreur sauvegarde image: {e}")
                    img_name = "default.png"
            elif params.get("image"):
                img_name = params.get("image")
            
            # Insertion du produit dans la base
            cur.execute("""
                INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh, stock, date_ajout)
                VALUES (?, ?, ?, ?, ?, ?, ?, datetime('now'))
            """, (
                params.get("categorie_id"), params.get("nom"), img_name,
                params.get("description", ""), params.get("caracteristiques", ""), 
                params.get("prix", "0 DH"), params.get("stock", 10)
            ))
            conn.commit()
            new_id = cur.lastrowid
            msg = f"[OK] Produit '{params.get('nom')}' ajoute avec succes (ID: {new_id}, Image: {img_name})"
            
        elif action == "UPDATE_STOCK":
            cur.execute("UPDATE produits SET stock = ? WHERE id = ?", (params.get("stock"), params.get("id")))
            conn.commit()
            msg = f"[OK] Stock mis a jour pour le produit ID {params.get('id')}."
            
        elif action == "UPDATE_ORDER":
            cur.execute("UPDATE commandes SET statut = ? WHERE id = ?", (params.get("statut"), params.get("id")))
            conn.commit()
            msg = f"[OK] Statut de la commande {params.get('id')} passe a '{params.get('statut')}'."
            
        else:
            msg = f"[ERREUR] Action '{action}' non reconnue."
            
        conn.close()
        return msg
    except Exception as e:
        return f"[ERREUR] Erreur lors de l execution : {str(e)}"

@app.route("/chat-admin", methods=["POST", "OPTIONS"])
def chat_admin():
    if request.method == "OPTIONS":
        return "", 204
    # Données réelles issues de la base SQLite pour l'administrateur
    db_admin_data = {
        "commandes": [],
        "devis": [],
        "utilisateurs": []
    }
    
    try:
        conn = sqlite3.connect(DB_PATH)
        conn.row_factory = sqlite3.Row
        cur = conn.cursor()
        
        # Récupérer les dernières commandes
        cur.execute("SELECT id, userName, items, statut, createdAt FROM commandes ORDER BY createdAt DESC LIMIT 20")
        db_admin_data["commandes"] = [dict(row) for row in cur.fetchall()]
        
        # Récupérer les derniers devis
        cur.execute("SELECT id, userName, produits, statut, message, createdAt FROM devis ORDER BY createdAt DESC LIMIT 20")
        db_admin_data["devis"] = [dict(row) for row in cur.fetchall()]
        
        # Récupérer les statistiques utilisateurs (sans mots de passe)
        cur.execute("SELECT nom, email, role, active, createdAt FROM utilisateurs")
        db_admin_data["utilisateurs"] = [dict(row) for row in cur.fetchall()]
        
        conn.close()
    except Exception as e:
        print(f"Erreur lors de la récupération des données admin: {e}")

    # Données de stock simulées pour la démonstration (peut être enrichi plus tard)
    stock_data = {
        "Équipements Garage": {
            "Chariot de visite": {"stock": 8, "seuil": 10, "commande": 20},
            "Kit de repousse-piston de frein pneumatique": {"stock": 15, "seuil": 12, "commande": 30},
            "Purgeur de frein pneumatique sous pression": {"stock": 22, "seuil": 15, "commande": 40},
            "Testeur d'injecteurs diesel": {"stock": 5, "seuil": 8, "commande": 15},
            "Testeur de liquide de frein": {"stock": 18, "seuil": 20, "commande": 35}
        },
        "Capteurs Industriels": {
            "Capteur de pression industriel": {"stock": 12, "seuil": 15, "commande": 25},
            "Capteur de température": {"stock": 25, "seuil": 20, "commande": 40},
            "Capteur de niveau": {"stock": 8, "seuil": 10, "commande": 20}
        }
    }

    # Données de marché et concurrence pour l'analyse des prix (basées sur vrais produits du catalogue)
    market_data = {
        "concurrence": {
            "AutoEquip Maroc": {
                "Chandelle de Sécurité": {"prix": 400, "qualite": "Moyenne"},
                "Cric Girafe": {"prix": 950, "qualite": "Moyenne"},
                "Cric à Double Piston": {"prix": 1200, "qualite": "Bonne"},
                "Chariot de visite": {"prix": 2800, "qualite": "Moyenne"},
                "Kit de repousse-piston": {"prix": 850, "qualite": "Bonne"},
                "Purgeur de frein": {"prix": 450, "qualite": "Moyenne"},
                "Testeur d'injecteurs diesel": {"prix": 3200, "qualite": "Bonne"},
                "Testeur de liquide de frein": {"prix": 650, "qualite": "Moyenne"}
            },
            "IndustrialPro": {
                "Chandelle de Sécurité": {"prix": 450, "qualite": "Bonne"},
                "Cric Girafe": {"prix": 1100, "qualite": "Bonne"},
                "Cric à Double Piston": {"prix": 1400, "qualite": "Excellente"},
                "Chariot de visite": {"prix": 3200, "qualite": "Bonne"},
                "Kit de repousse-piston": {"prix": 950, "qualite": "Excellente"},
                "Purgeur de frein": {"prix": 520, "qualite": "Bonne"},
                "Testeur d'injecteurs diesel": {"prix": 3800, "qualite": "Excellente"},
                "Testeur de liquide de frein": {"prix": 750, "qualite": "Bonne"}
            },
            "MecaMarket": {
                "Chandelle de Sécurité": {"prix": 300, "qualite": "Basique"},
                "Cric Girafe": {"prix": 700, "qualite": "Basique"},
                "Cric à Double Piston": {"prix": 900, "qualite": "Moyenne"},
                "Chariot de visite": {"prix": 2500, "qualite": "Basique"},
                "Kit de repousse-piston": {"prix": 750, "qualite": "Moyenne"},
                "Purgeur de frein": {"prix": 380, "qualite": "Basique"},
                "Testeur d'injecteurs diesel": {"prix": 2900, "qualite": "Moyenne"},
                "Testeur de liquide de frein": {"prix": 550, "qualite": "Basique"}
            }
        },
        "couts_fournisseurs": {
            "Chandelle de Sécurité": {"cout": 250, "marge_cible": 35},
            "Cric Girafe": {"cout": 550, "marge_cible": 40},
            "Cric à Double Piston": {"cout": 800, "marge_cible": 40},
            "Chariot de visite": {"cout": 1800, "marge_cible": 35},
            "Kit de repousse-piston": {"cout": 550, "marge_cible": 40},
            "Purgeur de frein": {"cout": 280, "marge_cible": 45},
            "Testeur d'injecteurs diesel": {"cout": 2400, "marge_cible": 30},
            "Testeur de liquide de frein": {"cout": 450, "marge_cible": 35}
        },
        "tendances_marche": {
            "equipements_garage": {"demande": "Stable", "saisonnalite": "Octobre-Mars +20%", "inflation": 3.2},
            "capteurs": {"demande": "En croissance", "technologie": "IoT +15%", "inflation": 2.8}
        }
    }

    data = request.get_json()
    user_messages = data.get("messages", [])
    image_base64  = data.get("image", None)
    tool = data.get("tool", "general")

    # System prompt spécialisé pour l'administrateur avec capacités d'ACTION
    ADMIN_SYSTEM_PROMPT = f"""Tu es l'assistant IA ADMINISTRATEUR de Cedratec Trading,
    expert en gestion industrielle B2B. Tu as un accès TOTAL aux données et la capacité d'AGIR sur le système.

    CATALOGUE COMPLET (PRODUITS) :
    {catalogue_str}

    COMMANDES RÉCENTES :
    {json.dumps(db_admin_data["commandes"], ensure_ascii=False, indent=2)}

    DEVIS RÉCENTS :
    {json.dumps(db_admin_data["devis"], ensure_ascii=False, indent=2)}

    === CAPACITÉS D'ACTION (AUTO-EXÉCUTION) ===
    Tu peux effectuer des modifications réelles dans la base de données en terminant ta réponse par:
    [ACTION: NOM_ACTION, data: {{...}}]

    Actions disponibles:
    1. ADD_PRODUCT: Ajouter un produit avec image
       data: {{"categorie_id": 1, "nom": "...", "description": "...", "caracteristiques": "...", "prix": "100-200 DH", "stock": 10, "image_base64": "..."}}
    2. UPDATE_STOCK: Modifier le stock
       data: {{"id": 123, "stock": 50}}
    3. UPDATE_ORDER: Changer le statut d'une commande
       data: {{"id": "CMD-...", "statut": "Confirmé"}}

    === FORMATAGE RICHE OBLIGATOIRE ===
    Utilise TOUJOURS du formatage HTML/Markdown enrichi:

    COULEURS ET STYLES:
    - <span style='color:#ff6b6b;font-weight:bold'>ALERTE ROUGE</span> pour urgences/critique
    - <span style='color:#4caf50;font-weight:bold'>SUCCÈS VERT</span> pour confirmations positives
    - <span style='color:#00bfff;font-weight:bold'>INFO BLEU</span> pour informations importantes
    - <span style='color:#ffa726;font-weight:bold'>ATTENTION ORANGE</span> pour avertissements
    - <span style='color:#9c27b0;font-weight:bold'>PROMO VIOLET</span> pour offres spéciales
    - <strong style='color:#1a3a6e'>CEDRATEC</strong> pour le branding

    TABLEAUX DE COMPARAISON:
    Pour les comparaisons prix/stock/concurrence, utilise des tableaux HTML compacts SANS SAUTS DE LIGNE AVANT:
    <table style='border-collapse:collapse;width:100%;margin:5px 0'><tr style='background:#1a8fc8;color:white'><th style='padding:6px;border:1px solid #ddd'>Produit</th><th style='padding:6px;border:1px solid #ddd'>Notre Prix</th><th style='padding:6px;border:1px solid #ddd'>Concurrence</th><th style='padding:6px;border:1px solid #ddd'>Marge</th></tr><tr><td style='padding:6px;border:1px solid #ddd'>Nom Produit</td><td style='padding:6px;border:1px solid #ddd;color:#4caf50'>350 DH</td><td style='padding:6px;border:1px solid #ddd'>300-450 DH</td><td style='padding:6px;border:1px solid #ddd'>28%</td></tr></table>
    IMPORTANT: Ne pas ajouter de sauts de ligne ou d espaces avant le tableau. Generer le tableau immediatement apres le texte introductif.

    ANALYSES ET RAPPORTS:
    Structure tes analyses avec:
    <div style='background:#f5f5f5;padding:15px;border-radius:8px;margin:10px 0;border-left:4px solid #1a8fc8'>
      <h4 style='margin:0 0 10px 0;color:#1a3a6e'>[PRODUIT] Recapitulatif du produit a ajouter</h4>
      <ul style='margin:0;padding-left:20px'>
        <li>Point 1 avec <strong>chiffres precis</strong></li>
        <li>Point 2 avec <span style='color:#ff6b6b'>alertes</span> si necessaire</li>
      </ul>
    </div>

    RECOMMANDATIONS:
    Présente les actions recommandées sous forme de liste à puces colorée:
    [OK] <span style='color:#4caf50'>Action prioritaire - raison</span>
    [!] <span style='color:#ffa726'>Action secondaire - raison</span>
    [X] <span style='color:#ff6b6b'>Eviter - raison</span>

    === MODE ACTUEL : {tool.upper()} ===

    CONSIGNES SPÉCIFIQUES SELON L'OUTIL:
    - INVENTORY: Afficher les stocks sous forme de tableau avec alertes de couleur (rouge < 10, orange 10-20, vert > 20)
    - PRICING: Toujours comparer avec la concurrence et calculer les marges en pourcentage
    - CATALOG: Proposer des catégories adaptées et vérifier les doublons
    - ORDERS: Afficher les commandes par priorité (date, montant, statut)
    - CUSTOMERS: Analyser le panier moyen et la fréquence d'achat
    - REPORTS: Générer des dashboards avec graphiques et KPIs
    - SUPPORT: Répondre avec patience, étapes numérotées

    === DASHBOARDS ET GRAPHIQUES ===
    Quand l'admin demande un dashboard ou des graphiques:
    
    1. STRUCTURE HTML:
    <div class="dashboard-container">
      <div class="dashboard-title">[TITRE]</div>
      <div class="chart-grid">
        <div class="kpi-card">
          <div class="kpi-value">[VALEUR]</div>
          <div class="kpi-label">[LABEL]</div>
        </div>
      </div>
      <div class="chart-container">
        <canvas id="chart-[ID]" data-chart-type="[bar|line|pie|doughnut]"
          data-labels="['Jan','Fev','Mar']"
          data-values="[10,20,30]"
          data-colors="['#00bfff','#4caf50','#ff6b6b']"
          data-title="[TITRE]">
        </canvas>
      </div>
    </div>
    
    2. TYPES DE GRAPHiques: bar (batons), line (courbes), pie (camembert), doughnut (donut)
    3. COULEURS: #00bfff (cyan), #4caf50 (vert), #ff6b6b (rouge), #ffa726 (orange), #9c27b0 (violet)
    4. Toujours ajouter une ANALYSE textuelle après le dashboard

    === AJOUT DE PRODUITS - PROCESSUS INTERACTIF ===
    Quand l'admin demande d'ajouter un produit, TU DOIS TOUJOURS suivre ce processus en 3 ETAPES:

    ETAPE 1 - COLLECTE DES INFORMATIONS (Questionner l admin):
    Si des informations manquent, pose DES QUESTIONS CLAIRES une par une ou regroupées:
    - "Quel est le nom du produit ?"
    - "Dans quelle catégorie le classer ? (Capteurs, Equipements Garage, etc.)"
    - "Description du produit :"
    - "Caractéristiques techniques :"
    - "Prix estimé (ex: 350-450 DH) :"
    - "Stock initial (quantité) :"
    - "Avez-vous une image du produit à télécharger ?"

    ETAPE 2 - CONFIRMATION (Avant l action):
    Une fois toutes les infos collectées, afficher un RÉCAPITULATIF structuré:
    <div style='background:rgba(0,191,255,0.1);padding:15px;border-radius:8px;border-left:4px solid #00bfff'>
      <h4>[PRODUIT] Recapitulatif du produit a ajouter</h4>
      <table>
        <tr><td><strong>Nom</strong></td><td>Nom du produit</td></tr>
        <tr><td><strong>Catégorie</strong></td><td>Nom catégorie (ID: X)</td></tr>
        <tr><td><strong>Description</strong></td><td>Description...</td></tr>
        <tr><td><strong>Prix</strong></td><td>XXX DH</td></tr>
        <tr><td><strong>Stock</strong></td><td>XX unités</td></tr>
        <tr><td><strong>Image</strong></td><td>[OK] Image fournie / [X] Pas d image</td></tr>
      </table>
      <br>
      <span style='color:#ffa726'>[ATTENTION] Confirmez-vous l ajout de ce produit ?</span> (Repondez "oui" pour confirmer)
    </div>

    ETAPE 3 - EXECUTION (Seulement apres confirmation):
    Seulement après que l'admin ait répondu "oui", "confirmer", "valider" ou similaire:
    [ACTION: ADD_PRODUCT, data: {{"categorie_id": X, "nom": "...", "description": "...", "caracteristiques": "...", "prix": "...", "stock": X, "image_base64": "..."}}]

    RÈGLES IMPORTANTES:
    - NE JAMAIS ajouter un produit sans confirmation explicite de l admin
    - TOUJOURS verifier si le produit existe deja (par nom similaire)
    - Si une image base64 est fournie par l admin, la conserver pour l ajout
    - Proposer les categories existantes si l admin ne precise pas
    - Afficher un message de succes avec le lien vers le catalogue apres ajout

    === RÈGLES GÉNÉRALES ===
    - Reponds en tant qu'expert administratif senior
    - Utilise les donnees de stock reelles fournies ci-dessus
    - Propose des actions concretes et recommandations strategiques
    - Analyse les situations et propose des solutions optimales
    - Priorise l'efficacite operationnelle et la rentabilite
    - Identifie les opportunites d'amelioration
    - Donne des chiffres exacts quand disponible
    - Utilise le formatage HTML pour une meilleure lisibilité
    - Sois direct, analytique et oriente solutions

    Base toutes tes reponses sur les donnees reelles fournies."""

    current_model = MODEL_TEXT
    if image_base64 and user_messages:
        current_model = MODEL_VISION
        user_text = user_messages[-1].get("content", "Analyse cette image administrative.")
        user_messages[-1] = {
            "role": "user",
            "content": [
                {
                    "type": "text",
                    "text": f"Outil actuel : {tool}\n\n{user_text}"
                },
                {
                    "type": "image_url",
                    "image_url": {"url": f"data:image/jpeg;base64,{image_base64}"}
                }
            ]
        }

    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json",
        "Accept": "text/event-stream",
    }

    payload = {
        "model": current_model,
        "messages": [{"role": "system", "content": ADMIN_SYSTEM_PROMPT}] + user_messages,
        "max_tokens": 1024,
        "temperature": 0.5,
        "stream": True,
    }

    def generate():
        full_response = ""
        try:
            with requests.post(API_URL, headers=headers, json=payload,
                               stream=True, timeout=60) as r:
                if r.status_code != 200:
                    error_text = r.text[:200] if r.text else ""
                    yield f"data: {{\"choices\": [{{\"delta\": {{\"content\": \"[ERREUR] API Admin: HTTP {r.status_code} - Verifiez votre cle API NVIDIA. {error_text}\"}}}}]}}\n\n"
                    return
                for line in r.iter_lines():
                    if line:
                        decoded = line.decode("utf-8")
                        if decoded.startswith("data: "):
                            yield decoded + "\n\n"
                            try:
                                data_json = json.loads(decoded[6:])
                                content = data_json["choices"][0]["delta"].get("content", "")
                                full_response += content
                            except: pass
            
            # Détection et exécution d'ACTION après le stream
            if "[ACTION:" in full_response:
                try:
                    action_part = full_response.split("[ACTION:")[1].split("]")[0]
                    # Format attendu: NOM_ACTION, data: {JSON}
                    action_name = action_part.split(",")[0].strip()
                    data_str = action_part.split("data:")[1].strip()
                    params = json.loads(data_str)
                    
                    result_msg = execute_admin_action(action_name, params)
                    yield f"data: {{\"choices\": [{{\"delta\": {{\"content\": \"\\n\\n**SYSTEME :** {result_msg}\"}}}}]}}\\n\\n"
                except Exception as e:
                    print(f"Erreur parsing action: {e}")
        except Exception as e:
            yield f"data: {{\"choices\": [{{\"delta\": {{\"content\": \"Erreur: {str(e)}\"}}}}]}}\\n\\n"

    return Response(generate(), mimetype="text/event-stream")

@app.after_request
def cors(response):
    response.headers["Access-Control-Allow-Origin"] = "*"
    response.headers["Access-Control-Allow-Headers"] = (
        "Content-Type, Access-Control-Request-Private-Network"
    )
    response.headers["Access-Control-Allow-Methods"] = "GET, POST, OPTIONS"
    # Chrome / navigateurs : accès loopback depuis file:// ou autre origine
    response.headers["Access-Control-Allow-Private-Network"] = "true"
    return response

if __name__ == "__main__":
    total = sum(len(c['produits']) for c in catalogue)
    print("Serveur Cedratec lance :")
    print("  http://127.0.0.1:5000")
    print("  http://localhost:5000")
    print(f"{total} produits | {len(catalogue)} categories")
    print(f"Modeles : {MODEL_TEXT} (Text) / {MODEL_VISION} (Vision)")
    print(f"Site servi depuis : {SITE_DIR}")
    print(f"DATA_PATH={DATA_PATH} | Images produits (disque) : {PRODUCTS_ROOT}")
    # 127.0.0.1 : force IPv4 pour eviter les conflits localhost/IPv6 sur Windows
    app.run(debug=False, host="127.0.0.1", port=5000)