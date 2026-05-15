package DAO;

import Models.PatientBean;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PatientDAO {
    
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
    
    public boolean create(PatientBean patient) {
        String newId = generateNextId();
        patient.setIdpat(newId);
        
        String sql = "INSERT INTO patient (idpat, nom_pat, datenais, email) VALUES (?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, patient.getIdpat());
            pstmt.setString(2, patient.getNom_pat());
            pstmt.setDate(3, new java.sql.Date(patient.getDatenais().getTime()));
            pstmt.setString(4, patient.getEmail());
            
            int result = pstmt.executeUpdate();
            System.out.println("Patient créé: " + patient.getIdpat() + " - " + patient.getNom_pat());
            return result > 0;
            
        } catch (SQLException e) {
            System.err.println("Erreur ajout patient: " + e.getMessage());
            return false;
        }
    }
    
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
                patients.add(patient);
            }
            
        } catch (SQLException e) {
            System.err.println("Erreur récupération patients: " + e.getMessage());
        }
        
        return patients;
    }
    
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
                rs.close();
                return patient;
            }
            rs.close();
            
        } catch (SQLException e) {
            System.err.println("Erreur recherche patient: " + e.getMessage());
        }
        
        return null;
    }
    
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
                patients.add(patient);
            }
            rs.close();
            
        } catch (SQLException e) {
            System.err.println("Erreur recherche patient: " + e.getMessage());
        }
        
        return patients;
    }
    
    public boolean update(PatientBean patient) {
        String sql = "UPDATE patient SET nom_pat = ?, datenais = ?, email = ? WHERE idpat = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, patient.getNom_pat());
            pstmt.setDate(2, new java.sql.Date(patient.getDatenais().getTime()));
            pstmt.setString(3, patient.getEmail());
            pstmt.setString(4, patient.getIdpat());
            
            int result = pstmt.executeUpdate();
            System.out.println("Patient modifié: " + patient.getIdpat());
            return result > 0;
            
        } catch (SQLException e) {
            System.err.println("Erreur update patient: " + e.getMessage());
            return false;
        }
    }
    
    public boolean delete(String idpat) {
        String sql = "DELETE FROM patient WHERE idpat = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, idpat);
            int result = pstmt.executeUpdate();
            System.out.println("Patient supprimé: " + idpat);
            return result > 0;
            
        } catch (SQLException e) {
            System.err.println("Erreur delete patient: " + e.getMessage());
            return false;
        }
    }
    
    public boolean exists(String idpat) {
        String sql = "SELECT COUNT(*) FROM patient WHERE idpat = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, idpat);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
            rs.close();
            
        } catch (SQLException e) {
            System.err.println("Erreur vérification: " + e.getMessage());
        }
        
        return false;
    }
    
    public int count() {
        String sql = "SELECT COUNT(*) FROM patient";
        
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            if (rs.next()) {
                return rs.getInt(1);
            }
            
        } catch (SQLException e) {
            System.err.println("Erreur comptage: " + e.getMessage());
        }
        
        return 0;
    }
    
    public String getNextId() {
        return generateNextId();
    }
}