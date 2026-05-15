<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="DAO.DatabaseConnection" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Test Connexion Base monjsp</title>
    <style>
        body { font-family: Arial; margin: 30px; }
        .success { color: green; font-weight: bold; background: #d4edda; padding: 10px; border-radius: 5px; }
        .error { color: red; font-weight: bold; background: #f8d7da; padding: 10px; border-radius: 5px; }
        table { border-collapse: collapse; width: 100%; margin-top: 15px; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #4CAF50; color: white; }
    </style>
</head>
<body>
    <h1>🔌 Test de Connexion à la Base 'monjsp'</h1>
    
    <%
        out.println("<h3>1️⃣ Vérification du Driver MySQL</h3>");
        try {
            Class.forName("com.mysql.jdbc.Driver");
            out.println("<div class='success'>✅ Driver MySQL chargé avec succès</div>");
        } catch (ClassNotFoundException e) {
            out.println("<div class='error'>❌ Driver MySQL non trouvé !</div>");
        }
        
        out.println("<h3>2️⃣ Connexion à la base 'monjsp'</h3>");
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            if (conn != null && !conn.isClosed()) {
                out.println("<div class='success'>✅ Connexion réussie à la base 'monjsp' !</div>");
                
                // Tester une requête
                Statement stmt = conn.createStatement();
                ResultSet rs = stmt.executeQuery("SELECT COUNT(*) as nb FROM medecin");
                rs.next();
                out.println("<p>📋 Nombre de médecins : " + rs.getInt("nb") + "</p>");
                rs.close();
                stmt.close();
                
            } else {
                out.println("<div class='error'>❌ Échec de connexion</div>");
            }
        } catch (SQLException e) {
            out.println("<div class='error'>❌ Erreur SQL: " + e.getMessage() + "</div>");
        }
        
        // Fermer la connexion
        if (conn != null && !conn.isClosed()) {
            DatabaseConnection.closeConnection();
            out.println("<p>🔒 Connexion fermée</p>");
        }
    %>
    
    <hr>
    <p><a href="index.jsp">Retour à l'accueil</a></p>
</body>
</html>