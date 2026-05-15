<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Choisir votre profil - MediRendezVous</title>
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
        
        .choice-container {
            background: white;
            border-radius: 20px;
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.2);
            width: 100%;
            max-width: 900px;
            padding: 40px;
            margin: 20px;
        }
        
        .choice-header {
            text-align: center;
            margin-bottom: 40px;
        }
        
        .choice-header h1 {
            color: #667eea;
            font-size: 32px;
            margin-bottom: 10px;
        }
        
        .choice-header p {
            color: #666;
            font-size: 18px;
        }
        
        .choice-cards {
            display: flex;
            gap: 30px;
            justify-content: center;
            flex-wrap: wrap;
            margin-bottom: 30px;
        }
        
        .card {
            background: #f8f9fa;
            border-radius: 15px;
            padding: 40px 30px;
            text-align: center;
            width: 280px;
            cursor: pointer;
            transition: all 0.3s ease;
            border: 2px solid transparent;
        }
        
        .card:hover {
            transform: translateY(-10px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.15);
        }
        
        .card.selected {
            border-color: #667eea;
            background: linear-gradient(135deg, #f0f4ff 0%, #e8eeff 100%);
        }
        
        .card-icon {
            font-size: 70px;
            margin-bottom: 20px;
        }
        
        .card h3 {
            color: #333;
            font-size: 24px;
            margin-bottom: 10px;
        }
        
        .card p {
            color: #666;
            font-size: 14px;
            line-height: 1.6;
        }
        
        .btn-continuer {
            display: block;
            width: 100%;
            max-width: 300px;
            margin: 0 auto;
            padding: 15px 30px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 50px;
            font-size: 18px;
            font-weight: bold;
            cursor: pointer;
            transition: transform 0.3s;
            text-align: center;
            text-decoration: none;
        }
        
        .btn-continuer:hover {
            transform: scale(1.02);
        }
        
        .btn-continuer:disabled {
            opacity: 0.5;
            cursor: not-allowed;
            transform: none;
        }
        
        .back-link {
            text-align: center;
            margin-top: 20px;
        }
        
        .back-link a {
            color: #666;
            text-decoration: none;
        }
        
        .back-link a:hover {
            color: #667eea;
        }
        
        @media (max-width: 768px) {
            .choice-container {
                padding: 20px;
            }
            .card {
                width: 100%;
                max-width: 280px;
            }
        }
    </style>
</head>
<body>
    <div class="choice-container">
        <div class="choice-header">
            <h1>📝 Créer un compte</h1>
            <p>Choisissez le type de profil que vous souhaitez créer</p>
        </div>
        
        <form id="choiceForm" action="register_patient.jsp" method="get">
            <div class="choice-cards">
                <div class="card" data-role="patient" onclick="selectRole('patient')">
                    <div class="card-icon">👤</div>
                    <h3>PATIENT</h3>
                    <p>Prenez rendez-vous avec des médecins, consultez vos horaires et gérez vos consultations.</p>
                </div>
                
                <div class="card" data-role="medecin" onclick="selectRole('medecin')">
                    <div class="card-icon">👨‍⚕️</div>
                    <h3>MÉDECIN</h3>
                    <p>Gérez vos disponibilités, consultez vos rendez-vous et suivez vos patients.</p>
                </div>
            </div>
            
            <input type="hidden" name="role" id="selectedRole" value="">
            
            <button type="submit" class="btn-continuer" id="continueBtn" disabled>
                Continuer →
            </button>
        </form>
        
        <div class="back-link">
            <a href="index.jsp">← Retour à l'accueil</a>
        </div>
    </div>
    
    <script>
        function selectRole(role) {
            // Supprimer la classe 'selected' de toutes les cartes
            const cards = document.querySelectorAll('.card');
            cards.forEach(card => {
                card.classList.remove('selected');
            });
            
            // Ajouter la classe 'selected' à la carte choisie
            const selectedCard = document.querySelector('.card[data-role="' + role + '"]');
            selectedCard.classList.add('selected');
            
            // Mettre à jour le champ caché
            document.getElementById('selectedRole').value = role;
            
            // Activer le bouton
            const btn = document.getElementById('continueBtn');
            btn.disabled = false;
            
            // Changer le formulaire vers la bonne page
            if (role === 'patient') {
                document.getElementById('choiceForm').action = 'register_patient.jsp';
            } else {
                document.getElementById('choiceForm').action = 'register_medecin.jsp';
            }
        }
    </script>
</body>
</html>