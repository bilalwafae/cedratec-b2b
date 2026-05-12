-- ============================================================
--  BASE DE DONNÉES CEDRATEC - Catalogue Produits Industriels
--  Devise : Dirham Marocain (DH / MAD)
--  Généré le : 2026-04-11
-- ============================================================

DROP TABLE IF EXISTS produits;
DROP TABLE IF EXISTS categories;

-- ============================================================
--  TABLE DES CATÉGORIES
-- ============================================================
CREATE TABLE categories (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    nom         TEXT    NOT NULL,
    slug        TEXT    NOT NULL UNIQUE,
    description TEXT
);

-- ============================================================
--  TABLE DES PRODUITS
-- ============================================================
CREATE TABLE produits (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,
    categorie_id     INTEGER NOT NULL,
    nom              TEXT    NOT NULL,
    image            TEXT    NOT NULL,
    description      TEXT    NOT NULL,
    caracteristiques TEXT    NOT NULL,
    prix_estime_dh   TEXT    NOT NULL,
    stock            INTEGER DEFAULT 10,
    seuil_alerte     INTEGER DEFAULT 5,
    FOREIGN KEY (categorie_id) REFERENCES categories(id)
);

-- ============================================================
--  TABLE DES UTILISATEURS
-- ============================================================
CREATE TABLE utilisateurs (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    nom         TEXT    NOT NULL,
    email       TEXT    NOT NULL UNIQUE,
    password    TEXT    NOT NULL,
    role        TEXT    DEFAULT 'client',
    active      BOOLEAN DEFAULT 1,
    createdAt   DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
--  TABLE DES COMMANDES
-- ============================================================
CREATE TABLE commandes (
    id          TEXT    PRIMARY KEY,
    userId      INTEGER NOT NULL,
    userName    TEXT    NOT NULL,
    userEmail   TEXT    NOT NULL,
    items       TEXT    NOT NULL, -- JSON string
    statut      TEXT    DEFAULT 'En attente',
    createdAt   DATETIME DEFAULT CURRENT_TIMESTAMP,
    updatedAt   DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (userId) REFERENCES utilisateurs(id)
);

-- ============================================================
--  TABLE DES DEVIS
-- ============================================================
CREATE TABLE devis (
    id          TEXT    PRIMARY KEY,
    userId      INTEGER,
    userName    TEXT    NOT NULL,
    userEmail   TEXT    NOT NULL,
    produits    TEXT    NOT NULL,
    message     TEXT,
    statut      TEXT    DEFAULT 'En attente',
    reponse     TEXT,
    createdAt   DATETIME DEFAULT CURRENT_TIMESTAMP,
    updatedAt   DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
--  INSERTION DES CATÉGORIES
-- ============================================================
INSERT INTO categories (nom, slug, description) VALUES
('Capteurs Industriels',              'capteurs_industriels',    'Capteurs et détecteurs pour l''automatisation industrielle.'),
('Équipements Garage',                'equipements_garage',      'Outillage professionnel pour garages automobiles.'),
('Équipements de Protection',         'equipements_protection',  'EPI et équipements de protection collective.'),
('Graissage & Lubrification',         'graissage_lubrification', 'Produits et systèmes de graissage industriel.'),
('Instruments & Appareils de Mesure', 'instruments_mesure',      'Appareils de mesure de précision tous paramètres.'),
('Nettoyage & Lavage',                'nettoyage_lavage',        'Équipements professionnels de nettoyage et lavage.'),
('Pneumatique',                       'pneumatique',             'Composants et systèmes pneumatiques complets.'),
('Pompes & Filtres',                  'pompes_filtres',          'Gamme complète de pompes industrielles et filtres.'),
('Produits d''emballage & Accessoires','produits_emballage',     'Machines et consommables d''emballage et cerclage.'),
('Robinetterie Industrielle',         'robinetterie_industrielle','Vannes, robinets et compteurs pour fluides industriels.'),
('Balances',                          'balance',                 'Balances électroniques industrielles, commerciales et de laboratoire.');

-- ============================================================
--  CATÉGORIE 1 : CAPTEURS INDUSTRIELS
-- ============================================================
INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh) VALUES

(1,
 'Capteur de Proximité Inductif',
 'Capteur de priximité inductif.jpeg',
 'Capteur de proximité inductif pour la détection sans contact de pièces métalliques dans les systèmes automatisés.',
 'Type : Inductif | Distance de détection : 2–15 mm | Alimentation : 10–30 V DC | Sortie : NPN/PNP | IP67 | Température : -25°C à +70°C',
 '150 – 400 DH'),

(1,
 'Capteur Magnétique',
 'Capteur magnétique.png',
 'Capteur magnétique pour la détection de champs magnétiques et surveillance de position dans les équipements automatisés.',
 'Type : Reed / Hall | Distance : jusqu''à 30 mm | Alimentation : 5–24 V DC | Sortie : NPN/PNP | Boîtier : IP65 | Câble : 2 m',
 '120 – 350 DH'),

(1,
 'Détecteur de Couleur',
 'Detecteur couleur.jpeg',
 'Détecteur optique de couleur pour trier et distinguer des objets selon leur couleur sur les lignes de production.',
 'Plage : 5–20 mm | Détection : RGB | Alimentation : 12–24 V DC | Sortie : NPN/PNP | IP65',
 '400 – 900 DH'),

(1,
 'Détecteur d''Objet',
 'Détecteur d''objet.jpeg',
 'Détecteur optique de présence d''objet à faisceau barrage pour convoyeurs et lignes de production.',
 'Type : Photoélectrique barrage | Portée : jusqu''à 3 m | Alimentation : 12–24 V DC | Temps réponse : < 1 ms | IP65 | Sortie : NPN/PNP',
 '250 – 650 DH'),

(1,
 'Interrupteur de Protection',
 'Interupteur de protection.jpeg',
 'Interrupteur de fin de course pour sécuriser les équipements industriels en cas d''anomalie de position ou ouverture de capot.',
 'Type : Fin de course | Courant max : 6 A | Tension : 250 V AC | Tête : tige rigide ou galet | IP67 | Montage EN standard',
 '100 – 350 DH'),

(1,
 'Capteurs Photoélectriques',
 'capteurs photoélectriques.png',
 'Capteurs photoélectriques infrarouge pour détection à distance de tous types de matériaux, adaptés aux hautes cadences.',
 'Type : Réflexion / barrage / rétroréflexion | Portée : jusqu''à 10 m | Alimentation : 10–30 V DC | Sortie : NPN/PNP | IP67',
 '300 – 1 200 DH');

-- ============================================================
--  CATÉGORIE 2 : ÉQUIPEMENTS GARAGE
-- ============================================================
INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh) VALUES

(2,
 'Chandelle de Sécurité',
 'Chandelle.jpeg',
 'Chandelle hydraulique de sécurité pour maintenir les véhicules soulevés lors des interventions mécaniques.',
 'Capacité : 2–5 t | Hauteur min/max : 280/460 mm | Matériau : acier | Base antidérapante | Norme CE',
 '350 – 700 DH'),

(2,
 'Cric Girafe',
 'Crique girafe.jpeg',
 'Cric à longue portée pour soulever les véhicules à grande garde au sol, 4x4 et tout-terrain.',
 'Capacité : 3 t | Hauteur levée : jusqu''à 1,5 m | Type : crémaillère mécanique | Acier haute résistance | Poids : 5 kg',
 '800 – 1 800 DH'),

(2,
 'Cric à Double Piston',
 'Crique à double piston.jpeg',
 'Cric hydraulique à double piston pour levage rapide et puissant des véhicules légers et utilitaires.',
 'Capacité : 3–5 t | Hauteur min : 135 mm | Hauteur max : 495 mm | Double piston | Roues pivotantes',
 '600 – 1 400 DH'),

(2,
 'Nettoyeur Haute Pression Garage',
 'Néttoyeur haute pression.jpeg',
 'Nettoyeur haute pression compact pour le nettoyage de pièces automobiles, moteurs et surfaces d''atelier.',
 'Pression max : 130 bar | Débit : 350 L/h | Puissance : 1 400 W | Alimentation : 220 V | Lance télescopique incluse',
 '1 800 – 4 500 DH'),

(2,
 'Boulonneuse Pneumatique',
 'boulonneuse pneumatique.png',
 'Boulonneuse à choc pneumatique professionnelle pour le serrage et desserrage rapide des boulons de roues.',
 'Couple max : 1 350 Nm | Carré : 1/2" | Vitesse : 7 000 tr/min | Pression travail : 6,3 bar | Poids : 2,3 kg',
 '1 200 – 2 800 DH'),

(2,
 'Chariot de Visite',
 'chariot de visite.jpg',
 'Chariot mécanicien avec plateau rembourré pour travailler confortablement sous les véhicules.',
 'Plateau : 700x400 mm | Hauteur réglable | Acier + mousse | Capacité : 150 kg | Roulettes 360°',
 '400 – 900 DH'),

(2,
 'Cric de Fosse',
 'cric de fosse.png',
 'Cric hydraulique à longue portée pour utilisation en fosse de visite sous les véhicules.',
 'Capacité : 2–3 t | Course : 300 mm | Plateau articulé | Acier | Vérins hydrauliques doubles',
 '2 500 – 6 000 DH'),

(2,
 'Embout Extracteur de Filtre à Chaîne Double',
 'embout extracteur de filtre à chaîne double.jpeg',
 'Embout extracteur universel à double chaîne pour le démontage de filtres à huile difficiles d''accès.',
 'Type : chaîne double | Carré : 3/8" et 1/2" | Ø filtre : 60–120 mm | Acier traité | Universel toutes marques',
 '200 – 500 DH'),

(2,
 'Extracteur d''Injecteurs de Carburant',
 'extracteur d''injecteurs de carburant.png',
 'Outil spécialisé pour l''extraction des injecteurs diesel et essence encrassés sans endommager la culasse.',
 'Compatible : diesel et essence | Marteau coulissant / pression | Adaptateurs multiples | Acier chromé-vanadium',
 '1 200 – 2 800 DH'),

(2,
 'Extracteur de Roulements',
 'extracteur de roulements.png',
 'Extracteur de roulements mécanique pour le démontage sur arbres et dans les logements.',
 'Type : 2 et 3 bras | Capacité : jusqu''à 150 mm | Acier trempé | Vis centrale traitée | Bras réglables',
 '600 – 1 800 DH'),

(2,
 'Kit d''Extracteur Hydraulique de Moyeux et Roulements',
 'kit d''extracteur hydraulique de moyeux et de roulements.png',
 'Kit complet d''extraction hydraulique pour moyeux de roues, roulements et pièces calées sur arbre.',
 'Force : 10–30 t | Coffret complet + adaptateurs | Pompe manuelle | Acier haute résistance | Norme CE',
 '3 000 – 7 500 DH'),

(2,
 'Kit de Repousse-Piston de Frein Pneumatique',
 'kit de repousse-piston de frein pneumatique.jpg',
 'Kit pneumatique pour repousser les pistons d''étriers de frein lors du remplacement des plaquettes.',
 'Alimentation : air comprimé 6 bar | Adaptateurs universels | Compatible pistons simples/doubles | Coffret inclus',
 '800 – 2 000 DH'),

(2,
 'Mallette à Outils de Mécanique Complète',
 'mallette à outils de mécanique complète.jpeg',
 'Mallette complète d''outils de mécanique pour travaux d''atelier : clés, douilles, tournevis, pinces.',
 'Nombre de pièces : 108–216 | Acier chromé-vanadium | Coffret rigide mousse | Métriques et pouces | Norme DIN',
 '1 800 – 7 000 DH'),

(2,
 'Pince pour Connecteurs de Durites de Carburant',
 'pince pour connecteurs de durites de carburant.png',
 'Pince spéciale pour déverrouiller les raccords rapides de durites de carburant sans endommager les connecteurs.',
 'Type : becs plats | Acier chromé-vanadium | Adaptateurs multiples | Usage : carburant, frein, LVC',
 '250 – 700 DH'),

(2,
 'Pince à Souder par Points Portable',
 'pince à souder par points portable.png',
 'Pince à souder par points pour réparation de carrosserie, fixation de boulons et d''écrous.',
 'Puissance : 1 600–2 500 W | 220 V | Soudure par résistance | Électrodes interchangeables | Câble 2 m',
 '2 500 – 7 000 DH'),

(2,
 'Purgeur de Frein Pneumatique sous Pression',
 'purgeur de frein pneumatique sous pression.jpg',
 'Purgeur de freins pneumatique pour purger le circuit de frein seul, sans aide extérieure.',
 'Alimentation : air comprimé 1–2 bar | Capacité réservoir : 1 L | Raccord universel | Compatible VL et VU',
 '450 – 1 200 DH'),

(2,
 'Rampe de Levage pour Véhicule',
 'rampe de levage pour véhicule.png',
 'Rampe d''accès hydraulique pour soulever un côté du véhicule et faciliter les interventions dessous.',
 'Capacité : 3 t/rampe | Acier peint | Antidérapant | Largeur : 220 mm | Course levée : 400 mm',
 '1 200 – 3 500 DH'),

(2,
 'Rampes de Levage en Plastique',
 'rampes de levage en plastique.jpeg',
 'Rampes de mise en hauteur en plastique pour véhicules à garde au sol réduit. Légères et pratiques.',
 'Capacité : 2 t/rampe | Polypropylène renforcé | Hauteur levée : 100 mm | Antidérapant | Poids : 2 kg/paire',
 '250 – 700 DH'),

(2,
 'Servante d''Atelier',
 'servante d''atelier.png',
 'Servante d''atelier sur roulettes avec tiroirs pour le rangement organisé des outils.',
 'Tiroirs : 7–9 | Capacité : 300 kg | Roulettes : 4 pivotantes (2 freinées) | Acier | Serrure à clé',
 '4 000 – 12 000 DH'),

(2,
 'Testeur d''Injecteurs Diesel',
 'testeur d''injecteurs diesel.jpg',
 'Appareil de test et nettoyage ultrasonique des injecteurs diesel pour vérifier débit et nébulisation.',
 'Compatible : common rail, pompe-injecteurs | Ultrasons : 40 kHz | 220 V | Affichage digital | Kit raccords inclus',
 '2 000 – 5 500 DH'),

(2,
 'Testeur de Liquide de Frein',
 'testeur de liquide de frein.jpg',
 'Testeur électronique portable du point d''ébullition du liquide de frein avec indicateur LED.',
 'Mesure : 140–280°C | Compatible : DOT 3, DOT 4, DOT 5.1 | LED : OK/Attention/Changer | Pile 9V | Poids : 80 g',
 '200 – 600 DH'),

(2,
 'Tréteau de Carrossier Rotatif',
 'tréteau de carrossier rotatif.png',
 'Tréteau rotatif pour carrosserie permettant de faire pivoter un élément à 360° pour travailler toutes faces.',
 'Capacité : 150 kg | Rotation : 360° | Acier peint | Hauteur ajustable | Base stabilisatrice',
 '1 500 – 4 000 DH');

-- ============================================================
--  CATÉGORIE 3 : ÉQUIPEMENTS DE PROTECTION
-- ============================================================
INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh) VALUES

(3,
 'Barrière Pliable',
 'Bariere pliable.png',
 'Barrière de sécurité pliable pour délimiter les zones dangereuses sur chantiers et espaces industriels.',
 'Matériau : PEHD ou acier galvanisé | Hauteur : 1 m | Longueur : 2 m | Emboîtable | Couleur : jaune/noir',
 '200 – 500 DH/unité'),

(3,
 'Barrière Automatique',
 'Barière automatique.jpeg',
 'Barrière levante automatique pour le contrôle d''accès des véhicules sur parkings et sites industriels.',
 'Bras : 3–6 m | Levée : 3–6 s | Alimentation : 220 V | Commande : télécommande | IP44 | Moteur : 200 W',
 '6 000 – 20 000 DH'),

(3,
 'Brassard Réfléchissant',
 'Brassard.jpeg',
 'Brassard de signalisation réfléchissant pour une visibilité optimale en conditions de faible luminosité.',
 'Matériau : tissu + bande rétroréfléchissante | Réglable | Couleur : jaune fluo | Norme EN 471 | Lavable',
 '25 – 70 DH'),

(3,
 'Chaussure de Sécurité',
 'Chaussure de sécurité.jpeg',
 'Chaussure de sécurité professionnelle avec embout métallique et semelle antipercée.',
 'Norme : EN ISO 20345 S3 SRC | Embout : acier 200 J | Semelle antipercée | Antistatique | Tailles : 38–47',
 '350 – 900 DH'),

(3,
 'Cône de Sécurité',
 'Cône de sécurité.png',
 'Cône de balisage en PVC souple pour la signalisation des zones de travaux et zones dangereuses.',
 'Hauteur : 50 ou 75 cm | PVC recyclé haute résistance | 2 bandes réfléchissantes | Poids : 1,5 kg | Empilable',
 '60 – 150 DH/unité'),

(3,
 'Gant Anti-Chaleur',
 'Gant anti chaleur.png',
 'Gant de protection thermique pour manipulation d''objets chauds en soudure, fonderies et fours industriels.',
 'Résistance : jusqu''à 500°C | Matériau : Kevlar/para-aramide | Longueur : 35 cm | Norme : EN 407',
 '150 – 550 DH/paire'),

(3,
 'Gant Anti-Coupure',
 'Gant anti coupure.jpeg',
 'Gant de protection contre les coupures pour industries de transformation, verrerie et métallurgie.',
 'Niveau : ANSI A4 / EN 388 niv.4 | HPPE + fibre de verre | Revêtement PU | Lavable | Tailles : S à XL',
 '120 – 350 DH/paire'),

(3,
 'Gant Chaudronnier',
 'Gant chaudronier.jpeg',
 'Gant en cuir épais pour chaudronnerie, métallurgie et soudage léger, contre chocs et projections.',
 'Matériau : cuir pleine fleur | Longueur : 35 cm | Coutures renforcées | Norme : EN 388 / EN 407',
 '100 – 300 DH/paire'),

(3,
 'Gant Chimique',
 'Gant chimique.jpeg',
 'Gant de protection chimique en nitrile ou néoprène pour manipulation de produits corrosifs et solvants.',
 'Matériau : nitrile/néoprène | Épaisseur : 0,4 mm | Longueur : 30–45 cm | Norme : EN 374',
 '65 – 200 DH/paire'),

(3,
 'Gant en Cuir Souple',
 'Gant en cuir souple.jpeg',
 'Gant de travail en cuir souple pour manutention générale contre les abrasions.',
 'Cuir pleine fleur souple | Doublure jersey coton | Norme : EN 388 2121 | Tailles : S à XL',
 '50 – 150 DH/paire'),

(3,
 'Gant Mécanique',
 'Gant mécanique.jpeg',
 'Gant de mécanique avec renforcements aux zones d''usure pour travaux sous véhicules et ateliers.',
 'Synthétique + néoprène | Renforts paume/doigts | Norme : EN 388 | Taille : M à XXL | Respirant',
 '55 – 170 DH/paire'),

(3,
 'Gant Nitrile',
 'Gant nitril.jpeg',
 'Gant jetable en nitrile sans latex pour protection chimique légère et hygiène en industrie.',
 'Nitrile sans latex | Épaisseur : 0,1 mm | Longueur : 24 cm | Ambidextre | Boîte 100 pcs | Certifié EN 455',
 '200 – 450 DH/boîte 100'),

(3,
 'Gilet de Sécurité',
 'Gilet de securité.jpeg',
 'Gilet haute visibilité pour travailleurs exposés à la circulation ou zones de travaux.',
 'Polyester maille | 2 bandes rétroréfléchissantes | Tailles : M à 3XL | Norme EN ISO 20471 classe 2',
 '65 – 200 DH'),

(3,
 'Lunettes de Protection',
 'Lunettes de protection.png',
 'Lunettes de protection contre les projections de particules, éclats et UV.',
 'Norme : EN 166/EN 170 | Monture polycarbonate | Anti-rayures, anti-buée | Protection UV 400 nm | 35 g',
 '50 – 250 DH'),

(3,
 'Masque Visage sans Filtre',
 'Masque visage sans filtre.jpeg',
 'Écran facial complet pour protection du visage contre les projections et éclaboussures.',
 'Polycarbonate | Champ de vision : 180° | Bandeau réglable | Norme : EN 166 | Compatible casque',
 '120 – 400 DH'),

(3,
 'Masque à Filtre',
 'Masque à filtre.jpeg',
 'Demi-masque respiratoire avec filtre anti-poussières et vapeurs chimiques.',
 'Norme : EN 140 + filtres EN 141/143 | Filtres A2P3 | Soupape expiratoire | Taille : M/L',
 '200 – 650 DH'),

(3,
 'Panneau No Parking',
 'No parking.jpeg',
 'Panneau d''interdiction de stationnement pour zones réservées sur sites industriels.',
 'Matériau : aluminium ou PVC rigide | Dimensions : 30x40 cm | Impression UV | Fixation : vis ou adhésif',
 '40 – 160 DH');

-- ============================================================
--  CATÉGORIE 4 : GRAISSAGE & LUBRIFICATION
-- ============================================================
INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh) VALUES

(4,
 'Graisse Ambrée Multi-Usage',
 'graisse_ambrée.png',
 'Graisse lubrifiante ambrée multi-usage à base de lithium pour roulements, articulations et pièces mécaniques.',
 'Base : savon de lithium | NLGI : 2 | Température : -20°C à +130°C | Conditionnement : cartouche 400 g / seau 1–18 kg',
 '120 – 950 DH'),

(4,
 'Lubrifiants Industriels',
 'lubrifiants.jpg',
 'Gamme de lubrifiants industriels haute performance pour engrenages, compresseurs, turbines et circuits hydrauliques.',
 'Viscosité : ISO VG 32–680 | Base : minérale ou synthétique | Applications : hydraulique, engrenages, chaînes | 1–200 L',
 '250 – 7 000 DH'),

(4,
 'Pompe à Graisse Pneumatique',
 'pompes_à_graissses.png',
 'Pompe à graisse pneumatique professionnelle pour graissage automatisé de machines industrielles.',
 'Alimentation : air comprimé 6 bar | Rapport pression : 50:1 | Débit : 400 g/min | Fûts 12–25 kg | Pistol + flexible inclus',
 '1 400 – 4 500 DH');

-- ============================================================
--  CATÉGORIE 5 : INSTRUMENTS & APPAREILS DE MESURE
-- ============================================================
INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh) VALUES

(5,
 'LCR-Mètre Portable avec Mémoire',
 'LCR métre portable avec mémoire.png',
 'LCR-mètre numérique portable pour mesure d''inductances (L), capacités (C) et résistances (R) dans les composants électroniques.',
 'Mesures : L, C, R, Q, D, θ | Fréquences : 100 Hz–100 kHz | Mémoire : 100–500 mesures | LCD rétroéclairé',
 '1 800 – 5 500 DH'),

(5,
 'Luxmètre Numérique',
 'Luxmètre Numérique.png',
 'Luxmètre numérique portable pour mesurer l''éclairement lumineux conformément aux normes d''éclairage.',
 'Plage : 0,1–200 000 lux | Résolution : 0,1 lux | Précision : ±3% | Photodiode silicium | Mémoire MAX/MIN',
 '950 – 2 800 DH'),

(5,
 'Appareil Multifonctions 4 Mesures d''Environnement',
 'Multifonctions 4 Mesures d''environnements.png',
 'Appareil mesurant simultanément température, humidité, lumière et vitesse du vent pour audits environnementaux.',
 'Paramètres : Temp, HR%, Lux, Vent | Plage temp : -20 à +70°C | LCD | Mémoire données | Pile AA',
 '1 400 – 3 600 DH'),

(5,
 'Multimètre Digital',
 'Multimétre digital.png',
 'Multimètre numérique compact pour mesures de tension, courant, résistance et continuité.',
 'Mesures : V AC/DC, A AC/DC, Ω, Diode, Continuité | Tension : 0–600 V | CAT III 600 V | Autorange',
 '280 – 950 DH'),

(5,
 'Pince Ampèremétrique',
 'Pince Ampèremétrique.png',
 'Pince ampèremétrique numérique True RMS pour mesure du courant alternatif sans coupure du circuit.',
 'Courant AC : jusqu''à 1 000 A | Tension AC/DC : 600 V | Jaw : Ø 55 mm | LCD 6 000 pts | CAT III 600 V | True RMS',
 '650 – 2 000 DH'),

(5,
 'Thermomètre Infrarouge 1600°C',
 'Thermomètre infrarouge 1600°C.png',
 'Thermomètre infrarouge haute température jusqu''à 1 600°C pour fours, fonderies et métallurgie.',
 'Plage : -50°C à +1 600°C | Précision : ±1,5% | Ratio D:S : 50:1 | Émissivité réglable | Double laser | IP54',
 '2 000 – 6 000 DH'),

(5,
 'Thermomètre Infrarouge Standard',
 'Thermomètre infrarouge.png',
 'Thermomètre infrarouge portable pour mesure rapide de surface sans contact en maintenance et HVAC.',
 'Plage : -50°C à +550°C | Précision : ±1,5°C | Ratio D:S : 12:1 | Pointeur laser | Alarme haute/basse',
 '480 – 1 500 DH'),

(5,
 'Anémomètre Numérique UT363',
 'anémomètre numérique modèle UT363.png',
 'Anémomètre numérique compact pour mesurer la vitesse du vent, le débit d''air et la température en HVAC.',
 'Plage : 0–30 m/s | Unités : m/s, km/h, ft/s, knots, mph | Température : -10 à +45°C | MAX/MIN/Moy',
 '650 – 1 800 DH'),

(5,
 'Caméra Thermique',
 'caméra thermique.png',
 'Caméra thermique infrarouge pour inspection non destructive, ponts thermiques et surcharges électriques.',
 'Résolution : 160x120 ou 320x240 px | Plage : -20 à +400°C | Précision : ±2°C | Écran 3,5" | Carte SD | IP54',
 '7 500 – 28 000 DH'),

(5,
 'Sonomètre Numérique (dB-Mètre)',
 'db_Métres Numériques.png',
 'Sonomètre numérique pour mesure du niveau de bruit dans les environnements industriels.',
 'Plage : 30–130 dB | Précision : ±1,5 dB | Pondération A et C | LCD 4 digits | Mémoire MAX/MIN | IEC 61672 classe 2',
 '800 – 2 500 DH'),

(5,
 'Multimètre Numérique Avancé',
 'multimétre Nmérique.png',
 'Multimètre numérique avancé avec True RMS, capacité, fréquence et température.',
 'True RMS | Mesures : V, A, Ω, C, Hz, Temp | CAT IV 600 V | 6 000 pts | Rétroéclairage | Maintien données',
 '950 – 2 800 DH'),

(5,
 'Pied à Coulisse Numérique',
 'pied à coulisse numérique.jpeg',
 'Pied à coulisse numérique en acier inoxydable pour mesures externes, internes et de profondeur.',
 'Plage : 0–150 mm | Résolution : 0,01 mm | Précision : ±0,03 mm | Acier inox | LCD | IP54',
 '350 – 950 DH'),

(5,
 'Règles Plates en Acier Inoxydable',
 'règles plates en acier inoxydable.jpeg',
 'Règles de précision en acier inoxydable pour mesures linéaires en usinage et métrologie.',
 'Longueurs : 150, 300, 500, 1 000 mm | Acier inox trempé | Graduation mm et pouces | Classe 1',
 '120 – 480 DH'),

(5,
 'Réfractomètre Portable',
 'réfractomètre portable.jpeg',
 'Réfractomètre portable pour mesurer la concentration de solutions (huiles de coupe, antigel, alcool).',
 'Type : optique ou numérique | Plage Brix : 0–90° | Précision : ±0,2% | ATC automatique | Étanche',
 '280 – 1 200 DH'),

(5,
 'Thermo-Hygromètre Numérique Portable',
 'thermo-hygromètre Numérique.jpeg',
 'Thermo-hygromètre numérique de poche pour mesure simultanée de température et d''humidité relative.',
 'Temp : -20 à +60°C | HR : 10–99% | Précision temp : ±0,5°C | Précision HR : ±3% | Alarme | Pile AAA',
 '200 – 650 DH'),

(5,
 'Thermo-Hygromètre Mural',
 'thermo-hygromètre.jpeg',
 'Thermo-hygromètre mural pour surveillance permanente des conditions climatiques d''entrepôts.',
 'Temp : 0 à +50°C | HR : 20–99% | LCD large | Mémoire MAX/MIN | Horloge intégrée | Montage mural',
 '120 – 400 DH'),

(5,
 'Thermomètre Infrarouge UT301A+',
 'thermomètre infrarouge UT301A+.png',
 'Thermomètre infrarouge UNI-T UT301A+ de haute précision avec double pointeur laser.',
 'Plage : -32°C à +650°C | Ratio D:S : 12:1 | Précision : ±1% | Double laser | Émissivité réglable | Alarme',
 '720 – 1 900 DH');

-- ============================================================
--  CATÉGORIE 6 : NETTOYAGE & LAVAGE
-- ============================================================
INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh) VALUES

(6,
 'Aspirateur Eau et Poussières Industriel',
 'aspirateur eau et poussières industriel.png',
 'Aspirateur industriel 3-en-1 eau/poussières/copeaux pour ateliers et usines. Grande capacité.',
 'Cuve : 30–80 L | Puissance : 1 200–2 400 W | Filtration HEPA H14 | Débit : 3 500 L/min | 220 V',
 '2 800 – 7 500 DH'),

(6,
 'Aspirateur Eau et Poussières Compact',
 'aspirateur eau et poussières.png',
 'Aspirateur eau et poussières compact pour petits ateliers et postes de travail.',
 'Cuve : 15–20 L | Puissance : 1 000 W | Filtre lavable | Tuyau Ø 32 mm | 220 V | Poids : 7 kg',
 '950 – 2 400 DH'),

(6,
 'Chariot de Lavage Double Seau Professionnel',
 'chariot de lavage à double seau (2).png',
 'Chariot de lavage professionnel double seau avec presse et essoreur pour industrie et grande surface.',
 'Volume : 2x20 L | Essorage : pression ou pédale | Polypropylène | Roulettes dont 2 freinées | Manche inclus',
 '650 – 1 800 DH'),

(6,
 'Chariot de Lavage Double Seau Standard',
 'chariot de lavage à double seau.png',
 'Chariot de ménage double seau économique pour nettoyage quotidien des sols professionnels.',
 'Volume : 2x15 L | Essoreur à grille | PP | Roulettes 360° | Compatible serpillière plate et franges',
 '450 – 1 100 DH'),

(6,
 'Chariot de Ménage Multifonction',
 'chariot de ménage multifonction.png',
 'Chariot multifonction avec sac à déchets, plateau, seau et porte-accessoires pour agents d''entretien.',
 'Équipements : seau 25 L + sac 60 L + plateau + porte-balai | Acier peint + PP | Roulettes silencieuses',
 '950 – 2 200 DH'),

(6,
 'Cuve à Mousse Inox',
 'cuve à mousse inox.png',
 'Cuve de production de mousse en inox pour nettoyage par projection dans les industries agroalimentaires.',
 'Volume : 25–100 L | Inox 304 | Pression : 2–6 bar | Raccord : 1/2" BSP | Compatible détergents acides/alcalins',
 '2 000 – 6 000 DH'),

(6,
 'Nettoyeur Haute Pression Professionnel',
 'nettoyeur haute pression professionnel.png',
 'Nettoyeur haute pression professionnel pour décrassage intensif de machines, véhicules et sols industriels.',
 'Pression max : 180 bar | Débit : 450 L/h | Puissance : 2 800 W | 220 V | Lance rotative | Réservoir détergent 1,5 L',
 '4 500 – 9 500 DH'),

(6,
 'Nettoyeur Haute Pression Standard',
 'nettoyeur haute pression.png',
 'Nettoyeur haute pression polyvalent compact pour usage semi-professionnel.',
 'Pression max : 130 bar | Débit : 380 L/h | Puissance : 1 600 W | 220 V | Tuyau 5 m | Poids : 10 kg',
 '2 200 – 5 200 DH'),

(6,
 'Poste de Nettoyage Mural',
 'poste de nettoyage mural.webp',
 'Station de nettoyage murale avec distributeur de savon, brosse et rinçage pour entrées d''usine.',
 'Matériau : inox 304 ou ABS | Distributeur savon + brosserie + rinçage | Raccord eau : 1/2" BSP | Montage mural',
 '1 200 – 3 600 DH'),

(6,
 'Souffleur Électrique Portable',
 'souffleur électrique portable.png',
 'Souffleur électrique portable pour séchage rapide et élimination de copeaux et poussières sur postes de travail.',
 'Puissance : 550–750 W | 18 000 tr/min | Débit : 2,5 m³/min | 220 V | Buse articulée | Poids : 1,2 kg',
 '480 – 1 300 DH');

-- ============================================================
--  CATÉGORIE 7 : PNEUMATIQUE
-- ============================================================
INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh) VALUES

(7,
 'Actionneur Pneumatique',
 'ACTIONNEUR PNEUMATIQUE.png',
 'Actionneur pneumatique rotatif ou linéaire pour commander des vannes et mécanismes industriels.',
 'Type : simple ou double effet | Pression : 4–8 bar | Couple : 10–5 000 Nm | Rotation : 90°/180° | Aluminium | IP67',
 '480 – 7 000 DH'),

(7,
 'Distributeur Pneumatique',
 'DISTRIBUTEUR PNEUMATIQUE.png',
 'Distributeur pneumatique électropneumatique ou manuel pour contrôle du flux d''air dans les circuits.',
 'Type : 3/2, 4/2, 5/2, 5/3 voies | Commande : solénoïde 24V/220V ou manuelle | Débit : 200–1 000 NL/min | IP65',
 '360 – 2 800 DH'),

(7,
 'Filtre Régulateur à Air Comprimé',
 'FILTRE REGULATEUR A AIR COMPRIME.png',
 'Unité de traitement d''air combinant filtration et régulation de pression pour protéger les équipements.',
 'Filtration : 5–40 µm | Pression entrée : 0–16 bar | Sortie réglable : 0,5–10 bar | Manomètre intégré',
 '400 – 1 800 DH'),

(7,
 'Raccord Rapide Pneumatique',
 'RACCORD RAPIDE PNEUMATIQUE.png',
 'Raccord rapide push-in pour connexion/déconnexion instantanée de tuyaux pneumatiques sans outil.',
 'Ø tuyau : 4, 6, 8, 10, 12 mm | Laiton ou acier zingué | Pression max : 10 bar | Filetage BSP ou NPT',
 '12 – 65 DH/pièce'),

(7,
 'Raccord Tournant Pneumatique',
 'RACCORD TOURNANT.png',
 'Raccord tournant permettant une rotation libre à 360° du tuyau pour éviter les torsions.',
 'Pression max : 10 bar | Rotation : 360° | Acier ou laiton chromé | Filetage : 1/8" à 1/2" BSP',
 '120 – 520 DH'),

(7,
 'Régulateur de Pression Pneumatique',
 'REGULATEUR DE PRESSION PNEUMATIQUE.png',
 'Régulateur de pression pneumatique pour maintenir une pression constante en sortie.',
 'Pression entrée max : 16 bar | Sortie : 0,05–10 bar | Manomètre intégré | Filetage 1/4" à 1" BSP | 5 000 NL/min',
 '240 – 1 200 DH'),

(7,
 'Raccord Coudé à Filetage Mâle',
 'Raccord coudé a filtage male.jpeg',
 'Raccord coudé 90° à filetage mâle pour changement de direction dans les circuits pneumatiques.',
 'Angle : 90° | Ø tuyau : 6–12 mm | Filetage : M5 à 1/2" BSP | Laiton nickelé | Pression max : 10 bar',
 '16 – 72 DH/pièce'),

(7,
 'Raccord Droit Mâle Fileté 10mm',
 'Raccord droit male fileté 10mm.jpg',
 'Raccord droit push-in à filetage mâle pour raccordement de tuyaux 10 mm sur équipements filetés.',
 'Ø tuyau : 10 mm | Filetage : 1/8" ou 1/4" BSP | Laiton | Pression max : 10 bar | Montage push-in',
 '20 – 56 DH/pièce'),

(7,
 'Raccord en T Pneumatique',
 'Raccord en T.jpeg',
 'Raccord en T pour division ou réunification de deux flux d''air comprimé.',
 'Ø tuyau : 4, 6, 8, 10 mm | Plastique ou laiton | Pression max : 8 bar | Montage push-in',
 '12 – 40 DH/pièce'),

(7,
 'Raccords Instantanés (Jeu)',
 'Raccords instantanés.png',
 'Jeu de raccords instantanés pour connexion rapide d''outils pneumatiques à un réseau.',
 'Type : mâle + femelle 1/4" BSP | Acier zingué | Pression max : 12 bar | Débit : 250 NL/min | Anti-déconnexion',
 '65 – 200 DH/jeu'),

(7,
 'Tuyau Pneumatique',
 'TUYAU PNEUMATIQUE.png',
 'Tuyau pneumatique flexible pour distribution d''air comprimé, résistant aux huiles et UV.',
 'Matériau : polyuréthane ou polyamide | Ø : 4x6, 6x8, 8x12, 10x14 mm | Pression max : 10–16 bar | Temp : -40 à +70°C',
 '7 – 28 DH/m'),

(7,
 'Vanne à Piston Siège Incliné Pneumatique',
 'VANNE À PISTON À SIÈGE INCLINÉ À COMMANDE PNEUMATIQUE.png',
 'Vanne à piston commandée pneumatiquement pour régulation de fluides chauds, vapeurs et liquides corrosifs.',
 'Corps : inox / fonte | DN : 15–100 mm | PN : jusqu''à 40 bar | Température : -10 à +220°C | Norme EN 13709',
 '2 000 – 9 500 DH'),

(7,
 'Vérin Pneumatique',
 'VERIN PNEUMATIQUE.png',
 'Vérin pneumatique linéaire simple ou double effet pour déplacement, serrage et positionnement.',
 'ISO 15552 / ISO 6432 | Alésage : 12–125 mm | Course : 10–1 000 mm | Pression : 1–10 bar | Aluminium anodisé',
 '280 – 3 600 DH'),

(7,
 'Raccord Pneumatique Coudé',
 'raccord pneumatique coudé.jpg',
 'Raccord push-in coudé 90° pour tuyaux pneumatiques en espaces contraints.',
 'Ø tuyau : 4–12 mm | Angle : 90° | POM + laiton | Pression max : 10 bar | Déconnexion par bague',
 '16 – 56 DH/pièce'),

(7,
 'Raccord Pneumatique Droit',
 'raccord pneumatique droit.jpg',
 'Raccord push-in droit pour connexion de tuyaux pneumatiques aux blocs de distribution.',
 'Ø tuyau : 4–12 mm | Laiton / POM | Pression max : 10 bar | Montage sans outil',
 '12 – 44 DH/pièce');

-- ============================================================
--  CATÉGORIE 8 : POMPES & FILTRES
-- ============================================================
INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh) VALUES

(8,
 'Adoucisseur d''Eau',
 'Adocisseur eau.jpeg',
 'Adoucisseur d''eau automatique par échange ionique pour réduire la dureté et protéger les équipements du tartre.',
 'Capacité résine : 15–100 L | Dureté traitée : jusqu''à 50 °TH | Débit : 0,5–3 m³/h | Régénération auto | 220 V',
 '3 600 – 14 500 DH'),

(8,
 'Filtre pour Irrigation',
 'Filtre Irrigation.jpeg',
 'Filtre à tamis ou disques pour réseaux d''irrigation protégeant les goutteurs des particules.',
 'Filtration : 80–200 mesh | DN : 3/4" à 2" | Pression max : 10 bar | Corps : PP + inox | Nettoyage manuel ou auto',
 '200 – 1 200 DH'),

(8,
 'Filtre à Sable',
 'Filtre Sable.jpeg',
 'Filtre à sable sous pression pour élimination des matières en suspension dans l''eau industrielle et piscines.',
 'Ø cuve : 500–1 200 mm | Débit : 5–50 m³/h | Fibre de verre ou acier | Pression max : 6 bar | Vanne multivoie 6 positions',
 '2 000 – 12 000 DH'),

(8,
 'Filtres Hydrauliques',
 'Filtres hydrauliques.png',
 'Filtres hydrauliques haute performance pour circuits oléohydrauliques et machines-outils.',
 'Micronage : 3, 6, 10, 25 µm | Pression : 21–420 bar | Corps : acier ou aluminium | Indicateur colmatage',
 '360 – 2 800 DH'),

(8,
 'Groupe Motopompe à Fuel',
 'GROUPE MOTOPOMPE A FUEL.png',
 'Groupe motopompe thermique pour transfert de gasoil et fuels sur sites sans alimentation électrique.',
 'Débit : 50–500 L/min | Moteur : essence ou diesel 4–12 CV | Pompe centrifuge ou engrenages | Pression : 6 bar',
 '6 800 – 22 500 DH'),

(8,
 'Pompe à Fuel avec Régulateur de Pression',
 'POMPE A FUEL AVEC REGULATEUR DE PRESSION.png',
 'Pompe électrique de transfert de carburant avec régulateur de pression intégré.',
 'Débit : 40–100 L/min | Pression sortie : 1–6 bar ajustable | 220 V | Corps : fonte ou inox | Moteur sans étincelles',
 '2 800 – 7 500 DH'),

(8,
 'Pompe Multicellulaire Verticale',
 'POMPE MULTICELLULAIRE VERTICALE.png',
 'Pompe centrifuge multicellulaire verticale haute pression pour alimentation en eau et surpression.',
 'Débit : 2–30 m³/h | HMT : 30–200 m | Puissance : 0,37–22 kW | Inox 304/316 | Température : 0 à +90°C',
 '4 500 – 28 000 DH'),

(8,
 'Pompes Axiales',
 'POMPES AXIALES.png',
 'Pompes axiales à hélice pour grands débits à faible pression en irrigation, drainage et traitement des eaux.',
 'Débit : 100–5 000 m³/h | HMT : 1–12 m | Rendement : jusqu''à 85% | Corps : fonte / inox | Temp max : +80°C',
 '12 000 – 72 000 DH'),

(8,
 'Pompes en Ligne',
 'POMPES EN LIGNE.png',
 'Pompes centrifuges en ligne pour circulation de fluides en chauffage, climatisation et circuits industriels.',
 'Débit : 1–80 m³/h | HMT : 5–40 m | Corps : fonte/inox | Bride EN 1092-2 | Moteur IEC | IP55',
 '3 600 – 20 000 DH'),

(8,
 'Pompes à Plan de Joint Simple & Double Étage',
 'POMPES À PLAN DE JOINT SIMPLE & DOUBLE ÉTAGE.png',
 'Pompes centrifuges industrielles à plan de joint pour produits chimiques, pétroliers et alimentaires.',
 'Débit : 5–500 m³/h | HMT : jusqu''à 200 m | Corps : fonte/acier/inox | Norme ISO 2858 / EN 733 | ATEX disponible',
 '9 500 – 52 000 DH'),

(8,
 'Pompe Immergée',
 'Pompe Emmergée.jpeg',
 'Pompe submersible électrique pour pompage d''eau de puits profonds, cuves et réservoirs.',
 'Débit : 2–20 m³/h | HMT : 20–150 m | Puissance : 0,37–7,5 kW | Ø 4" à 8" | Inox 304 | Câble immergeable',
 '2 800 – 14 500 DH'),

(8,
 'Pompe Centrifuge Multicellulaire',
 'Pompe centrifugé multicéllulaire.jpeg',
 'Pompe centrifuge multicellulaire horizontale pour surpression, lavage haute pression et alimentation en eau.',
 'Débit : 1–15 m³/h | HMT : 20–180 m | Puissance : 0,37–5,5 kW | Inox 304 | Temp : jusqu''à +90°C',
 '2 200 – 11 000 DH'),

(8,
 'Pompe Centrifuge Simple',
 'Pompe centrifugée simple.jpeg',
 'Pompe centrifuge monocellulaire pour le transfert de liquides propres en réseaux d''eau.',
 'Débit : 1–100 m³/h | HMT : 5–50 m | Corps : fonte ou inox | Température : 0 à +60°C | Moteur 2 ou 4 pôles',
 '950 – 5 200 DH'),

(8,
 'Pompe de Circulation',
 'Pompe de circulation.png',
 'Pompe de circulation en ligne pour chauffage central, climatisation et circuits de refroidissement.',
 'Débit : 0,5–20 m³/h | HMT : 2–15 m | Puissance : 25–750 W | Corps : fonte ou bronze | 3 vitesses | Raccord 25–50 mm',
 '1 400 – 6 000 DH'),

(8,
 'Pompe de Transfert Gasoil',
 'Pompe de transfert gasoil.jpeg',
 'Pompe électrique de transfert de gasoil, kérosène et fioul léger pour groupes électrogènes et chaudières.',
 'Débit : 40–100 L/min | Pression : 2–5 bar | 220 V | Corps : aluminium / fonte | Compteur intégré | Antigoutte',
 '1 800 – 6 000 DH'),

(8,
 'Pompe de Piscine',
 'Pompe picine.jpeg',
 'Pompe de filtration pour piscine résidentielle et collective assurant circulation et filtration.',
 'Débit : 6–20 m³/h | HMT : 8–15 m | Puissance : 0,55–1,5 kW | Pré-filtre intégré | Corps PP | IP55',
 '950 – 3 200 DH'),

(8,
 'Pompe Vide-Cave',
 'Pompe vide cave.jpeg',
 'Pompe submersible pour évacuation d''eaux usées claires en sous-sol, chantier et cave inondée.',
 'Débit max : 6 m³/h | Hauteur refoulement : 5 m | Passage solides : 10 mm | 400 W | Flotteur automatique',
 '650 – 2 200 DH'),

(8,
 'Pompe à Membrane',
 'Pompes à membrane.jpeg',
 'Pompe à membrane pneumatique (AODD) pour transfert de liquides visqueux, abrasifs ou chimiques.',
 'Alimentation : air 4–8 bar | Débit : 15–200 L/min | Corps : aluminium, PP, inox | Membranes : EPDM/Viton/PTFE | ATEX',
 '2 800 – 14 500 DH'),

(8,
 'Porte-Filtre à Cartouche',
 'Porte filtre.jpeg',
 'Porte-filtre à cartouche simple ou multiple pour filtration fine des liquides propres.',
 'Pression max : 10 bar | DN : 1/2" à 2" | Corps : PP ou inox 304 | Cartouche 5" ou 10" | Joints EPDM ou silicone',
 '280 – 1 400 DH'),

(8,
 'Pompe Série GEM Centrifuge',
 'SÉRIE GEM.png',
 'Pompe centrifuge série GEM pour applications industrielles exigeantes : irrigation, BTP et industrie chimique.',
 'Débit : 5–200 m³/h | HMT : 10–120 m | Corps : fonte GG25 ou inox | Garniture mécanique | Bridage EN1092',
 '6 000 – 36 000 DH');

-- ============================================================
--  CATÉGORIE 9 : PRODUITS D'EMBALLAGE & ACCESSOIRES
-- ============================================================
INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh) VALUES

(9,
 'Cercleuse Manuelle pour Feuillard Métallique',
 'Cercleuse manuelle pour feuillard métalique.jpeg',
 'Cercleuse manuelle combinée tension-scellement pour feuillard métallique. Palettes, colis et charges lourdes.',
 'Largeur feuillard : 13–19 mm | Scellement par agrafes | Tension max : 2 000 N | Poids : 2,5 kg',
 '680 – 1 600 DH'),

(9,
 'Cercleuse Pneumatique pour Feuillard Métallique',
 'Cercleuse pneumatique peur feuillard métalique.jpeg',
 'Cercleuse pneumatique automatique pour feuillard métallique haute résistance à cadence élevée.',
 'Largeur : 13–19 mm | Pression : 6–8 bar | Tension : jusqu''à 4 500 N | Scellement friction auto | > 500 cerclages/jour',
 '2 800 – 7 000 DH'),

(9,
 'Cercleuse Pneumatique Plastique',
 'Cercleuse pneumatique.png',
 'Cercleuse pneumatique professionnelle pour feuillard plastique PP et PET, cerclage rapide de palettes.',
 'Largeur : 12–16 mm | Pression air : 5–7 bar | Tension : 1 500–3 500 N | Scellement friction-soudure | 2,8 kg',
 '2 200 – 6 000 DH'),

(9,
 'Cercleuse Manuelle Combinée',
 'cercleuse manuelle combinée.png',
 'Outil de cerclage manuel combinant tension et scellement à agrafe en un seul appareil.',
 'Feuillard : PP/PET | Largeur : 9–16 mm | Tension max : 1 200 N | Poids : 1,8 kg | Faible à moyen volume',
 '480 – 1 200 DH'),

(9,
 'Cercleuse Électrique Portative',
 'cercleuse électrique portative.png',
 'Cercleuse électrique à batterie pour cerclage automatique de palettes sans air comprimé.',
 'Batterie : Li-Ion 25,2 V | Autonomie : 1 300 cycles | Tension : 1 000–3 500 N réglable | Feuillard PP/PET 12–16 mm',
 '6 000 – 15 000 DH'),

(9,
 'Chapes de Cerclage',
 'chapes de cerclage.png',
 'Chapes (agrafes) métalliques pour scellement mécanique du feuillard métallique.',
 'Acier zingué | Compatible feuillard : 13, 16, 19, 25 mm | Boîte : 500–1 000 unités | Résistance haute traction',
 '200 – 480 DH/boîte'),

(9,
 'Feuillard de Cerclage',
 'feuillard de cerclage.png',
 'Feuillard de cerclage plastique (PP/PET) ou métallique pour maintien de palettes et colis industriels.',
 'Matériaux : PP, PET, acier | Largeur : 9, 12, 16, 19 mm | Épaisseur : 0,5–1,2 mm | Bobine 1 000 m',
 '360 – 1 400 DH/bobine'),

(9,
 'Film Étirable',
 'film étirable.png',
 'Film étirable transparent en polyéthylène pour maintien et protection des palettes.',
 'Largeur : 500 mm | Épaisseur : 17–23 µm | Bobine 300 m | Pré-étirage : 200–300% | Poids : 1,5–2,5 kg',
 '145 – 400 DH/bobine'),

(9,
 'Kit de Cerclage Manuel Complet',
 'kit de cerclage manuel.png',
 'Kit complet de cerclage manuel : tendeur, scelleur, coupe-feuillard et accessoires pour PP.',
 'Contenu : tendeur + scelleur + coupe-feuillard | Feuillard PP 12–16 mm | Mallette de rangement incluse',
 '950 – 2 200 DH'),

(9,
 'Scotch / Ruban Adhésif Industriel',
 'scotsh.png',
 'Ruban adhésif industriel BOPP ou kraft pour emballage, fermeture de cartons et protection de surfaces.',
 'Largeur : 48 ou 75 mm | Longueur : 50–150 m | Adhésif : acrylique ou caoutchouc | Par rouleau ou carton',
 '25 – 120 DH/rouleau');

-- ============================================================
--  CATÉGORIE 10 : ROBINETTERIE INDUSTRIELLE
-- ============================================================
INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh) VALUES

(10,
 'Compteur d''Eau Froide à Impulsions',
 'COMPTEUR D''EAU FROIDE A IMPULSIONS.png',
 'Compteur d''eau froide à sortie impulsions pour télérelève et intégration aux systèmes de gestion technique.',
 'DN : 15–50 mm | Débit : 1,5–15 m³/h | Impulsions : 1 L/impulsion | Classe métrologique C | Norme EN 14154',
 '650 – 2 800 DH'),

(10,
 'Compteur pour Eau Froide',
 'COMPTEUR POUR EAU FROIDE.png',
 'Compteur volumétrique eau froide pour mesure de consommation dans les réseaux d''eau industriels.',
 'DN : 15–40 mm | Q3 : 2,5–10 m³/h | Totaliseur 8 digits | Température max : +30°C | PN 16 | EN 14154 MID',
 '400 – 1 800 DH'),

(10,
 'Électrovanne',
 'ELECTRO VANNE.png',
 'Électrovanne à solénoïde pour ouverture et fermeture automatique de circuits liquides ou gazeux.',
 'Corps : laiton ou inox 316 | DN : 1/4" à 2" | Pression : 0–16 bar | 24V DC ou 220V AC | NO ou NF | IP65',
 '360 – 2 200 DH'),

(10,
 'Filtre à Bride pour Eau',
 'FILTRE À BRIDE POUR EAU.png',
 'Filtre industriel à bride pour filtration mécanique de l''eau dans les réseaux de distribution.',
 'DN : 50–300 mm | Bride PN 10/16 | Corps : fonte ou acier | Tamis inox 0,5–3 mm | Nettoyage manuel | Temp : 0–120°C',
 '950 – 6 800 DH'),

(10,
 'Robinet à Soupape à Soufflet à Bride en Fonte',
 'ROBINET A SOUPAPE A SOUFFLET A BRIDE EN FONTE.png',
 'Robinet à soupape joint soufflet pour isolation et régulation sur réseaux vapeur et eau chaude.',
 'DN : 15–200 mm | Corps : fonte GG25 | PN : 16 | Température : -20 à +220°C | Obturateur inox | Norme EN 13709',
 '1 400 – 12 000 DH'),

(10,
 'Robinetterie sur Mesure',
 'ROBINETTERIE SUR MESURE.png',
 'Robinetterie industrielle fabriquée sur mesure selon spécifications client : pression, température, fluide.',
 'DN : 6 à 600 mm | Matériaux : fonte, acier, inox 304/316, duplex | PN 10 à 400 | Finitions ATEX disponibles',
 'Sur devis'),

(10,
 'Robinet à Boisseau Sphérique DIN',
 'Robinet à boisseau sphérique DIN CLASSE 150 à 2500.png',
 'Robinet à boisseau sphérique pleine ouverture norme DIN ANSI classes 150 à 2500 pour pétrole, gaz et chimie.',
 'DN : 1/2" à 24" | Classe : 150–2 500 lbs | Corps : acier au carbone/inox | Bille inox 316 | API 6D / NACE',
 '2 800 – 68 000 DH'),

(10,
 'Vanne à Guillotine',
 'VANNE A GUILLOTINE.png',
 'Vanne à guillotine passage total pour isolation de fluides chargés, pulpes et boues.',
 'DN : 50–500 mm | Corps : fonte / acier | Obturateur : inox ou revêtu | PN 10/16 | Commande : volant ou actionneur',
 '2 000 – 20 000 DH'),

(10,
 'Vanne à Opercule en Caoutchouc',
 'VANNE A OPERCULE EN CAOUTCHOUC.png',
 'Robinet-vanne à opercule caoutchouc pour réseaux d''eau potable, irrigation et traitement des eaux.',
 'DN : 50–400 mm | Corps : fonte ductile | Revêtement époxy | Opercule : EPDM ou NBR | PN 10/16',
 '1 400 – 14 500 DH'),

(10,
 'Vanne à Piston Pneumatique Siège Droit à Bride',
 'VANNE A PISTON PNEUMATIQUE À SIÈGE DROIT À BRIDE.png',
 'Vanne à piston siège droit à commande pneumatique pour isolation de vapeur, air et gaz industriels.',
 'DN : 15–80 mm | PN : jusqu''à 40 bar | Corps : inox 316L ou acier | Double effet 4–8 bar | Norme EN 13709',
 '2 800 – 14 500 DH'),

(10,
 'Vanne à Piston Pneumatique Siège Incliné à Bride',
 'VANNE A PISTON PNEUMATIQUE À SIÈGE INCLINÉ À BRIDE.png',
 'Vanne à piston siège incliné à commande pneumatique pour faibles pertes de charge sur vapeur.',
 'DN : 15–100 mm | PN : 40 bar | Corps : acier/inox | Actionneur double effet | Température : jusqu''à +250°C',
 '3 200 – 17 500 DH'),

(10,
 'Vanne à Bille 3 Pièces Inox 316L avec Platine',
 'VANNE À BILLE 3 PIÈCES – INOX AVEC PLATINE 316L.png',
 'Vanne à bille 3 pièces inox 316L avec platine d''adaptation pour actionneur et maintenance facilitée.',
 'DN : 1/4" à 4" | Corps : inox 316L | Bille inox 316L polie | Sièges PTFE | PN 40 | Platine ISO 5211',
 '650 – 6 000 DH'),

(10,
 'Vanne à Bille 3 Voies Inox 316L',
 'VANNE À BILLE 3 VOIES (3P) EN INOX 316L.png',
 'Vanne à bille 3 voies en L ou T pour commutation ou mélange de deux circuits fluides.',
 'DN : 1/2" à 2" | Corps : inox 316L | Bille 3 voies L ou T | Sièges PTFE | PN 40 | Levier ou actuateur',
 '950 – 6 800 DH'),

(10,
 'Vanne à Bille 3 Pièces Acier',
 'VANNE À BILLE 3P EN ACIER.png',
 'Vanne à bille 3 pièces en acier au carbone pour réseaux eau, air et gaz.',
 'DN : 1/4" à 4" | Corps : acier WCB | Bille traitée | Sièges PTFE | PN 40 | Extrémités filetées ou bridées',
 '400 – 3 600 DH'),

(10,
 'Vanne à Bille Inox avec Actionneur Pneumatique',
 'VANNE À BILLE INOX AVEC ACTIONNEUR PNEUMATIQUE.png',
 'Vanne à bille inox avec actionneur pneumatique quart de tour pour automatisation des circuits.',
 'DN : 1/2" à 4" | Inox 316L | Simple ou double effet | Pression air : 4–8 bar | ISO 5211 | IP67',
 '1 800 – 12 000 DH'),

(10,
 'Vanne à Papillon avec Actionneur Pneumatique',
 'VANNE À PAPILLON AVEC ACTIONNEUR PNEUMATIQUE.png',
 'Vanne à papillon pneumatique pour réseaux de grand diamètre, coupure rapide à 90°.',
 'DN : 50–600 mm | Corps : fonte ductile | Disque inox | Siège : EPDM/NBR/PTFE | PN 10/16 | Fin de course',
 '2 800 – 36 000 DH'),

(10,
 'Vanne à Papillon avec Actionneur Électrique',
 'VANNE À PAPILLON AVEC ACTIONNEUR ÉLECTRIQUE.png',
 'Vanne à papillon motorisée pour télécommande et intégration aux systèmes SCADA.',
 'DN : 50–400 mm | Corps : fonte/inox | Actionneur 24V DC ou 220V AC | Couple : 10–1 000 Nm | IP67',
 '3 600 – 44 000 DH'),

(10,
 'Vanne à Papillon avec Réducteur Mécanique',
 'VANNE À PAPILLON AVEC RÉDUCTEUR MÉCANIQUE.png',
 'Vanne à papillon de grand diamètre avec réducteur mécanique pour manœuvre manuelle avec peu d''effort.',
 'DN : 150–1 000 mm | Corps : fonte ductile | Réducteur vis sans fin | PN 10/16 | Compteur de tours | Norme EN 593',
 '6 000 – 60 000 DH'),

(10,
 'Vanne à Papillon en Inox',
 'VANNE À PAPILLON EN INOX.png',
 'Vanne à papillon entièrement inox 316L pour applications alimentaires, pharmaceutiques et chimiques.',
 'DN : 50–300 mm | Corps inox 316L | Disque inox | Siège EPDM FDA ou PTFE | PN 10 | Finition sanitaire passivée',
 '2 200 – 22 500 DH'),

(10,
 'Vanne à Piston Siège Incliné Pneumatique (Robinetterie)',
 'VANNE À PISTON À SIÈGE INCLINÉ À COMMANDE PNEUMATIQUE.png',
 'Vanne à piston siège incliné pneumatique pour régulation précise de fluides vapeur et liquides industriels.',
 'DN : 15–100 mm | PN : jusqu''à 40 bar | Inox 316L ou acier | Actionneur double effet | Temp : -10 à +250°C',
 '3 000 – 16 000 DH');

-- ============================================================
--  CATÉGORIE 11 : BALANCES
-- ============================================================
INSERT INTO produits (categorie_id, nom, image, description, caracteristiques, prix_estime_dh) VALUES

(11,
 'Balance au Sol à Colonne',
 'balance au sol à colonne.png',
 'Balance de sol industrielle à colonne d''affichage pour pesée de palettes et conteneurs en entrepôt.',
 'Portée : 300–3 000 kg | Division : 100 g–1 kg | Plateau : 1 000x1 000 mm à 1 500x1 500 mm | LCD/LED | IP66',
 '7 500 – 28 000 DH'),

(11,
 'Balance de Comptoir OHAUS Ranger 3000',
 'balance de comptoir OHAUS Ranger 3000.png',
 'Balance compacte OHAUS Ranger 3000 pour comptage, pesée et contrôle qualité en laboratoire ou production.',
 'Portée : 3–30 kg | Lisibilité : 0,1–1 g | Fonctions : comptage, pesée, % | LED rétroéclairé | RS232 | Inox',
 '4 500 – 9 500 DH'),

(11,
 'Balance de Cuisine Numérique',
 'balance de cuisine numérique.png',
 'Balance numérique de cuisine en inox pour pesée précise dans restaurants, cantines et agroalimentaire.',
 'Portée : 5–10 kg | Lisibilité : 1 g | Plateau inox amovible | Tare totale | Unités : g, kg, oz, lb | IPX3',
 '280 – 950 DH'),

(11,
 'Balance de Laboratoire',
 'balance de laboratoire.png',
 'Balance analytique haute exactitude pour laboratoire sur de faibles masses.',
 'Portée : 200 g–2 000 g | Lisibilité : 0,001–0,1 g | Plateau inox | Calibration interne | RS232 | Norme OIML R 111',
 '5 200 – 22 500 DH'),

(11,
 'Balance de Plateforme Électronique',
 'balance de plateforme électronique.png',
 'Balance de plateforme basse pour pesée de charges importantes en logistique et industrie.',
 'Portée : 150–1 000 kg | Division : 50–500 g | Plateau acier 500x600 mm | Indicateur déporté | RS232 | IP65',
 '3 600 – 14 500 DH'),

(11,
 'Balance de Table Compacte',
 'balance de table compacte.png',
 'Balance de table compacte polyvalente pour pesée rapide en atelier et réception de marchandises.',
 'Portée : 30–150 kg | Division : 10–50 g | Plateau inox ou acier | LCD | Tare totale | 220 V + batterie | IP54',
 '2 200 – 6 800 DH'),

(11,
 'Balance de Table Électronique Haute Précision',
 'balance de table électronique haute précision.png',
 'Balance de table haute précision pour applications industrielles exigeant une exactitude rigoureuse.',
 'Portée : 5–60 kg | Lisibilité : 1 g | Plateau inox 300x400 mm | Calibration interne/externe | RS232/RS485 | Classe III',
 '4 500 – 12 000 DH'),

(11,
 'Balance Grue (Crochet Suspendu)',
 'balance grue.png',
 'Balance suspendue type grue pour pesée de charges suspendues lors des opérations de levage.',
 'Portée : 1–50 t | Lisibilité : 0,5–5 kg | LCD grande taille | Télécommande sans fil | Crochet rotatif 360° | IP65',
 '5 200 – 36 000 DH'),

(11,
 'Balance Suspendue Numérique',
 'balance suspendue numérique.png',
 'Balance suspendue numérique portable pour pesée de sacs, pallets et charges en suspension.',
 'Portée : 50–500 kg | Division : 0,1–0,5 kg | LCD rétroéclairé | Crochet inox | Housse protection | Pile AA',
 '950 – 4 500 DH'),

(11,
 'Balance à Crochet Industrielle',
 'balance à crochet industrielle.png',
 'Balance à crochet grande capacité pour industries, chantiers navals et aciéries.',
 'Portée : 5–100 t | Lisibilité : 1–20 kg | Boîtier inox IP67 | Crochet forgé C15 | Affichage LED | Télécommande RF',
 '7 500 – 52 000 DH'),

(11,
 'Balance Électronique ACS-40',
 'balance électronique ACS-40.png',
 'Balance commerciale ACS-40 avec double affichage LED pour pesée et calcul du prix en vente au détail.',
 'Portée : 40 kg | Division : 10 g | Double affichage LED | Calcul prix auto | 220 V | Plateau inox | Approbation MID',
 '1 400 – 3 600 DH'),

(11,
 'Pèse-Bagage Électronique Portable',
 'pèse-bagage électronique portable.jpeg',
 'Pèse-bagage numérique portable en forme de crochet pour peser valises, sacs et petits colis.',
 'Portée max : 50 kg | Division : 100 g | Unités : kg/lb/oz | Alarme surpoids | Tare | Poids : 70 g | Pile CR2032',
 '65 – 200 DH'),

(11,
 'Transpalette à Pesage Intégré',
 'transpalette à pesage intégré.png',
 'Transpalette hydraulique avec pesage intégré pour peser la charge lors du levage sans équipement supplémentaire.',
 'Portée : 1 500–2 000 kg | Précision pesage : ±0,5% | Affichage sur guidon | Fourches 1 150x160 mm | IP54',
 '6 800 – 17 500 DH');

-- ============================================================
--  VUES UTILES
-- ============================================================
CREATE VIEW IF NOT EXISTS vue_produits_complets AS
SELECT
    p.id            AS produit_id,
    c.nom           AS categorie,
    p.nom           AS produit,
    p.image,
    p.description,
    p.caracteristiques,
    p.prix_estime_dh
FROM produits p
JOIN categories c ON p.categorie_id = c.id
ORDER BY c.nom, p.nom;

CREATE VIEW IF NOT EXISTS vue_categories_resume AS
SELECT
    c.id,
    c.nom,
    c.slug,
    COUNT(p.id) AS nombre_produits
FROM categories c
LEFT JOIN produits p ON p.categorie_id = c.id
GROUP BY c.id, c.nom, c.slug
ORDER BY c.nom;

-- ============================================================
--  FIN DU FICHIER
-- ============================================================
