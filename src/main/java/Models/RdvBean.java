package Models;

import java.sql.Date;

public class RdvBean {

    private String idrdv;
    private String idmed;
    private String idpat;
    private Date date_rdv;
    private String heure;
    private String statut;

    // Champs supplémentaires pour les emails
    private String emailPatient;
    private String nomPatient;
    private String nomMedecin;
    private String emailMedecin;

    public RdvBean() {
        this.statut = "en attente"; // Statut par défaut
    }

    public RdvBean(String idrdv, String idmed, String idpat, Date date_rdv, String heure, String statut) {
        this.idrdv = idrdv;
        this.idmed = idmed;
        this.idpat = idpat;
        this.date_rdv = date_rdv;
        this.heure = heure;
        this.statut = statut != null ? statut : "en attente";
    }

    // Getters et Setters
    public String getIdrdv() { return idrdv; }
    public void setIdrdv(String idrdv) { this.idrdv = idrdv; }

    public String getIdmed() { return idmed; }
    public void setIdmed(String idmed) { this.idmed = idmed; }

    public String getIdpat() { return idpat; }
    public void setIdpat(String idpat) { this.idpat = idpat; }

    public Date getDate_rdv() { return date_rdv; }
    public void setDate_rdv(Date date_rdv) { this.date_rdv = date_rdv; }

    public String getHeure() { return heure; }
    public void setHeure(String heure) { this.heure = heure; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public String getEmailPatient() { return emailPatient; }
    public void setEmailPatient(String emailPatient) { this.emailPatient = emailPatient; }

    public String getNomPatient() { return nomPatient; }
    public void setNomPatient(String nomPatient) { this.nomPatient = nomPatient; }

    public String getNomMedecin() { return nomMedecin; }
    public void setNomMedecin(String nomMedecin) { this.nomMedecin = nomMedecin; }

    public String getEmailMedecin() { return emailMedecin; }
    public void setEmailMedecin(String emailMedecin) { this.emailMedecin = emailMedecin; }

    public String getDateHeureFormatee() {
        if (date_rdv == null) return "";
        return date_rdv.toString() + " à " + (heure != null ? heure : "");
    }
}