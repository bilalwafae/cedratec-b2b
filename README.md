# 🏭 CEDRATEC TRADING — Plateforme B2B Industrielle Intelligente

<div align="center">
  <img src="img/cedratec-logo.png" alt="CEDRATEC Logo" width="200" />
</div>

> Plateforme e-commerce B2B de pointe pour **CEDRATEC TRADING**, spécialiste en fournitures industrielles à Casablanca, Maroc.  
> Une solution complète intégrant catalogue dynamique, devis PDF, e-commerce, tableau de bord administrateur et **assistants IA avancés (NVIDIA LLaMA 3)**.

![Python](https://img.shields.io/badge/Backend-Python_Flask-blue?style=for-the-badge&logo=python)
![SQLite](https://img.shields.io/badge/Database-SQLite-003B57?style=for-the-badge&logo=sqlite)
![HTML/CSS/JS](https://img.shields.io/badge/Frontend-HTML_CSS_JS-E34F26?style=for-the-badge&logo=html5)
![Nvidia](https://img.shields.io/badge/AI-NVIDIA_LLaMA_3-76B900?style=for-the-badge&logo=nvidia)

---

## 📋 Table des matières

1. [🌟 Fonctionnalités Clés](#-fonctionnalités-clés)
2. [🤖 Intelligence Artificielle Intégrée](#-intelligence-artificielle-intégrée)
3. [📁 Architecture du Projet](#-architecture-du-projet)
4. [⚙️ Prérequis & Installation](#-prérequis--installation)
5. [🔑 Configuration de l'API IA](#-configuration-de-lapi-ia)
6. [🚀 Lancement de la Plateforme](#-lancement-de-la-plateforme)
7. [🗄️ Structure de la Base de Données](#-structure-de-la-base-de-données)
8. [🌐 Déploiement](#-déploiement)
9. [🔧 Dépannage](#-dépannage)
10. [📞 Contact & Support](#-contact--support)

---

## 🌟 Fonctionnalités Clés

La plateforme CEDRATEC offre une expérience B2B complète, de la consultation à la commande :

- **🛒 Catalogue Dynamique** : Plus de 130 produits répartis dans 11 catégories industrielles (capteurs, pompes, pneumatique, etc.).
- **📄 Gestion de Devis** : Demande de devis en ligne et générateur de devis PDF professionnels.
- **💳 E-commerce B2B** : Panier d'achat, validation de commande (checkout) et suivi.
- **🔐 Authentification** : Système de connexion et d'inscription pour clients et administrateurs.
- **📊 Dashboard Administrateur** : Gestion des produits, des commandes, des devis et des utilisateurs.
- **💬 Support Intelligent** : Widgets de chat IA intégrés pour assister clients et administrateurs.

---

## 🤖 Intelligence Artificielle Intégrée

L'une des forces majeures de cette plateforme est l'intégration d'agents IA via l'API **NVIDIA** :

### 1. Assistant Client B2B (`chat-ia.html` & Widget)
- **Modèles** : `meta/llama-3.1-70b-instruct` (Texte) & `meta/llama-3.2-11b-vision-instruct` (Vision).
- **Rôle** : Conseiller commercial technique.
- **Fonctionnalité Vision** : Les clients peuvent envoyer la photo d'une pièce industrielle. L'IA l'identifie et recommande le produit correspondant dans le catalogue Cedratec, avec ses caractéristiques et son prix.

### 2. Assistant Administrateur (`chat-ia-admin.html`)
- **Rôle** : Assistant de gestion et d'aide à la décision.
- **Capacités** : 
  - Analyse des ventes, du stock et de la concurrence.
  - **Auto-exécution** : Capable d'exécuter des actions directes sur la base de données après confirmation (ajout de produits avec image, mise à jour des stocks, modification du statut des commandes).
  - Génération de tableaux de bord et de graphiques d'analyse interactifs.

---

## 📁 Architecture du Projet

```text
MultiShop2/
├── 🐍 server.py                     # Serveur Backend (Flask + Proxy API NVIDIA)
├── 🐍 init_db.py                    # Script d'initialisation de la BDD SQLite
├── 🗄️  cedratec.db                  # Base de données
├── 📄 .env.example                  # Template pour les variables d'environnement
├── 📄 requirements.txt              # Dépendances Python
├── 🖥️  LANCER_SITE.bat              # Script de lancement rapide pour Windows
│
├── 🌐 Frontend (HTML)
│   ├── index.html                   # Accueil
│   ├── catalogue.html, produit.html # Catalogue et fiche produit
│   ├── cart_cedratec.html, checkout_cedratec.html # E-commerce
│   ├── devis.html, devis-generator.html           # Devis
│   ├── commandes.html               # Suivi client
│   ├── auth.html                    # Connexion / Inscription
│   ├── admin.html                   # Tableau de bord
│   └── chat-ia.html, chat-ia-admin.html           # Interfaces IA complètes
│
├── 🎨 Assets & Scripts
│   ├── css/                         # Styles (Bootstrap minifié, thèmes custom)
│   ├── js/                          # Logique métier, données statiques et chat-widget
│   ├── img/                         # Ressources graphiques du site
│   └── lib/                         # Bibliothèques externes (OwlCarousel, Animate...)
│
└── 📦 Cedratec_produits/            # Base de données d'images produits (11 catégories)
```

---

## ⚙️ Prérequis & Installation

### 1. Prérequis
- **Python 3.8+** : Requis pour le serveur Flask et l'intégration IA. (Ne pas oublier d'ajouter Python au `PATH` sous Windows).
- **Git** : Pour le contrôle de version.

### 2. Installation Locale

```bash
# 1. Cloner le dépôt
git clone https://github.com/VOTRE_USERNAME/cedratec-b2b.git
cd cedratec-b2b/MultiShop2

# 2. Installer les dépendances Python
pip install -r requirements.txt

# 3. Initialiser la base de données (si non présente)
python init_db.py
```

---

## 🔑 Configuration de l'API IA

Le système requiert une clé API NVIDIA pour faire fonctionner les assistants IA.

1. Créez un compte sur [NVIDIA Build](https://build.nvidia.com/).
2. Générez une **API Key** dans votre tableau de bord.
3. Copiez le fichier `.env.example` vers `.env` :
   ```bash
   cp .env.example .env
   ```
4. Éditez le fichier `.env` pour y ajouter votre clé :
   ```env
   NVIDIA_API_KEY=nvapi-VOTRE_CLE_ICI
   ```

> ⚠️ **Sécurité** : Ne jamais versionner le fichier `.env`. Il est déjà exclu via le `.gitignore`.

---

## 🚀 Lancement de la Plateforme

### Sous Windows
Double-cliquez simplement sur le fichier **`LANCER_SITE.bat`**.

### Via Terminal (Tous OS)
```bash
python server.py
```

Le serveur démarrera sur **http://127.0.0.1:5000**.
- **Frontend / Accueil** : `http://127.0.0.1:5000`
- **Interface Admin** : `http://127.0.0.1:5000/admin.html`
- **Chat Admin** : `http://127.0.0.1:5000/chat-ia-admin.html`

---

## 🗄️ Structure de la Base de Données

La base `cedratec.db` (SQLite) pilote l'application. Ses tables principales sont :

- `categories` : Classification des produits industriels.
- `produits` : Fiches techniques, prix, stock, alertes, liens d'images.
- `utilisateurs` : Gestion des clients et administrateurs (avec rôles et hachage de mot de passe virtuel dans cet environnement local).
- `commandes` & `devis` : Historique transactionnel.

*Un re-déploiement complet des données par défaut peut être effectué en supprimant `cedratec.db` et en exécutant `python init_db.py`.*

---

## 🌐 Déploiement

Pour déployer en production, il est recommandé d'utiliser un serveur WSGI (comme Gunicorn) et un proxy inverse (comme Nginx), car le serveur Flask de développement ne doit pas être exposé publiquement.

```bash
# Exemple avec Gunicorn (Linux)
pip install gunicorn
gunicorn -w 4 -b 0.0.0.0:5000 server:app
```

---

## 🔧 Dépannage

- **Erreur `ModuleNotFoundError`** : Vérifiez que vous avez bien lancé `pip install -r requirements.txt`.
- **Le chat IA ne répond pas** : Assurez-vous d'avoir une clé API valide dans votre fichier `.env` et d'être connecté à Internet.
- **Port 5000 occupé** : Modifiez la dernière ligne de `server.py` pour `port=5001` (ou un autre port libre).
- **Les images produits sont cassées** : Vérifiez l'existence et le contenu du dossier `Cedratec_produits/`.

---

## 📞 Contact & Support

**CEDRATEC TRADING** — Solutions Industrielles B2B
- 📍 **Adresse** : 75 Rue Karatchi, 1er ETG Anfa, Casablanca
- 📧 **Email** : [cedratectrading@outlook.com](mailto:cedratectrading@outlook.com)
- 📞 **Téléphone** : +212 615-475408
- 💬 **WhatsApp** : [Discuter avec nous](https://wa.me/212615475408)

---
*© 2026 CEDRATEC TRADING. Développé pour propulser l'industrie B2B.*
