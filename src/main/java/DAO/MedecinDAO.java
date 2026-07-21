package DAO;

import Models.MedecinBean;
import java.sql.*;
import java.util.*;

public class MedecinDAO {

    // ==================== CONNECTION ====================
    private Connection getConn() throws SQLException {
        return DatabaseConnection.getConnection();
    }

    // ==================== ID AUTO ====================
    private String generateNextId() {
        String sql = "SELECT idmed FROM medecin ORDER BY idmed DESC LIMIT 1";

        try (Connection conn = getConn();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            if (rs.next()) {
                String lastId = rs.getString("idmed");
                if (lastId != null && lastId.contains("-")) {
                    String numStr = lastId.split("-")[1];
                    int num = Integer.parseInt(numStr);
                    return String.format("M-%05d", num + 1);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return "M-00001";
    }

    // ==================== CREATE ====================
    public boolean create(MedecinBean m) {
        String sql = "INSERT INTO medecin (idmed, nommed, specialite, taux_horaire, lieu) VALUES (?, ?, ?, ?, ?)";

        m.setIdmed(generateNextId());

        try (Connection conn = getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, m.getIdmed());
            ps.setString(2, m.getNommed());
            ps.setString(3, m.getSpecialite());
            ps.setInt(4, m.getTaux_horaire());
            ps.setString(5, m.getLieu());

            int result = ps.executeUpdate();
            System.out.println("Médecin créé: " + m.getIdmed() + " - " + m.getNommed());
            return result > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // ==================== GET ALL ====================
    public List<MedecinBean> getAll() {
        List<MedecinBean> list = new ArrayList<>();
        String sql = "SELECT * FROM medecin ORDER BY nommed";

        try (Connection conn = getConn();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            while (rs.next()) {
                list.add(map(rs));
            }
            System.out.println("Nombre de médecins récupérés: " + list.size());

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }
    
    // ==================== RECHERCHE PAR NOM ET SPECIALITE ====================
    public List<MedecinBean> searchByNomAndSpecialite(String nom, String specialite) {
        List<MedecinBean> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM medecin WHERE 1=1");
        List<Object> params = new ArrayList<>();
        
        if (nom != null && !nom.trim().isEmpty()) {
            sql.append(" AND nommed LIKE ?");
            params.add("%" + nom.trim() + "%");
        }
        
        if (specialite != null && !specialite.trim().isEmpty() && !"all".equals(specialite)) {
            sql.append(" AND specialite = ?");
            params.add(specialite.trim());
        }
        
        sql.append(" ORDER BY nommed");
        
        try (Connection conn = getConn();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                list.add(map(rs));
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        return list;
    }
    
    // ==================== RECHERCHE PAR NOM SEUL ====================
    public List<MedecinBean> searchByNom(String nom) {
        List<MedecinBean> list = new ArrayList<>();
        String sql = "SELECT * FROM medecin WHERE nommed LIKE ? ORDER BY nommed";
        
        try (Connection conn = getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, "%" + nom + "%");
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                list.add(map(rs));
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        return list;
    }
    
    // ==================== RECHERCHE PAR SPECIALITE SEULE ====================
    public List<MedecinBean> searchBySpecialite(String specialite) {
        List<MedecinBean> list = new ArrayList<>();
        String sql = "SELECT * FROM medecin WHERE specialite = ? ORDER BY nommed";
        
        try (Connection conn = getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, specialite);
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                list.add(map(rs));
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        return list;
    }

    // ==================== GET TOP 5 MEDECINS LES PLUS CONSULTES ====================
    public List<MedecinTop5> getTop5Medecins() {
        List<MedecinTop5> list = new ArrayList<>();
        String sql = "SELECT m.*, COUNT(r.idrdv) as nb_consultations " +
                     "FROM medecin m " +
                     "LEFT JOIN rdv r ON m.idmed = r.idmed " +
                     "GROUP BY m.idmed " +
                     "ORDER BY nb_consultations DESC " +
                     "LIMIT 5";

        try (Connection conn = getConn();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            while (rs.next()) {
                MedecinBean medecin = map(rs);
                int nbConsultations = rs.getInt("nb_consultations");
                list.add(new MedecinTop5(medecin, nbConsultations));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ==================== COUNT TOTAL CONSULTATIONS ====================
    public int getTotalConsultations() {
        String sql = "SELECT COUNT(*) FROM rdv";
        
        try (Connection conn = getConn();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            if (rs.next()) {
                return rs.getInt(1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        
        return 0;
    }

    // ==================== GET BY ID ====================
    public MedecinBean getById(String id) {
        String sql = "SELECT * FROM medecin WHERE idmed=?";
        
        System.out.println("Recherche médecin par ID: " + id);

        try (Connection conn = getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, id);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                MedecinBean m = map(rs);
                System.out.println("Médecin trouvé: " + m.getNommed());
                return m;
            } else {
                System.out.println("Aucun médecin trouvé avec l'ID: " + id);
            }

        } catch (Exception e) {
            System.err.println("Erreur getById: " + e.getMessage());
            e.printStackTrace();
        }

        return null;
    }

    // ==================== UPDATE ====================
    public boolean update(MedecinBean m) {
        String sql = "UPDATE medecin SET nommed=?, specialite=?, taux_horaire=?, lieu=? WHERE idmed=?";

        try (Connection conn = getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, m.getNommed());
            ps.setString(2, m.getSpecialite());
            ps.setInt(3, m.getTaux_horaire());
            ps.setString(4, m.getLieu());
            ps.setString(5, m.getIdmed());

            int result = ps.executeUpdate();
            System.out.println("=== UPDATE ===");
            System.out.println("ID: " + m.getIdmed());
            System.out.println("Nom: " + m.getNommed());
            System.out.println("Spécialité: " + m.getSpecialite());
            System.out.println("Taux: " + m.getTaux_horaire());
            System.out.println("Lieu: " + m.getLieu());
            System.out.println("Lignes affectées: " + result);
            return result > 0;

        } catch (Exception e) {
            System.err.println("Erreur update: " + e.getMessage());
            e.printStackTrace();
        }

        return false;
    }

    // ==================== DELETE ====================
    public boolean delete(String id) {
        try (Connection conn = getConn()) {
            // Vérifier si le médecin a des rendez-vous
            String check = "SELECT COUNT(*) FROM rdv WHERE idmed=?";
            PreparedStatement ps1 = conn.prepareStatement(check);
            ps1.setString(1, id);

            ResultSet rs = ps1.executeQuery();
            if (rs.next() && rs.getInt(1) > 0) {
                System.out.println("Impossible de supprimer: le médecin a des rendez-vous");
                return false;
            }

            String sql = "DELETE FROM medecin WHERE idmed=?";
            PreparedStatement ps2 = conn.prepareStatement(sql);
            ps2.setString(1, id);

            int result = ps2.executeUpdate();
            System.out.println("Médecin supprimé: " + id);
            return result > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // ==================== SPECIALITES ====================
    public List<String> getSpecialites() {
        List<String> list = new ArrayList<>();
        String sql = "SELECT DISTINCT specialite FROM medecin ORDER BY specialite";

        try (Connection conn = getConn();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            while (rs.next()) {
                list.add(rs.getString("specialite"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ==================== SEARCH ====================
    public List<MedecinBean> search(String keyword) {
        List<MedecinBean> list = new ArrayList<>();
        String sql = "SELECT * FROM medecin WHERE nommed LIKE ? OR specialite LIKE ? ORDER BY nommed";

        try (Connection conn = getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, "%" + keyword + "%");
            ps.setString(2, "%" + keyword + "%");

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(map(rs));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ==================== FILTER BY SPECIALITE ====================
    public List<MedecinBean> getBySpecialite(String spec) {
        List<MedecinBean> list = new ArrayList<>();
        String sql = "SELECT * FROM medecin WHERE specialite=? ORDER BY nommed";

        try (Connection conn = getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, spec);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(map(rs));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ==================== COUNT ====================
    public int count() {
        String sql = "SELECT COUNT(*) FROM medecin";

        try (Connection conn = getConn();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            if (rs.next()) {
                return rs.getInt(1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    // ==================== GET NEXT ID ====================
    public String getNextId() {
        return generateNextId();
    }

    // ==================== MAP ====================
    private MedecinBean map(ResultSet rs) throws SQLException {
        MedecinBean m = new MedecinBean();
        m.setIdmed(rs.getString("idmed"));
        m.setNommed(rs.getString("nommed"));
        m.setSpecialite(rs.getString("specialite"));
        m.setTaux_horaire(rs.getInt("taux_horaire"));
        m.setLieu(rs.getString("lieu"));
        return m;
    }

    // ==================== CLASSE INTERNE POUR LE TOP 5 ====================
    public static class MedecinTop5 {
        private MedecinBean medecin;
        private int nbConsultations;
        
        public MedecinTop5(MedecinBean medecin, int nbConsultations) {
            this.medecin = medecin;
            this.nbConsultations = nbConsultations;
        }
        
        public MedecinBean getMedecin() { 
            return medecin; 
        }
        
        public int getNbConsultations() { 
            return nbConsultations; 
        }
        
        public String getIdmed() {
            return medecin.getIdmed();
        }
        
        public String getNommed() {
            return medecin.getNommed();
        }
        
        public String getSpecialite() {
            return medecin.getSpecialite();
        }
        
        public int getTaux_horaire() {
            return medecin.getTaux_horaire();
        }
        
        public String getLieu() {
            return medecin.getLieu();
        }
    }
}