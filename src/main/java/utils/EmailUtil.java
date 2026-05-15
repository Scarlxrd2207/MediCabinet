package utils;

import javax.mail.*;
import javax.mail.internet.*;
import java.util.Properties;

public class EmailUtil {
    
    /**
     * Envoie un email de confirmation de rendez-vous
     */
    public static boolean envoyerEmailConfirmation(String destinataire, String nomPatient, 
                                                    String nomMedecin, String dateRdv, String idRdv) {
        System.out.println("=== ENVOI EMAIL CONFIRMATION ===");
        System.out.println("Destinataire: " + destinataire);
        System.out.println("Patient: " + nomPatient);
        System.out.println("Médecin: " + nomMedecin);
        System.out.println("Date: " + dateRdv);
        System.out.println("ID RDV: " + idRdv);
        
        String sujet = "✅ Confirmation de votre rendez-vous médical - " + idRdv;
        String contenu = construireEmailConfirmation(nomPatient, nomMedecin, dateRdv, idRdv);
        return envoyerEmail(destinataire, sujet, contenu);
    }
    
    /**
     * Envoie un email d'annulation de rendez-vous
     */
    public static boolean envoyerEmailAnnulation(String destinataire, String nomPatient, 
                                                  String nomMedecin, String dateRdv, String idRdv) {
        System.out.println("=== ENVOI EMAIL ANNULATION ===");
        System.out.println("Destinataire: " + destinataire);
        System.out.println("Patient: " + nomPatient);
        System.out.println("Médecin: " + nomMedecin);
        System.out.println("Date: " + dateRdv);
        System.out.println("ID RDV: " + idRdv);
        
        String sujet = "❌ Annulation de votre rendez-vous médical - " + idRdv;
        String contenu = construireEmailAnnulation(nomPatient, nomMedecin, dateRdv, idRdv);
        return envoyerEmail(destinataire, sujet, contenu);
    }
    
    /**
     * Construit le contenu HTML de l'email de confirmation
     */
    private static String construireEmailConfirmation(String nomPatient, String nomMedecin, 
                                                       String dateRdv, String idRdv) {
        return "<!DOCTYPE html>" +
               "<html>" +
               "<head><meta charset='UTF-8'></head>" +
               "<body style='font-family: Arial, sans-serif;'>" +
               "<div style='max-width: 600px; margin: auto; background: white; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1);'>" +
               "<div style='background: linear-gradient(135deg, #28a745 0%, #20c997 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0;'>" +
               "<h1 style='margin: 0;'>🏥 Cabinet Médical</h1>" +
               "<p style='margin: 10px 0 0;'>Confirmation de rendez-vous</p>" +
               "</div>" +
               "<div style='padding: 30px;'>" +
               "<h2 style='color: #28a745;'>✅ Rendez-vous confirmé</h2>" +
               "<p>Bonjour <strong>" + (nomPatient != null ? nomPatient : "Patient") + "</strong>,</p>" +
               "<p>Votre rendez-vous médical a été <strong style='color: #28a745;'>confirmé</strong> avec succès.</p>" +
               "<div style='background: #f8f9fa; padding: 15px; border-radius: 8px; margin: 20px 0;'>" +
               "<h3 style='margin-top: 0; color: #333;'>📋 Détails du rendez-vous :</h3>" +
               "<p style='margin: 5px 0;'><strong>👨‍⚕️ Médecin :</strong> " + (nomMedecin != null ? nomMedecin : "Non spécifié") + "</p>" +
               "<p style='margin: 5px 0;'><strong>📅 Date et heure :</strong> " + (dateRdv != null ? dateRdv : "Non spécifiée") + "</p>" +
               "<p style='margin: 5px 0;'><strong>🆔 ID Rendez-vous :</strong> " + (idRdv != null ? idRdv : "Non spécifié") + "</p>" +
               "</div>" +
               "<p>Pour toute modification ou annulation, veuillez contacter votre médecin.</p>" +
               "<p>Cordialement,<br><strong>L'équipe du Cabinet Médical</strong></p>" +
               "</div>" +
               "<div style='background: #f8f9fa; padding: 20px; text-align: center; color: #666; font-size: 12px; border-radius: 0 0 10px 10px;'>" +
               "<p>Ceci est un email automatique, merci de ne pas y répondre.</p>" +
               "<p>&copy; 2024 Cabinet Médical - Votre santé, notre priorité</p>" +
               "</div>" +
               "</div>" +
               "</body>" +
               "</html>";
    }
    
    /**
     * Construit le contenu HTML de l'email d'annulation
     */
    private static String construireEmailAnnulation(String nomPatient, String nomMedecin, 
                                                     String dateRdv, String idRdv) {
        return "<!DOCTYPE html>" +
               "<html>" +
               "<head><meta charset='UTF-8'></head>" +
               "<body style='font-family: Arial, sans-serif;'>" +
               "<div style='max-width: 600px; margin: auto; background: white; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1);'>" +
               "<div style='background: linear-gradient(135deg, #dc3545 0%, #c82333 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0;'>" +
               "<h1 style='margin: 0;'>🏥 Cabinet Médical</h1>" +
               "<p style='margin: 10px 0 0;'>Annulation de rendez-vous</p>" +
               "</div>" +
               "<div style='padding: 30px;'>" +
               "<h2 style='color: #dc3545;'>❌ Rendez-vous annulé</h2>" +
               "<p>Bonjour <strong>" + (nomPatient != null ? nomPatient : "Patient") + "</strong>,</p>" +
               "<p>Nous vous confirmons l'<strong style='color: #dc3545;'>annulation</strong> de votre rendez-vous médical.</p>" +
               "<div style='background: #f8f9fa; padding: 15px; border-radius: 8px; margin: 20px 0;'>" +
               "<h3 style='margin-top: 0; color: #333;'>📋 Détails du rendez-vous annulé :</h3>" +
               "<p style='margin: 5px 0;'><strong>👨‍⚕️ Médecin :</strong> " + (nomMedecin != null ? nomMedecin : "Non spécifié") + "</p>" +
               "<p style='margin: 5px 0;'><strong>📅 Date et heure :</strong> " + (dateRdv != null ? dateRdv : "Non spécifiée") + "</p>" +
               "<p style='margin: 5px 0;'><strong>🆔 ID Rendez-vous :</strong> " + (idRdv != null ? idRdv : "Non spécifié") + "</p>" +
               "</div>" +
               "<p>Vous pouvez prendre un nouveau rendez-vous à tout moment depuis notre plateforme.</p>" +
               "<p>Cordialement,<br><strong>L'équipe du Cabinet Médical</strong></p>" +
               "</div>" +
               "<div style='background: #f8f9fa; padding: 20px; text-align: center; color: #666; font-size: 12px; border-radius: 0 0 10px 10px;'>" +
               "<p>Ceci est un email automatique, merci de ne pas y répondre.</p>" +
               "<p>&copy; 2024 Cabinet Médical - Votre santé, notre priorité</p>" +
               "</div>" +
               "</div>" +
               "</body>" +
               "</html>";
    }
    
    /**
     * Méthode principale d'envoi d'email
     */
    private static boolean envoyerEmail(String destinataire, String sujet, String contenuHtml) {
        
        // Vérifier si la configuration est valide
        if (EmailConfig.EMAIL_FROM.equals("votre.email@gmail.com") || 
            EmailConfig.EMAIL_PASSWORD.equals("votre_mot_de_passe")) {
            System.err.println("❌ Erreur: Veuillez configurer vos identifiants email dans EmailConfig.java");
            return false;
        }
        
        Properties props = new Properties();
        props.put("mail.smtp.host", EmailConfig.SMTP_HOST);
        props.put("mail.smtp.port", EmailConfig.SMTP_PORT);
        props.put("mail.smtp.auth", String.valueOf(EmailConfig.SMTP_AUTH));
        props.put("mail.smtp.starttls.enable", String.valueOf(EmailConfig.SMTP_STARTTLS));
        
        // Pour Gmail
        if (EmailConfig.SMTP_HOST.equals("smtp.gmail.com")) {
            props.put("mail.smtp.ssl.trust", "smtp.gmail.com");
        }
        
        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(EmailConfig.EMAIL_FROM, EmailConfig.EMAIL_PASSWORD);
            }
        });
        
        try {
            MimeMessage message = new MimeMessage(session);
            
            // CORRECTION ICI : Utiliser InternetAddress sans le nom
            // ou utiliser la méthode setFrom avec un seul paramètre
            message.setFrom(new InternetAddress(EmailConfig.EMAIL_FROM));
            
            // Ajouter le nom d'affichage avec setFrom
            // Alternative : message.setFrom(new InternetAddress(EmailConfig.EMAIL_FROM, "Cabinet Médical"));
            // Si vous voulez le nom, décommentez la ligne ci-dessous et commentez celle du dessus
            // message.setFrom(new InternetAddress(EmailConfig.EMAIL_FROM));
            // message.setFrom(new InternetAddress(EmailConfig.EMAIL_FROM, "Cabinet Médical"));
            
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(destinataire));
            message.setSubject(sujet, "UTF-8");
            message.setContent(contenuHtml, "text/html; charset=utf-8");
            
            Transport.send(message);
            System.out.println("✅ Email envoyé avec succès à : " + destinataire);
            return true;
            
        } catch (MessagingException e) {
            System.err.println("❌ Erreur lors de l'envoi de l'email : " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
}