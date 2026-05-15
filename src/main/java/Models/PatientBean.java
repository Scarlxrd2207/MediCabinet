package Models;

import java.util.Date;

public class PatientBean {
    
    private String idpat;
    private String nom_pat;
    private Date datenais;
    private String email;
    
    public PatientBean() {}
    
    public PatientBean(String idpat, String nom_pat, Date datenais, String email) {
        this.idpat = idpat;
        this.nom_pat = nom_pat;
        this.datenais = datenais;
        this.email = email;
    }
    
    public String getIdpat() { return idpat; }
    public void setIdpat(String idpat) { this.idpat = idpat; }
    public String getNom_pat() { return nom_pat; }
    public void setNom_pat(String nom_pat) { this.nom_pat = nom_pat; }
    public Date getDatenais() { return datenais; }
    public void setDatenais(Date datenais) { this.datenais = datenais; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    
    public int getAge() {
        if (datenais == null) return 0;
        Date aujourdhui = new Date();
        long diff = aujourdhui.getTime() - datenais.getTime();
        return (int) (diff / (1000L * 60 * 60 * 24 * 365));
    }
}