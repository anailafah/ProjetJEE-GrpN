# GestionAssurance

## 1. Présentation du projet

**GestionAssurance** est une application web de gestion des contrats et des services d'assurance, développée en Java JEE (projet ING2 GSI, 2026-2027).

Elle gère le cycle de vie des clients, contrats, garanties, sinistres et paiements d'une compagnie d'assurance selon trois rôles : administrateur, agent et client. Elle propose aussi un assistant IA pour les clients et un tableau de bord statistique.

### Fonctionnalités

**Client**
- Création de compte, connexion, modification du profil
- Consultation de ses contrats, garanties, paiements et échéances
- Demande de souscription d'un contrat et suivi des demandes
- Déclaration d'un sinistre avec pièces justificatives, suivi de son état
- Assistant IA (Gemini) qui répond à partir du dossier du client : contrats actifs, garanties, dernier sinistre, documents à fournir…

**Agent d'assurance**
- Consultation et recherche des clients et des contrats
- Création, modification, activation, suspension, réactivation, résiliation et renouvellement des contrats ; validation ou refus des demandes
- Gestion des garanties (création, modification, activation / désactivation)
- Traitement des sinistres : changement de statut, commentaires, indemnisation (limitée par le plafond de la garantie)
- Génération des échéances, enregistrement et validation des paiements
- Statistiques

**Administrateur**
- Gestion des utilisateurs et des rôles
- Gestion des types d'assurance
- Consultation de tous les contrats et sinistres
- Tableau de bord global : statistiques clients, contrats et financières

## 2. Architecture

Architecture MVC en couches :

| Couche | Package / dossier | Rôle |
|---|---|---|
| Modèle | `com.assurance.model` | Entités Hibernate (Utilisateur → Client / Agent / Administrateur, Contrat, TypeAssurance, Garantie, Sinistre, Paiement, Echeance…) |
| DAO | `com.assurance.dao` | Accès aux données (Hibernate, JDBC pour les statistiques) |
| Service | `com.assurance.service` | Règles métier et validation des données |
| Contrôleur | `com.assurance.controller` | Servlets, organisées par rôle (`client/`, `agent/`, `admin/`) |
| Filtre | `com.assurance.filter` | `AuthFilter` : contrôle d'accès par rôle sur `/client/*`, `/agent/*`, `/admin/*` |
| Vue | `src/main/webapp` | JSP + JSTL, CSS, JavaScript |

La conception (MCD) se trouve à la racine du dépôt : `mcd v1.drawio` (source draw.io), `mcdJEE.png` et `mcdProjetJEE.png`.

## 3. Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Java 21 | Langage de programmation |
| Jakarta EE 10 | Développement web |
| Jakarta Servlet 6 | Gestion des requêtes HTTP |
| JSP + JSTL 3 | Interfaces utilisateur |
| Hibernate 6.4 + JDBC | Mapping objet-relationnel, statistiques |
| MySQL 8 | Base de données |
| Maven | Gestion des dépendances et compilation |
| Apache Tomcat 11 | Serveur d'applications |
| BCrypt | Hachage des mots de passe |
| Google Gemini API (`google-genai`) | Assistant IA |

## 4. Prérequis

Avant d'installer le projet, il faut disposer des logiciels suivants :

- JDK 21
- Eclipse IDE for Enterprise Java and Web Developers
- Apache Tomcat 11 (ou 10.1)
- MySQL Server 8
- MySQL Workbench (recommandé)
- Maven

## 5. Récupération du projet

Cloner le dépôt GitHub :

```bash
git clone https://github.com/anailafah/ProjetJEE-GrpN.git
```

### Importation dans Eclipse

1. Ouvrir Eclipse.
2. Cliquer sur **File → Import**.
3. Sélectionner **Maven → Existing Maven Projects**.
4. Choisir le dossier `GestionAssurance`.
5. Cliquer sur Finish.
6. Faire un clic droit sur le projet.
7. Sélectionner **Maven → Update Project**.

Les sources Java se trouvent dans :

```text
GestionAssurance/src/main/java
```

Les ressources se trouvent dans :

```text
GestionAssurance/src/main/resources
```

Les pages JSP se trouvent dans :

```text
GestionAssurance/src/main/webapp
```

## 6. Installation de la base de données MySQL

### Étape 1 : Créer la base

Ouvrir MySQL Workbench et se connecter avec un compte administrateur MySQL.

Exécuter :

```sql
CREATE DATABASE gestion_assurance
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;
```

### Étape 2 : Importer le schéma

Dans MySQL Workbench :

1. Cliquer sur **File → Open SQL Script**.
2. Ouvrir le fichier :

```text
GestionAssurance/database/schema.sql
```

3. Exécuter le script avec l'icône éclair.

Ce fichier crée les tables nécessaires au fonctionnement de l'application.

En ligne de commande, la même étape se fait avec :

```bash
mysql -u root -p gestion_assurance < GestionAssurance/database/schema.sql
```

**Attention :** le script contient des commandes `DROP TABLE IF EXISTS`. Il est destiné à une installation neuve et peut supprimer les tables et les données existantes.

### Étape 3 : Migrations (ancienne base uniquement)

Les fichiers `migration_*.sql` ne servent qu'à mettre à jour une **ancienne** base. Une base créée avec `schema.sql` n'en a pas besoin.

Si Hibernate signale que la colonne `garantie_id` de la table `sinistres` est manquante, exécuter une seule fois :

```text
GestionAssurance/database/migration_sinistres_garantie.sql
```

Cette migration ajoute la relation entre les sinistres et les garanties utilisées pour leur indemnisation.

## 7. Configuration de la connexion MySQL

La connexion à la base de données est configurée dans deux fichiers :

**Configuration Hibernate :**

```text
src/main/resources/hibernate.cfg.xml
```

**Connexion JDBC :**

```text
src/main/java/com/assurance/util/DatabaseConnection.java
```

Les paramètres de connexion actuellement présents dans le projet sont :

| Paramètre | Valeur |
|---|---|
| Serveur | localhost |
| Port | 3306 |
| Base de données | gestion_assurance |
| Utilisateur | assurance_app |
| Mot de passe | JEEgrp_N!1 |

Si le mot de passe MySQL a été modifié, il faut mettre à jour les deux fichiers avec le même mot de passe.

### Création de l'utilisateur MySQL

Si l'utilisateur n'existe pas encore, exécuter avec un compte administrateur MySQL :

```sql
CREATE USER IF NOT EXISTS 'assurance_app'@'localhost'
IDENTIFIED BY 'JEEgrp_N!1';

GRANT ALL PRIVILEGES ON gestion_assurance.*
TO 'assurance_app'@'localhost';

FLUSH PRIVILEGES;
```

**Important :** ces identifiants concernent la connexion entre Java et MySQL. Ils sont différents des comptes administrateur, agent et client de l'application.

Pour un déploiement réel, il est recommandé de sortir les identifiants de connexion du code source et de ne pas publier les mots de passe sur GitHub.

### Configuration Hibernate

Dans `hibernate.cfg.xml`, conserver :

```xml
<property name="hibernate.hbm2ddl.auto">validate</property>
```

Cette configuration permet à Hibernate de vérifier la structure de la base sans créer ou supprimer les tables.

### Vérifier la connexion

Clic droit sur `src/test/java/com/assurance/test/TestConnexion.java` > **Run As → Java Application**. Le programme affiche si la connexion à MySQL fonctionne.

## 8. Données de départ et de démonstration

Le dossier `GestionAssurance/database` contient notamment :

- `schema.sql` : création des tables.
- `donnees_initiales.sql` : données de départ (types d'assurance, garanties).
- `donnees_demo_gestion_assurance.sql` : jeu de données de démonstration.

Pour importer un de ces fichiers :

1. Ouvrir MySQL Workbench.
2. Sélectionner la base `gestion_assurance`.
3. Ouvrir le fichier.
4. Exécuter le script avec l'icône éclair.

**Attention :** le script de démonstration contient des commandes `TRUNCATE TABLE`. Il vide plusieurs tables avant d'insérer les nouvelles données. Il faut donc l'utiliser uniquement sur une base de démonstration dont les anciennes données peuvent être supprimées.

### Comptes de démonstration

Les quatre comptes utilisent le même mot de passe :

**Mot de passe : `Demo2026!`**

| Rôle | Adresse e-mail | Mot de passe |
|---|---|---|
| Administrateur | admin.demo@assurance.test | Demo2026! |
| Agent | agent.demo@assurance.test | Demo2026! |
| Client 1 | client1.demo@assurance.test | Demo2026! |
| Client 2 | client2.demo@assurance.test | Demo2026! |

Les mots de passe sont stockés sous forme de hash BCrypt dans la base de données.

## 9. Création des comptes sans les données de démonstration

Les clients créent leur compte depuis la page d'inscription. Les comptes du personnel se créent avec les outils du package `com.assurance.util` :

| Outil | Crée |
|---|---|
| `CreerCompteInitial` | Un administrateur (nom, email, mot de passe saisis dans la console) |
| `CreerAdmin` | Un administrateur de démonstration |
| `CreerCompteAgent` | Un agent de démonstration |

Pour les utiliser :

1. Ouvrir la classe dans Eclipse.
2. Faire un clic droit.
3. Sélectionner **Run As → Java Application**.
4. Suivre les instructions affichées dans la console.

Le mot de passe est automatiquement haché avec BCrypt avant son insertion dans la base. L'administrateur peut ensuite créer d'autres utilisateurs depuis *Gestion des utilisateurs*.

## 10. Configuration de l'assistant IA

L'application utilise Google Gemini pour l'assistant IA. Les variables d'environnement se définissent dans Eclipse : *Servers > Tomcat > Open launch configuration > Environment*.

| Variable | Obligatoire | Description |
|---|---|---|
| `GEMINI_API_KEY` | Oui, pour l'assistant IA | Clé obtenue sur https://aistudio.google.com/apikey |
| `GEMINI_MODEL` | Non | Modèle Gemini à utiliser (`gemini-3.8-flash` par défaut) |

Sans cette clé, les fonctionnalités dépendantes de l'API ne sont pas disponibles.

La clé API ne doit jamais être publiée sur GitHub.

## 11. Stockage des justificatifs

Les documents joints aux déclarations de sinistres sont stockés dans un dossier externe à la base de données.

Par défaut, le dossier utilisé est :

```text
~/GestionAssurance-uploads
```

Il est également possible de définir un autre emplacement avec la propriété Java (à ajouter aux arguments de la JVM de Tomcat) :

```text
-Dgestionassurance.uploads=/chemin/vers/le/dossier
```

Les règles de stockage présentes dans l'application sont :

- Maximum 5 fichiers par déclaration.
- Taille maximale de 5 Mo par fichier.
- Formats acceptés : PDF, JPG, JPEG et PNG.

Le dossier de stockage doit être accessible en lecture et en écriture par Tomcat.

Il est recommandé de sauvegarder ce dossier en plus de la base MySQL.

## 12. Compilation et lancement

### Compilation avec Maven

Dans le dossier `GestionAssurance`, exécuter :

```bash
mvn clean package
```

Le fichier WAR sera généré dans :

```text
GestionAssurance/target/GestionAssurance.war
```

### Lancement avec Eclipse

1. Ouvrir la vue **Servers**.
2. Ajouter un serveur Apache Tomcat 11.
3. Configurer le chemin d'installation de Tomcat.
4. Ajouter le projet `GestionAssurance` au serveur (ou clic droit sur le projet > **Run As → Run on Server**).
5. Démarrer Tomcat.

L'application est accessible à l'adresse :

```text
http://localhost:8080/GestionAssurance/accueil
```

Le chemin exact dépend du contexte de déploiement configuré dans Tomcat.

## 13. Problèmes fréquents

### Erreur de connexion MySQL

Vérifier :
- Que MySQL Server est démarré.
- Que la base `gestion_assurance` existe.
- Que l'utilisateur `assurance_app` existe.
- Que le mot de passe est identique dans les deux fichiers de configuration.

### Erreur Hibernate

Si Hibernate signale une table ou une colonne manquante :

- Vérifier que `schema.sql` a été exécuté.
- Vérifier que la migration nécessaire a été appliquée.
- Vérifier que le nom de la base est correct.
- Vérifier la correspondance entre les entités Java et les tables MySQL.

### Problème de connexion à un compte

Vérifier que :
- Le compte existe dans la table `utilisateurs`.
- Le compte est actif.
- L'adresse e-mail est correcte.
- Le mot de passe correspond au hash BCrypt enregistré.

### Problème de justificatifs

Vérifier que le dossier `GestionAssurance-uploads` existe et que Tomcat possède les droits nécessaires.

## 14. Sauvegarde de la base de données

Avant toute réinitialisation de la base :

1. Ouvrir MySQL Workbench.
2. Aller dans **Server → Data Export**.
3. Sélectionner la base `gestion_assurance`.
4. Choisir les tables à sauvegarder.
5. Exporter vers un fichier SQL.

## 15. Structure du dépôt

```
├── GestionAssurance/
│   ├── database/            Schéma SQL, données initiales et de démonstration, migrations
│   ├── src/main/java/       Code Java (model, dao, service, controller, filter, util)
│   ├── src/main/resources/  hibernate.cfg.xml
│   ├── src/main/webapp/     JSP, CSS, JS
│   ├── src/test/java/       Programmes de test (connexion, Hibernate, contrats, paiements…)
│   └── pom.xml
├── schema.sql               Copie de GestionAssurance/database/schema.sql
├── donnees_demo_gestion_assurance.sql   Copie du jeu de démonstration
├── mcd v1.drawio            MCD (source draw.io)
├── mcdJEE.png               MCD (image)
└── mcdProjetJEE.png         MCD (image)
```

## 16. Équipe

| Membre |
|---|
| Anaëlle |
| Tom |
| Léon |
| Lorelle |
