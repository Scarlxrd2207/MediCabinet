package Models;

public class MedecinBean {
    
    private String idmed;
    private String nommed;
    private String specialite;
    private int taux_horaire;  // Garder int car la base utilise INT
    private String lieu;
    
    public MedecinBean() {}
    
    public MedecinBean(String idmed, String nommed, String specialite, int taux_horaire, String lieu) {
        this.idmed = idmed;
        this.nommed = nommed;
        this.specialite = specialite;
        this.taux_horaire = taux_horaire;
        this.lieu = lieu;
    }
    
    // Getters et Setters
    public String getIdmed() { 
        return idmed; 
    }
    
    public void setIdmed(String idmed) { 
        this.idmed = idmed; 
    }
    
    public String getNommed() { 
        return nommed; 
    }
    
    public void setNommed(String nommed) { 
        this.nommed = nommed; 
    }
    
    public String getSpecialite() { 
        return specialite; 
    }
    
    public void setSpecialite(String specialite) { 
        this.specialite = specialite; 
    }
    
    public int getTaux_horaire() { 
        return taux_horaire; 
    }
    
    public void setTaux_horaire(int taux_horaire) { 
        this.taux_horaire = taux_horaire; 
    }
    
    public String getLieu() { 
        return lieu; 
    }
    
    public void setLieu(String lieu) { 
        this.lieu = lieu; 
    }
    
    // Méthodes utilitaires
    public String getTauxFormate() {
        return String.format("%d €", taux_horaire);
    }
    
    public boolean isValid() {
        return nommed != null && !nommed.trim().isEmpty() &&
               specialite != null && !specialite.trim().isEmpty() &&
               taux_horaire > 0 &&
               lieu != null && !lieu.trim().isEmpty();
    }
    
    @Override
    public String toString() {
        return "MedecinBean{" +
                "idmed='" + idmed + '\'' +
                ", nommed='" + nommed + '\'' +
                ", specialite='" + specialite + '\'' +
                ", taux_horaire=" + taux_horaire +
                ", lieu='" + lieu + '\'' +
                '}';
    }
}