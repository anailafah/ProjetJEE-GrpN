# GestionAssurance

## 1. Présentation du projet

**GestionAssurance** est une application web de gestion des contrats et des services d'assurance, développée en Java JEE.

Elle permet de gérer les utilisateurs, les contrats d'assurance, les garanties, les sinistres et les paiements selon trois rôles principaux : administrateur, agent et client.

### Fonctionnalités principales

- **Administrateur :** gestion des utilisateurs, des rôles et des types d'assurance, consultation des contrats et des sinistres, statistiques globales.
- **Agent :** gestion des contrats, des garanties, consultation des clients, traitement des sinistres et enregistrement des paiements.
- **Client :** création de compte, consultation des contrats et garanties, déclaration et suivi des sinistres, consultation des paiements.

## 2. Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Java 21 | Langage de programmation |
| Jakarta EE | Développement web |
| Jakarta Servlet 6 | Gestion des requêtes HTTP |
| JSP | Interfaces utilisateur |
| Hibernate 6.4 | Mapping objet-relationnel |
| MySQL 8 | Base de données |
| Maven | Gestion des dépendances et compilation |
| Apache Tomcat 11 | Serveur d'applications |
| BCrypt | Hachage des mots de passe |
| Google Gemini API | Assistant IA |

## 3. Prérequis

Avant d'installer le projet, il faut disposer des logiciels suivants :

- JDK 21
- Eclipse IDE avec les outils Java et Jakarta EE
- Apache Tomcat 11
- MySQL Server 8
- MySQL Workbench (recommandé)
- Maven

## 4. Récupération du projet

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

## 5. Installation de la base de données MySQL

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

**Attention :** le script contient des commandes `DROP TABLE IF EXISTS`. Il est destiné à une installation neuve et peut supprimer les tables et les données existantes.

### Étape 3 : Appliquer la migration des sinistres

Exécuter le fichier :

```text
GestionAssurance/database/migration_sinistres_garantie.sql
```

Cette migration ajoute la relation entre les sinistres et les garanties utilisées pour leur indemnisation.

La migration doit être appliquée une seule fois sur une base qui ne contient pas encore cette colonne.

## 6. Configuration de la connexion MySQL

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

## 7. Importation des données de démonstration

Le dossier `database` contient notamment :

- `schema.sql` : création des tables.
- `donnees_initiales.sql` : données initiales.
- `donnees_demo_gestion_assurance.sql` : jeu de données de démonstration.

Pour importer les données de démonstration :

1. Ouvrir MySQL Workbench.
2. Sélectionner la base `gestion_assurance`.
3. Ouvrir le fichier `donnees_demo_gestion_assurance.sql`.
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

## 8. Création d'un compte administrateur

Le projet contient une classe permettant de créer un compte administrateur initial :

```text
com.assurance.util.CreerCompteInitial
```

Pour l'utiliser :

1. Ouvrir la classe dans Eclipse.
2. Faire un clic droit.
3. Sélectionner **Run As → Java Application**.
4. Suivre les instructions affichées dans la console.

Le mot de passe est automatiquement haché avec BCrypt avant son insertion dans la base.

Cette étape est utile lorsqu'on souhaite créer un compte administrateur sans importer les données de démonstration.

## 9. Configuration de l'assistant IA

L'application utilise Google Gemini pour certaines fonctionnalités de l'assistant IA.

Une clé API doit être configurée dans la variable d'environnement :

```text
GEMINI_API_KEY
```

Sans cette clé, les fonctionnalités dépendantes de l'API peuvent ne pas être disponibles.

La clé API ne doit jamais être publiée sur GitHub.

## 10. Stockage des justificatifs

Les documents joints aux déclarations de sinistres sont stockés dans un dossier externe à la base de données.

Par défaut, le dossier utilisé est :

```text
~/GestionAssurance-uploads
```

Il est également possible de définir un autre emplacement avec la propriété Java :

```text
-Dgestionassurance.uploads=/chemin/vers/le/dossier
```

Les règles de stockage présentes dans l'application sont :

- Maximum 5 fichiers par déclaration.
- Taille maximale de 5 Mo par fichier.
- Formats acceptés : PDF, JPG, JPEG et PNG.

Le dossier de stockage doit être accessible en lecture et en écriture par Tomcat.

Il est recommandé de sauvegarder ce dossier en plus de la base MySQL.

## 11. Compilation et lancement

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
4. Ajouter le projet `GestionAssurance` au serveur.
5. Démarrer Tomcat.

L'application sera généralement accessible à l'adresse :

```text
http://localhost:8080/GestionAssurance/
```

Le chemin exact dépend du contexte de déploiement configuré dans Tomcat.

## 12. Problèmes fréquents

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

Ne pas remplacer `validate` par `create` ou `create-drop` pour contourner une erreur, car cela peut entraîner la création ou la suppression de données.

### Problème de connexion à un compte

Vérifier que :
- Le compte existe dans la table `utilisateurs`.
- Le compte est actif.
- L'adresse e-mail est correcte.
- Le mot de passe correspond au hash BCrypt enregistré.

### Problème de justificatifs

Vérifier que le dossier `GestionAssurance-uploads` existe et que Tomcat possède les droits nécessaires.

## 13. Sauvegarde de la base de données

Avant toute réinitialisation de la base :

1. Ouvrir MySQL Workbench.
2. Aller dans **Server → Data Export**.
3. Sélectionner la base `gestion_assurance`.
4. Choisir les tables à sauvegarder.
5. Exporter vers un fichier SQL.

Il est également nécessaire de sauvegarder le dossier contenant les justificatifs des sinistres.

---

## 14. Dépôt GitHub

Projet disponible sur GitHub :

https://github.com/anailafah/ProjetJEE-GrpN

**GestionAssurance — Application web de gestion d'assurance développée en Java JEE.**
