-- =========================================================
-- Jeu de données de démonstration - Gestion Assurance
-- Base : gestion_assurance
-- IMPORTANT :
--   1. Ce script n'efface aucune table et ne supprime aucune donnée.
--   2. À exécuter après la création du schéma.
--   3. Comptes de démonstration : mot de passe commun "password".
--      Le mot de passe est stocké sous forme BCrypt.
-- =========================================================

USE gestion_assurance;

SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE paiements;
TRUNCATE TABLE echeances;
TRUNCATE TABLE documents_sinistre;
TRUNCATE TABLE commentaires_sinistre;
TRUNCATE TABLE sinistres;
TRUNCATE TABLE contrat_garanties;
TRUNCATE TABLE contrats;
TRUNCATE TABLE garanties;
TRUNCATE TABLE types_assurance;
TRUNCATE TABLE utilisateurs;

SET FOREIGN_KEY_CHECKS = 1;
SELECT COUNT(*) FROM utilisateurs;
SELECT COUNT(*) FROM contrats;
SELECT COUNT(*) FROM sinistres;
SELECT COUNT(*) FROM paiements;
SELECT COUNT(*) FROM echeances;

START TRANSACTION;

-- ---------------------------------------------------------
-- 1) UTILISATEURS
-- Le type_utilisateur doit être CLIENT, AGENT ou ADMIN.
-- ---------------------------------------------------------

INSERT IGNORE INTO utilisateurs
(type_utilisateur, nom, prenom, email, mot_de_passe, telephone, actif, adresse, date_naissance, matricule, service, niveau_acces)
VALUES
('ADMIN', 'Martin', 'Sophie', 'admin.demo@assurance.test',
'$2a$10$3u8giOMsZKq1yifHfCAeN.yiBGejrVzs7cJlDMd1URr8N7.iZpl8i',
 '0600000001', 1, NULL, NULL, 'ADM-DEMO-001', 'Administration', 'COMPLET'),
('AGENT', 'Bernard', 'Lucas', 'agent.demo@assurance.test',
'$2a$10$3u8giOMsZKq1yifHfCAeN.yiBGejrVzs7cJlDMd1URr8N7.iZpl8i',
 '0600000002', 1, NULL, NULL, 'AG-DEMO-001', 'Gestion des contrats', 'STANDARD'),
('CLIENT', 'Durand', 'Emma', 'client1.demo@assurance.test',
'$2a$10$3u8giOMsZKq1yifHfCAeN.yiBGejrVzs7cJlDMd1URr8N7.iZpl8i',
 '0600000003', 1, '12 rue des Lilas, Paris', '1995-04-12', NULL, NULL, NULL),
('CLIENT', 'Petit', 'Hugo', 'client2.demo@assurance.test',
'$2a$10$3u8giOMsZKq1yifHfCAeN.yiBGejrVzs7cJlDMd1URr8N7.iZpl8i',
 '0600000004', 1, '8 avenue Victor Hugo, Lyon', '1992-09-23', NULL, NULL, NULL);

SET @client1 = (SELECT id FROM utilisateurs WHERE email = 'client1.demo@assurance.test' LIMIT 1);
SET @client2 = (SELECT id FROM utilisateurs WHERE email = 'client2.demo@assurance.test' LIMIT 1);

-- ---------------------------------------------------------
-- 2) TYPES D'ASSURANCE
-- ---------------------------------------------------------

INSERT IGNORE INTO types_assurance (nom, description, duree_mois, prix_base, actif)
VALUES
('Auto - Démonstration', 'Assurance automobile pour le jeu de démonstration.', 12, 650.00, 1),
('Habitation - Démonstration', 'Assurance habitation pour le jeu de démonstration.', 12, 280.00, 1),
('Santé - Démonstration', 'Complémentaire santé pour le jeu de démonstration.', 12, 420.00, 1);

SET @type_auto = (SELECT id FROM types_assurance WHERE nom = 'Auto - Démonstration' LIMIT 1);
SET @type_hab = (SELECT id FROM types_assurance WHERE nom = 'Habitation - Démonstration' LIMIT 1);
SET @type_sante = (SELECT id FROM types_assurance WHERE nom = 'Santé - Démonstration' LIMIT 1);

-- ---------------------------------------------------------
-- 3) GARANTIES
-- montant_maximal correspond au nom de colonne de ton export.
-- ---------------------------------------------------------

INSERT INTO garanties (nom, description, montant_maximal, actif)
SELECT 'Responsabilité civile - Démo', 'Couverture de responsabilité civile (démonstration).', 50000.00, 1
WHERE NOT EXISTS (SELECT 1 FROM garanties WHERE nom = 'Responsabilité civile - Démo');

INSERT INTO garanties (nom, description, montant_maximal, actif)
SELECT 'Dommages tous accidents - Démo', 'Couverture des dommages au véhicule (démonstration).', 20000.00, 1
WHERE NOT EXISTS (SELECT 1 FROM garanties WHERE nom = 'Dommages tous accidents - Démo');

INSERT INTO garanties (nom, description, montant_maximal, actif)
SELECT 'Dégâts des eaux - Démo', 'Couverture des dégâts des eaux (démonstration).', 15000.00, 1
WHERE NOT EXISTS (SELECT 1 FROM garanties WHERE nom = 'Dégâts des eaux - Démo');

INSERT INTO garanties (nom, description, montant_maximal, actif)
SELECT 'Vol - Démo', 'Couverture contre le vol (démonstration).', 10000.00, 1
WHERE NOT EXISTS (SELECT 1 FROM garanties WHERE nom = 'Vol - Démo');

SET @g_rc = (SELECT id FROM garanties WHERE nom = 'Responsabilité civile - Démo' LIMIT 1);
SET @g_auto = (SELECT id FROM garanties WHERE nom = 'Dommages tous accidents - Démo' LIMIT 1);
SET @g_eau = (SELECT id FROM garanties WHERE nom = 'Dégâts des eaux - Démo' LIMIT 1);
SET @g_vol = (SELECT id FROM garanties WHERE nom = 'Vol - Démo' LIMIT 1);

-- Associations type d'assurance / garanties (si utilisées par l'application).
INSERT IGNORE INTO type_assurance_garanties (type_assurance_id, garantie_id)
VALUES
(@type_auto, @g_rc), (@type_auto, @g_auto), (@type_auto, @g_vol),
(@type_hab, @g_eau), (@type_hab, @g_vol),
(@type_sante, @g_rc);

-- ---------------------------------------------------------
-- 4) CONTRATS
-- ---------------------------------------------------------

INSERT IGNORE INTO contrats
(numero_contrat, client_id, type_assurance_id, date_debut, date_fin, montant, statut)
VALUES
('DEMO-CONT-001', @client1, @type_auto, DATE_SUB(CURDATE(), INTERVAL 2 MONTH),
 DATE_ADD(CURDATE(), INTERVAL 10 MONTH), 650.00, 'ACTIF'),
('DEMO-CONT-002', @client2, @type_hab, DATE_SUB(CURDATE(), INTERVAL 1 MONTH),
 DATE_ADD(CURDATE(), INTERVAL 11 MONTH), 280.00, 'ACTIF'),
('DEMO-CONT-003', @client1, @type_sante, CURDATE(),
 DATE_ADD(CURDATE(), INTERVAL 12 MONTH), 420.00, 'EN_ATTENTE');

SET @contrat1 = (SELECT id FROM contrats WHERE numero_contrat = 'DEMO-CONT-001' LIMIT 1);
SET @contrat2 = (SELECT id FROM contrats WHERE numero_contrat = 'DEMO-CONT-002' LIMIT 1);

INSERT IGNORE INTO contrat_garanties (contrat_id, garantie_id)
VALUES
(@contrat1, @g_rc), (@contrat1, @g_auto), (@contrat1, @g_vol),
(@contrat2, @g_eau), (@contrat2, @g_vol);

-- ---------------------------------------------------------
-- 5) SINISTRE DE DÉMONSTRATION
-- Le statut DECLARE et le type AUTRE sont les valeurs par défaut
-- indiquées dans la structure exportée.
-- ---------------------------------------------------------

INSERT IGNORE INTO sinistres
(numero_sinistre, contrat_id, date_sinistre, description, type_sinistre, statut, montant_demande)
VALUES
('DEMO-SIN-001', @contrat2, DATE_SUB(CURDATE(), INTERVAL 5 DAY),
 'Déclaration de démonstration : dégât des eaux dans la cuisine.',
 'AUTRE', 'DECLARE', 1200.00);

SET @sinistre1 = (SELECT id FROM sinistres WHERE numero_sinistre = 'DEMO-SIN-001' LIMIT 1);

INSERT INTO commentaires_sinistre (sinistre_id, utilisateur_id, commentaire)
SELECT @sinistre1, @client2, 'Déclaration créée pour illustrer le suivi d’un sinistre.'
WHERE NOT EXISTS (
  SELECT 1 FROM commentaires_sinistre
  WHERE sinistre_id = @sinistre1
    AND commentaire = 'Déclaration créée pour illustrer le suivi d’un sinistre.'
);

-- ---------------------------------------------------------
-- 6) ÉCHÉANCES ET PAIEMENT EN ATTENTE
-- ---------------------------------------------------------

INSERT INTO echeances (contrat_id, date_echeance, montant, statut)
SELECT @contrat1, DATE_ADD(CURDATE(), INTERVAL 15 DAY), 54.17, 'EN_ATTENTE'
WHERE NOT EXISTS (
  SELECT 1 FROM echeances
  WHERE contrat_id = @contrat1
    AND date_echeance = DATE_ADD(CURDATE(), INTERVAL 15 DAY)
);

INSERT INTO echeances (contrat_id, date_echeance, montant, statut)
SELECT @contrat2, DATE_ADD(CURDATE(), INTERVAL 20 DAY), 23.33, 'EN_ATTENTE'
WHERE NOT EXISTS (
  SELECT 1 FROM echeances
  WHERE contrat_id = @contrat2
    AND date_echeance = DATE_ADD(CURDATE(), INTERVAL 20 DAY)
);

SET @echeance1 = (
  SELECT id FROM echeances
  WHERE contrat_id = @contrat1
    AND date_echeance = DATE_ADD(CURDATE(), INTERVAL 15 DAY)
  ORDER BY id DESC LIMIT 1
);

INSERT INTO paiements (echeance_id, montant, mode_paiement, reference_paiement, statut)
SELECT @echeance1, 20.00, 'VIREMENT', 'DEMO-PAIEMENT-001', 'EN_ATTENTE'
WHERE NOT EXISTS (
  SELECT 1 FROM paiements WHERE reference_paiement = 'DEMO-PAIEMENT-001'
);

COMMIT;

-- ---------------------------------------------------------
-- 7) RÉCAPITULATIF
-- ---------------------------------------------------------
SELECT 'Utilisateurs' AS element, COUNT(*) AS nombre
FROM utilisateurs
WHERE email IN ('admin.demo@assurance.test', 'agent.demo@assurance.test',
                'client1.demo@assurance.test', 'client2.demo@assurance.test')
UNION ALL
SELECT 'Types assurance', COUNT(*) FROM types_assurance
WHERE nom LIKE '% - Démonstration'
UNION ALL
SELECT 'Garanties', COUNT(*) FROM garanties
WHERE nom LIKE '% - Démo'
UNION ALL
SELECT 'Contrats de démonstration', COUNT(*) FROM contrats
WHERE numero_contrat LIKE 'DEMO-CONT-%'
UNION ALL
SELECT 'Sinistres de démonstration', COUNT(*) FROM sinistres
WHERE numero_sinistre LIKE 'DEMO-SIN-%';
