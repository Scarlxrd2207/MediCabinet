package DAO;

import Models.PatientBean;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PatientDAO {
    
    /**
     * Génère le prochain ID au format P-XXXXX
     */
    private String generateNextId() {
        String sql = "SELECT idpat FROM patient ORDER BY idpat DESC LIMIT 1";
        String lastId = null;
        
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            if (rs.next()) {
                lastId = rs.getString("idpat");
            }
            
        } catch (SQLException e) {
            System.err.println("Erreur génération ID: " + e.getMessage());
        }
        
        if (lastId == null || lastId.isEmpty()) {
            return "P-00001";
        }
        
        String numStr = lastId.substring(2);
        int num = Integer.parseInt(numStr);
        num++;
        
        return String.format("P-%05d", num);
    }
    
    /**
     * Crée un nouveau patient
     */
    public boolean create(PatientBean patient) {
        String newId = generateNextId();
        patient.setIdpat(newId);
        
        // Vérifier que l'âge est calculé
        if (patient.getAge() <= 0 && patient.getDatenais() != null) {
            int age = calculerAge(patient.getDatenais());
            patient.setAge(age);
        }
        
        String sql = "INSERT INTO patient (idpat, nom_pat, datenais, email, age) VALUES (?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, patient.getIdpat());
            pstmt.setString(2, patient.getNom_pat());
            pstmt.setDate(3, new java.sql.Date(patient.getDatenais().getTime()));
            pstmt.setString(4, patient.getEmail());
            pstmt.setInt(5, patient.getAge());
            
            int result = pstmt.executeUpdate();
            System.out.println("Patient créé: " + patient.getIdpat() + " - " + patient.getNom_pat() + " - Âge: " + patient.getAge());
            return result > 0;
            
        } catch (SQLException e) {
            System.err.println("Erreur ajout patient: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Récupère tous les patients
     */
    public List<PatientBean> getAll() {
        List<PatientBean> patients = new ArrayList<>();
        String sql = "SELECT * FROM patient ORDER BY idpat";
        
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                PatientBean patient = new PatientBean();
                patient.setIdpat(rs.getString("idpat"));
                patient.setNom_pat(rs.getString("nom_pat"));
                patient.setDatenais(rs.getDate("datenais"));
                patient.setEmail(rs.getString("email"));
                patient.setAge(rs.getInt("age"));
                patients.add(patient);
            }
            
        } catch (SQLException e) {
            System.err.println("Erreur récupération patients: " + e.getMessage());
            e.printStackTrace();
        }
        
        return patients;
    }
    
    /**
     * Récupère un patient par son ID
     */
    public PatientBean getById(String idpat) {
        String sql = "SELECT * FROM patient WHERE idpat = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, idpat);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                PatientBean patient = new PatientBean();
                patient.setIdpat(rs.getString("idpat"));
                patient.setNom_pat(rs.getString("nom_pat"));
                patient.setDatenais(rs.getDate("datenais"));
                patient.setEmail(rs.getString("email"));
                patient.setAge(rs.getInt("age"));
                return patient;
            }
            
        } catch (SQLException e) {
            System.err.println("Erreur recherche patient par ID: " + e.getMessage());
            e.printStackTrace();
        }
        
        return null;
    }
    
    /**
     * Recherche des patients par nom
     */
    public List<PatientBean> searchByNom(String nom) {
        List<PatientBean> patients = new ArrayList<>();
        String sql = "SELECT * FROM patient WHERE nom_pat LIKE ? ORDER BY nom_pat";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, "%" + nom + "%");
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                PatientBean patient = new PatientBean();
                patient.setIdpat(rs.getString("idpat"));
                patient.setNom_pat(rs.getString("nom_pat"));
                patient.setDatenais(rs.getDate("datenais"));
                patient.setEmail(rs.getString("email"));
                patient.setAge(rs.getInt("age"));
                patients.add(patient);
            }
            
        } catch (SQLException e) {
            System.err.println("Erreur recherche patient par nom: " + e.getMessage());
            e.printStackTrace();
        }
        
        return patients;
    }
    
    /**
     * Met à jour un patient
     */
    public boolean update(PatientBean patient) {
        // Recalculer l'âge si la date de naissance a changé ou si l'âge n'est pas défini
        if (patient.getAge() <= 0 && patient.getDatenais() != null) {
            int age = calculerAge(patient.getDatenais());
            patient.setAge(age);
        }
        
        String sql = "UPDATE patient SET nom_pat = ?, datenais = ?, email = ?, age = ? WHERE idpat = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, patient.getNom_pat());
            pstmt.setDate(2, new java.sql.Date(patient.getDatenais().getTime()));
            pstmt.setString(3, patient.getEmail());
            pstmt.setInt(4, patient.getAge());  // IMPORTANT: Mise à jour de l'âge
            pstmt.setString(5, patient.getIdpat());
            
            int result = pstmt.executeUpdate();
            System.out.println("Patient modifié: " + patient.getIdpat() + " - " + patient.getNom_pat() + " - Nouvel âge: " + patient.getAge());
            return result > 0;
            
        } catch (SQLException e) {
            System.err.println("Erreur update patient: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Supprime un patient
     */
    public boolean delete(String idpat) {
        // Vérifier d'abord si le patient a des rendez-vous
        if (hasRendezVous(idpat)) {
            System.err.println("Impossible de supprimer le patient " + idpat + " : il a des rendez-vous associés");
            return false;
        }
        
        String sql = "DELETE FROM patient WHERE idpat = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, idpat);
            int result = pstmt.executeUpdate();
            System.out.println("Patient supprimé: " + idpat);
            return result > 0;
            
        } catch (SQLException e) {
            System.err.println("Erreur delete patient: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Vérifie si un patient a des rendez-vous
     */
    private boolean hasRendezVous(String idpat) {
        String sql = "SELECT COUNT(*) FROM rendezvous WHERE idpat = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, idpat);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
            
        } catch (SQLException e) {
            System.err.println("Erreur vérification rendez-vous: " + e.getMessage());
        }
        
        return false;
    }
    
    /**
     * Vérifie si un patient existe
     */
    public boolean exists(String idpat) {
        String sql = "SELECT COUNT(*) FROM patient WHERE idpat = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, idpat);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
            
        } catch (SQLException e) {
            System.err.println("Erreur vérification existence: " + e.getMessage());
            e.printStackTrace();
        }
        
        return false;
    }
    
    /**
     * Compte le nombre total de patients
     */
    public int count() {
        String sql = "SELECT COUNT(*) FROM patient";
        
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            if (rs.next()) {
                return rs.getInt(1);
            }
            
        } catch (SQLException e) {
            System.err.println("Erreur comptage patients: " + e.getMessage());
            e.printStackTrace();
        }
        
        return 0;
    }
    
    /**
     * Calcule l'âge à partir de la date de naissance
     */
    private int calculerAge(java.util.Date dateNaissance) {
        if (dateNaissance == null) return 0;
        
        java.util.Calendar today = java.util.Calendar.getInstance();
        java.util.Calendar birth = java.util.Calendar.getInstance();
        birth.setTime(dateNaissance);
        
        int age = today.get(java.util.Calendar.YEAR) - birth.get(java.util.Calendar.YEAR);
        
        // Vérifier si l'anniversaire est déjà passé cette année
        if (today.get(java.util.Calendar.MONTH) < birth.get(java.util.Calendar.MONTH) ||
            (today.get(java.util.Calendar.MONTH) == birth.get(java.util.Calendar.MONTH) &&
             today.get(java.util.Calendar.DAY_OF_MONTH) < birth.get(java.util.Calendar.DAY_OF_MONTH))) {
            age--;
        }
        
        return Math.max(0, age);
    }
    
    /**
     * Récupère le prochain ID disponible
     */
    public String getNextId() {
        return generateNextId();
    }
    
    /**
     * Met à jour l'âge de tous les patients (utile pour la maintenance)
     */
    public void updateAllAges() {
        List<PatientBean> patients = getAll();
        int updated = 0;
        
        for (PatientBean patient : patients) {
            if (patient.getDatenais() != null) {
                int newAge = calculerAge(patient.getDatenais());
                if (newAge != patient.getAge()) {
                    patient.setAge(newAge);
                    if (update(patient)) {
                        updated++;
                    }
                }
            }
        }
        
        System.out.println("Mise à jour des âges terminée. " + updated + " patient(s) mis à jour.");
    }
}