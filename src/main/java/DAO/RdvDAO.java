package DAO;

import Models.RdvBean;
import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class RdvDAO {
    
    // ==================== VÉRIFICATION DISPONIBILITÉ ====================
    public boolean isHoraireDisponible(String idmed, LocalDate date, String heure) {
        String sql = "SELECT COUNT(*) FROM rdv WHERE idmed = ? AND date_rdv = ? AND heure = ? AND statut != 'annulé'";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, idmed);
            pstmt.setDate(2, Date.valueOf(date));
            pstmt.setString(3, heure);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                int count = rs.getInt(1);
                System.out.println("Disponibilité - Médecin: " + idmed + ", Date: " + date + ", Heure: " + heure + " - RDV existants: " + count);
                return count == 0;
            }
            return true;
        } catch (SQLException e) {
            System.err.println("Erreur vérification disponibilité: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            try { if (rs != null) rs.close(); } catch (SQLException e) {}
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {}
            try { if (conn != null) DatabaseConnection.closeConnection(conn); } catch (Exception e) {}
        }
    }
    
    // ==================== CREATE ====================
    public boolean create(RdvBean rdv) {
        System.out.println("=== CRÉATION RDV ===");
        System.out.println("Médecin: " + rdv.getIdmed());
        System.out.println("Patient: " + rdv.getIdpat());
        System.out.println("Date: " + rdv.getDate_rdv());
        System.out.println("Heure: " + rdv.getHeure());
        
        // Vérifier la disponibilité
        if (!isHoraireDisponible(rdv.getIdmed(), rdv.getDate_rdv().toLocalDate(), rdv.getHeure())) {
            System.err.println("❌ Horaire non disponible");
            return false;
        }
        
        String sql = "INSERT INTO rdv (idrdv, idmed, idpat, date_rdv, heure, statut) VALUES (?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            String newId = generateNextId();
            rdv.setIdrdv(newId);
            System.out.println("ID généré: " + newId);
            
            conn = DatabaseConnection.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, rdv.getIdrdv());
            pstmt.setString(2, rdv.getIdmed());
            pstmt.setString(3, rdv.getIdpat());
            pstmt.setDate(4, rdv.getDate_rdv());
            pstmt.setString(5, rdv.getHeure());
            pstmt.setString(6, "en attente");
            
            int result = pstmt.executeUpdate();
            System.out.println("Résultat insertion: " + result);
            
            if (result > 0) {
                System.out.println("✅ RDV créé avec succès! ID: " + newId);
                return true;
            } else {
                System.err.println("❌ Aucune ligne insérée");
                return false;
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Erreur SQL: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {}
            try { if (conn != null) DatabaseConnection.closeConnection(conn); } catch (Exception e) {}
        }
    }

    // ==================== UPDATE ====================
    public boolean update(RdvBean rdv) {
        System.out.println("=== UPDATE RDV ===");
        System.out.println("ID: " + rdv.getIdrdv());
        System.out.println("Médecin: " + rdv.getIdmed());
        System.out.println("Patient: " + rdv.getIdpat());
        System.out.println("Date: " + rdv.getDate_rdv());
        System.out.println("Heure: " + rdv.getHeure());
        System.out.println("Statut: " + rdv.getStatut());
        
        // Vérifier la disponibilité si la date ou l'heure a changé
        RdvBean existing = getById(rdv.getIdrdv());
        if (existing != null) {
            boolean dateHeureChanged = !existing.getDate_rdv().equals(rdv.getDate_rdv()) || 
                                       !existing.getHeure().equals(rdv.getHeure());
            if (dateHeureChanged) {
                System.out.println("Date ou heure modifiée - Vérification disponibilité...");
                if (!isHoraireDisponible(rdv.getIdmed(), rdv.getDate_rdv().toLocalDate(), rdv.getHeure())) {
                    System.err.println("❌ Nouvel horaire non disponible");
                    return false;
                }
                System.out.println("✅ Nouvel horaire disponible");
            }
        }
        
        String sql = "UPDATE rdv SET idmed=?, idpat=?, date_rdv=?, heure=?, statut=? WHERE idrdv=?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, rdv.getIdmed());
            pstmt.setString(2, rdv.getIdpat());
            pstmt.setDate(3, rdv.getDate_rdv());
            pstmt.setString(4, rdv.getHeure());
            pstmt.setString(5, rdv.getStatut());
            pstmt.setString(6, rdv.getIdrdv());
            
            int result = pstmt.executeUpdate();
            System.out.println("Résultat update: " + result + " ligne(s) affectée(s)");
            return result > 0;
        } catch (SQLException e) {
            System.err.println("Erreur update: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {}
            try { if (conn != null) DatabaseConnection.closeConnection(conn); } catch (Exception e) {}
        }
    }

    // ==================== UPDATE STATUT ====================
    public boolean updateStatut(String idrdv, String nouveauStatut) {
        String sql = "UPDATE rdv SET statut=? WHERE idrdv=?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, nouveauStatut);
            pstmt.setString(2, idrdv);
            
            int result = pstmt.executeUpdate();
            System.out.println("Statut mis à jour pour " + idrdv + " vers " + nouveauStatut + " - Résultat: " + result);
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {}
            try { if (conn != null) DatabaseConnection.closeConnection(conn); } catch (Exception e) {}
        }
    }

    // ==================== READ ALL ====================
    public List<RdvBean> getAll() {
        List<RdvBean> list = new ArrayList<>();
        String sql = "SELECT * FROM rdv ORDER BY date_rdv DESC, heure ASC";
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            stmt = conn.createStatement();
            rs = stmt.executeQuery(sql);
            
            while (rs.next()) {
                RdvBean r = new RdvBean();
                r.setIdrdv(rs.getString("idrdv"));
                r.setIdmed(rs.getString("idmed"));
                r.setIdpat(rs.getString("idpat"));
                r.setDate_rdv(rs.getDate("date_rdv"));
                r.setHeure(rs.getString("heure"));
                r.setStatut(rs.getString("statut"));
                list.add(r);
            }
            System.out.println("Nombre de RDV récupérés: " + list.size());
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (SQLException e) {}
            try { if (stmt != null) stmt.close(); } catch (SQLException e) {}
            try { if (conn != null) DatabaseConnection.closeConnection(conn); } catch (Exception e) {}
        }
        return list;
    }

    // ==================== READ BY ID ====================
    public RdvBean getById(String id) {
        String sql = "SELECT * FROM rdv WHERE idrdv=?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, id);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                RdvBean r = new RdvBean();
                r.setIdrdv(rs.getString("idrdv"));
                r.setIdmed(rs.getString("idmed"));
                r.setIdpat(rs.getString("idpat"));
                r.setDate_rdv(rs.getDate("date_rdv"));
                r.setHeure(rs.getString("heure"));
                r.setStatut(rs.getString("statut"));
                System.out.println("RDV trouvé: " + id + " - Statut: " + r.getStatut());
                return r;
            } else {
                System.out.println("RDV non trouvé: " + id);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (SQLException e) {}
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {}
            try { if (conn != null) DatabaseConnection.closeConnection(conn); } catch (Exception e) {}
        }
        return null;
    }
    
    // ==================== READ BY ID WITH DETAILS ====================
    public RdvBean getByIdWithDetails(String idrdv) {
        String sql = "SELECT r.*, p.nom_pat, p.email as email_patient, m.nommed " +
                     "FROM rdv r " +
                     "LEFT JOIN patient p ON r.idpat = p.idpat " +
                     "LEFT JOIN medecin m ON r.idmed = m.idmed " +
                     "WHERE r.idrdv = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, idrdv);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                RdvBean rdv = new RdvBean();
                rdv.setIdrdv(rs.getString("idrdv"));
                rdv.setIdmed(rs.getString("idmed"));
                rdv.setIdpat(rs.getString("idpat"));
                rdv.setDate_rdv(rs.getDate("date_rdv"));
                rdv.setHeure(rs.getString("heure"));
                rdv.setStatut(rs.getString("statut"));
                rdv.setNomPatient(rs.getString("nom_pat"));
                rdv.setEmailPatient(rs.getString("email_patient"));
                rdv.setNomMedecin(rs.getString("nommed"));
                return rdv;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (SQLException e) {}
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {}
            try { if (conn != null) DatabaseConnection.closeConnection(conn); } catch (Exception e) {}
        }
        return null;
    }
    
    // ==================== DELETE ====================
    public boolean delete(String id) {
        String sql = "DELETE FROM rdv WHERE idrdv=?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, id);
            int result = pstmt.executeUpdate();
            System.out.println("RDV supprimé: " + id + " - Résultat: " + result);
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {}
            try { if (conn != null) DatabaseConnection.closeConnection(conn); } catch (Exception e) {}
        }
    }
    
    // ==================== GÉNÉRATION ID ====================
    private String generateNextId() {
        String sql = "SELECT idrdv FROM rdv ORDER BY idrdv DESC LIMIT 1";
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            stmt = conn.createStatement();
            rs = stmt.executeQuery(sql);
            
            if (rs.next()) {
                String lastId = rs.getString(1);
                if (lastId != null && lastId.length() > 4) {
                    try {
                        int num = Integer.parseInt(lastId.substring(4)) + 1;
                        return String.format("RDV-%05d", num);
                    } catch (NumberFormatException e) {
                        return "RDV-00001";
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (SQLException e) {}
            try { if (stmt != null) stmt.close(); } catch (SQLException e) {}
            try { if (conn != null) DatabaseConnection.closeConnection(conn); } catch (Exception e) {}
        }
        return "RDV-00001";
    }
    
    public String getNextId() {
        return generateNextId();
    }
    
    public int count() {
        String sql = "SELECT COUNT(*) FROM rdv";
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            stmt = conn.createStatement();
            rs = stmt.executeQuery(sql);
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (SQLException e) {}
            try { if (stmt != null) stmt.close(); } catch (SQLException e) {}
            try { if (conn != null) DatabaseConnection.closeConnection(conn); } catch (Exception e) {}
        }
        return 0;
    }
    
    // ==================== HORAIRES DISPONIBLES ====================
    public List<String> getHorairesDisponibles(String idmed, LocalDate date) {
        List<String> horairesDisponibles = new ArrayList<>();
        String[] horaires = {"08:00", "08:30", "09:00", "09:30", "10:00", "10:30",
                             "11:00", "11:30", "12:00", "12:30", "13:00", "13:30",
                             "14:00", "14:30", "15:00", "15:30", "16:00", "16:30",
                             "17:00", "17:30"};
        
        List<String> horairesPris = getHorairesIndisponibles(idmed, date);
        
        for (String h : horaires) {
            if (!horairesPris.contains(h)) {
                horairesDisponibles.add(h);
            }
        }
        return horairesDisponibles;
    }
    
    public List<String> getHorairesIndisponibles(String idmed, LocalDate date) {
        List<String> horairesIndisponibles = new ArrayList<>();
        String sql = "SELECT heure FROM rdv WHERE idmed = ? AND date_rdv = ? AND statut != 'annulé'";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, idmed);
            pstmt.setDate(2, Date.valueOf(date));
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                horairesIndisponibles.add(rs.getString("heure"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (SQLException e) {}
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {}
            try { if (conn != null) DatabaseConnection.closeConnection(conn); } catch (Exception e) {}
        }
        return horairesIndisponibles;
    }
}