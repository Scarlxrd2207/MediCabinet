package Models;

import java.util.Date;
import java.util.Calendar;

public class PatientBean {
    
    private String idpat;
    private String nom_pat;
    private Date datenais;
    private String email;
    private int age;  // Ajout du champ age
    
    // Constructeurs
    public PatientBean() {}
    
    public PatientBean(String idpat, String nom_pat, Date datenais, String email) {
        this.idpat = idpat;
        this.nom_pat = nom_pat;
        this.datenais = datenais;
        this.email = email;
        this.age = calculerAge(datenais);  // Calcul automatique de l'âge
    }
    
    public PatientBean(String idpat, String nom_pat, Date datenais, String email, int age) {
        this.idpat = idpat;
        this.nom_pat = nom_pat;
        this.datenais = datenais;
        this.email = email;
        this.age = age;
    }
    
    // Getters et Setters
    public String getIdpat() { 
        return idpat; 
    }
    
    public void setIdpat(String idpat) { 
        this.idpat = idpat; 
    }
    
    public String getNom_pat() { 
        return nom_pat; 
    }
    
    public void setNom_pat(String nom_pat) { 
        this.nom_pat = nom_pat; 
    }
    
    public Date getDatenais() { 
        return datenais; 
    }
    
    public void setDatenais(Date datenais) { 
        this.datenais = datenais;
        this.age = calculerAge(datenais);  // Recalculer l'âge quand la date change
    }
    
    public String getEmail() { 
        return email; 
    }
    
    public void setEmail(String email) { 
        this.email = email; 
    }
    
    public int getAge() { 
        return age; 
    }
    
    public void setAge(int age) { 
        this.age = age; 
    }
    
    /**
     * Calcule l'âge précis à partir de la date de naissance
     * @param dateNaissance La date de naissance
     * @return L'âge en années
     */
    private int calculerAge(Date dateNaissance) {
        if (dateNaissance == null) return 0;
        
        Calendar today = Calendar.getInstance();
        Calendar birth = Calendar.getInstance();
        birth.setTime(dateNaissance);
        
        int age = today.get(Calendar.YEAR) - birth.get(Calendar.YEAR);
        
        // Vérifier si l'anniversaire est déjà passé cette année
        if (today.get(Calendar.MONTH) < birth.get(Calendar.MONTH) ||
            (today.get(Calendar.MONTH) == birth.get(Calendar.MONTH) &&
             today.get(Calendar.DAY_OF_MONTH) < birth.get(Calendar.DAY_OF_MONTH))) {
            age--;
        }
        
        return Math.max(0, age);
    }
    
    /**
     * Calcule l'âge dynamiquement (sans stockage)
     * Utile si l'âge n'est pas stocké en base
     */
    public int getAgeCalcule() {
        return calculerAge(this.datenais);
    }
    
    /**
     * Vérifie si le patient est majeur (18 ans ou plus)
     */
    public boolean estMajeur() {
        return getAge() >= 18;
    }
    
    /**
     * Vérifie si le patient est mineur (moins de 18 ans)
     */
    public boolean estMineur() {
        return getAge() < 18 && getAge() > 0;
    }
    
    /**
     * Vérifie si le patient est senior (65 ans ou plus)
     */
    public boolean estSenior() {
        return getAge() >= 65;
    }
    
    /**
     * Vérifie si le patient est enfant (moins de 12 ans)
     */
    public boolean estEnfant() {
        return getAge() < 12;
    }
    
    /**
     * Vérifie si le patient est adolescent (entre 12 et 17 ans)
     */
    public boolean estAdolescent() {
        return getAge() >= 12 && getAge() <= 17;
    }
    
    /**
     * Vérifie si le patient est adulte (entre 18 et 64 ans)
     */
    public boolean estAdulte() {
        return getAge() >= 18 && getAge() <= 64;
    }
    
    /**
     * Retourne la catégorie d'âge du patient
     */
    public String getCategorieAge() {
        if (estEnfant()) return "Enfant";
        if (estAdolescent()) return "Adolescent";
        if (estAdulte()) return "Adulte";
        if (estSenior()) return "Senior";
        return "Non défini";
    }
    
    /**
     * Valide les données du patient
     * @return true si les données sont valides
     */
    public boolean isValid() {
        if (nom_pat == null || nom_pat.trim().length() < 3) return false;
        if (email == null || !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) return false;
        if (datenais == null) return false;
        int ageCalc = calculerAge(datenais);
        if (ageCalc < 0 || ageCalc > 120) return false;
        return true;
    }
    
    /**
     * Retourne les erreurs de validation
     */
    public String getValidationErrors() {
        StringBuilder errors = new StringBuilder();
        if (nom_pat == null || nom_pat.trim().length() < 3) {
            errors.append("Le nom doit contenir au moins 3 caractères. ");
        }
        if (email == null || !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            errors.append("Email invalide. ");
        }
        if (datenais == null) {
            errors.append("Date de naissance requise. ");
        } else {
            int ageCalc = calculerAge(datenais);
            if (ageCalc < 0 || ageCalc > 120) {
                errors.append("Âge invalide (0-120 ans). ");
            }
        }
        return errors.toString();
    }
    
    @Override
    public String toString() {
        return "PatientBean{" +
                "idpat='" + idpat + '\'' +
                ", nom_pat='" + nom_pat + '\'' +
                ", datenais=" + datenais +
                ", email='" + email + '\'' +
                ", age=" + age +
                '}';
    }
    
    @Override
    public boolean equals(Object obj) {
        if (this == obj) return true;
        if (obj == null || getClass() != obj.getClass()) return false;
        PatientBean that = (PatientBean) obj;
        return idpat != null && idpat.equals(that.idpat);
    }
    
    @Override
    public int hashCode() {
        return idpat != null ? idpat.hashCode() : 0;
    }
}