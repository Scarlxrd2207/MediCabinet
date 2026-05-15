package DAO;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DatabaseConnection {
    
    private static final String URL = "jdbc:mysql://localhost:3306/monjsp?useSSL=false&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = "";
    
    // Supprimer la connexion statique - c'est la cause du problème
    
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            System.out.println("Driver MySQL chargé avec succès");
        } catch (ClassNotFoundException e) {
            System.err.println("Erreur chargement driver MySQL: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    // Retourne une NOUVELLE connexion à chaque appel
    public static Connection getConnection() throws SQLException {
        Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
        System.out.println("Nouvelle connexion à la base 'monjsp' créée !");
        return conn;
    }
    
    // Méthode utilitaire pour fermer une connexion
    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
                System.out.println("Connexion fermée");
            } catch (SQLException e) {
                System.err.println("Erreur fermeture connexion: " + e.getMessage());
                e.printStackTrace();
            }
        }
    }
}