# GestionAssurance — Plateforme web de gestion d'assurance

Projet J2EE (ING2 GSI, 2026-2027). Application web qui gère le cycle de vie des clients, contrats, garanties, sinistres et paiements d'une compagnie d'assurance, avec un assistant IA pour les clients et un tableau de bord statistique.

## Fonctionnalités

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

## Architecture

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

## Technologies

- Java 21
- Jakarta EE 10 (Servlet 6, JSP, JSTL 3), Apache Tomcat 11
- Hibernate 6.4 + JDBC, MySQL 8
- BCrypt (hachage des mots de passe)
- API Google Gemini (`google-genai`) pour l'assistant IA
- Maven

## Installation

### Prérequis
- JDK 21
- Apache Tomcat 11 (ou 10.1)
- MySQL 8
- Eclipse IDE for Enterprise Java and Web Developers (recommandé)

### 1. Base de données

Créer la base et l'utilisateur utilisé par l'application :

```sql
CREATE DATABASE gestion_assurance CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'assurance_app'@'localhost' IDENTIFIED BY 'votre_mot_de_passe';
GRANT ALL PRIVILEGES ON gestion_assurance.* TO 'assurance_app'@'localhost';
```

Puis importer le schéma et les données de départ (types d'assurance, garanties) :

```bash
mysql -u root -p gestion_assurance < GestionAssurance/database/schema.sql
mysql -u root -p gestion_assurance < GestionAssurance/database/donnees_initiales.sql
```

> Les fichiers `migration_*.sql` ne servent qu'à mettre à jour une **ancienne** base : une base créée avec `schema.sql` est déjà à jour.

### 2. Configuration

Le mot de passe MySQL de `assurance_app` doit être renseigné dans :
- `GestionAssurance/src/main/resources/hibernate.cfg.xml` (`hibernate.connection.password`)
- `GestionAssurance/src/main/java/com/assurance/util/DatabaseConnection.java` (`PASSWORD`)

Variables d'environnement (à définir dans Eclipse : *Servers > Tomcat > Open launch configuration > Environment*) :

| Variable | Obligatoire | Description |
|---|---|---|
| `GEMINI_API_KEY` | Oui, pour l'assistant IA | Clé obtenue sur https://aistudio.google.com/apikey |
| `GEMINI_MODEL` | Non | Modèle Gemini à utiliser (`gemini-3.8-flash` par défaut) |

Les pièces justificatives des sinistres sont stockées hors de l'application, dans `<dossier utilisateur>/GestionAssurance-uploads`. Pour changer ce dossier, ajouter `-Dgestionassurance.uploads=<chemin>` aux arguments de la JVM de Tomcat.

### 3. Lancer l'application

1. Dans Eclipse : *File > Import > Maven > Existing Maven Projects*, choisir le dossier `GestionAssurance`.
2. Vérifier la connexion à la base : clic droit sur `src/test/java/com/assurance/test/TestConnexion.java` > *Run As > Java Application*.
3. Clic droit sur le projet > *Run As > Run on Server* > Tomcat 11.
4. Ouvrir http://localhost:8080/GestionAssurance/accueil

### 4. Comptes de départ

Les clients créent leur compte depuis la page d'inscription. Les comptes du personnel se créent avec les outils de `com.assurance.util` (*Run As > Java Application*) :

| Outil | Crée |
|---|---|
| `CreerCompteInitial` | Un administrateur (nom, email, mot de passe saisis dans la console) |
| `CreerAdmin` | Un administrateur de démonstration |
| `CreerCompteAgent` | Un agent de démonstration |

L'administrateur peut ensuite créer d'autres utilisateurs depuis *Gestion des utilisateurs*.

## Structure du dépôt

```
├── GestionAssurance/
│   ├── database/            Schéma SQL, données initiales, migrations
│   ├── src/main/java/       Code Java (model, dao, service, controller, filter, util)
│   ├── src/main/resources/  hibernate.cfg.xml
│   ├── src/main/webapp/     JSP, CSS, JS
│   ├── src/test/java/       Programmes de test (Hibernate, contrats, paiements…)
│   └── pom.xml
├── mcd v1.drawio            MCD (source draw.io)
├── mcdJEE.png               MCD (image)
└── mcdProjetJEE.png         MCD (image)
```

## Équipe

| Membre |
|---|
| Anaëlle |
| Tom |
| Léon |
| Lorelle |
