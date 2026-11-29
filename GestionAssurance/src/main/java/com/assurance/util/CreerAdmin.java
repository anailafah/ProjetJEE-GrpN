package com.assurance.util;

import com.assurance.service.UtilisateurService;

/** À lancer une seule fois (Run As > Java Application), puis à ne pas commiter. */
public class CreerAdmin {
    public static void main(String[] args) {
        try {
            new UtilisateurService().creerAdministrateur(
                    "Admin", "Principal", "admin@exemple.fr", "Admin12345", null, "TOTAL");
            System.out.println(">>> Administrateur créé : admin@exemple.fr / Admin12345");
        } finally {
            HibernateUtil.shutdown();
        }
    }
}