<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inscription Médecin - MediRendezVous</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .register-container {
            background: white;
            border-radius: 20px;
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.2);
            width: 100%;
            max-width: 600px;
            padding: 40px;
            margin: 20px;
        }
        
        .register-header {
            text-align: center;
            margin-bottom: 30px;
        }
        
        .register-header .icon {
            font-size: 60px;
            margin-bottom: 10px;
        }
        
        .register-header h1 {
            color: #2196F3;
            font-size: 28px;
            margin-bottom: 10px;
        }
        
        .register-header p {
            color: #666;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #333;
            font-weight: 500;
        }
        
        .form-group input, .form-group select {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #e0e0e0;
            border-radius: 10px;
            font-size: 16px;
            transition: border-color 0.3s;
        }
        
        .form-group input:focus, .form-group select:focus {
            outline: none;
            border-color: #2196F3;
        }
        
        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
        }
        
        .btn-register {
            width: 100%;
            padding: 14px;
            background: #2196F3;
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 18px;
            font-weight: bold;
            cursor: pointer;
            transition: transform 0.3s;
        }
        
        .btn-register:hover {
            transform: scale(1.02);
            background: #1976D2;
        }
        
        .login-link {
            text-align: center;
            margin-top: 20px;
            color: #666;
        }
        
        .login-link a {
            color: #2196F3;
            text-decoration: none;
        }
        
        .login-link a:hover {
            text-decoration: underline;
        }
        
        .back-link {
            text-align: center;
            margin-top: 15px;
        }
        
        .back-link a {
            color: #999;
            text-decoration: none;
            font-size: 14px;
        }
        
        .back-link a:hover {
            color: #2196F3;
        }
        
        .error-message {
            background: #f8d7da;
            color: #721c24;
            padding: 12px;
            border-radius: 10px;
            margin-bottom: 20px;
            text-align: center;
        }
        
        .success-message {
            background: #d4edda;
            color: #155724;
            padding: 12px;
            border-radius: 10px;
            margin-bottom: 20px;
            text-align: center;
        }
    </style>
</head>
<body>
    <div class="register-container">
        <div class="register-header">
            <div class="icon">👨‍⚕️</div>
            <h1>Inscription MÉDECIN</h1>
            <p>Créez votre espace médecin</p>
        </div>
        
        <%
            String message = request.getParameter("message");
            String error = request.getParameter("error");
            if (message != null && !message.isEmpty()) {
                out.println("<div class='success-message'>✅ " + message + "</div>");
            }
            if (error != null && !error.isEmpty()) {
                out.println("<div class='error-message'>❌ " + error + "</div>");
            }
        %>
        
        <form action="RegisterMedecinServlet" method="post">
            <div class="form-group">
                <label>🆓 ID Médecin *</label>
                <input type="text" name="idmed" placeholder="Ex: M001" required>
            </div>
            
            <div class="form-group">
                <label>👨‍⚕️ Nom complet *</label>
                <input type="text" name="nommed" placeholder="Dr. Nom Prénom" required>
            </div>
            
            <div class="form-row">
                <div class="form-group">
                    <label>🏥 Spécialité *</label>
                    <select name="specialite" required>
                        <option value="">Sélectionnez</option>
                        <option>Généraliste</option>
                        <option>Cardiologue</option>
                        <option>Dermatologue</option>
                        <option>Pédiatre</option>
                        <option>Gynécologue</option>
                        <option>Ophtalmologue</option>
                        <option>Dentiste</option>
                        <option>Neurologue</option>
                        <option>Psychiatre</option>
                        <option>Radiologue</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>💰 Taux horaire (€) *</label>
                    <input type="number" name="taux_horaire" placeholder="Ex: 50" required>
                </div>
            </div>
            
            <div class="form-group">
                <label>📍 Lieu d'exercice *</label>
                <input type="text" name="lieu" placeholder="Ville / Adresse" required>
            </div>
            
            <div class="form-group">
                <label>📧 Email *</label>
                <input type="email" name="email" placeholder="votre@email.com" required>
            </div>
            
            <div class="form-group">
                <label>📱 Téléphone</label>
                <input type="tel" name="telephone" placeholder="Optionnel">
            </div>
            
            <div class="form-row">
                <div class="form-group">
                    <label>🔒 Mot de passe *</label>
                    <input type="password" name="password" placeholder="Min 6 caractères" required>
                </div>
                <div class="form-group">
                    <label>🔒 Confirmer *</label>
                    <input type="password" name="confirm_password" placeholder="Confirmez" required>
                </div>
            </div>
            
            <button type="submit" class="btn-register">Créer mon compte médecin</button>
        </form>
        
        <div class="login-link">
            Déjà inscrit ? <a href="login.jsp">Se connecter</a>
        </div>
        <div class="back-link">
            <a href="register.jsp">← Changer de type de compte</a>
        </div>
    </div>
</body>
</html>