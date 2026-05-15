<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="Models.MedecinBean, java.util.List, java.time.LocalDate, java.time.LocalTime, java.time.format.DateTimeFormatter, java.util.Map" %>
<jsp:include page="../includes/header.jsp">
    <jsp:param name="title" value="Horaires Disponibles" />
</jsp:include>

<%
    String error = request.getParameter("error");
    if(error == null) error = (String) request.getAttribute("error");
    
    MedecinBean medecin = (MedecinBean) request.getAttribute("medecin");
    List<String> horairesDisponibles = (List<String>) request.getAttribute("horairesDisponibles");
    List<String> horairesIndisponibles = (List<String>) request.getAttribute("horairesIndisponibles");
    String dateSelectionnee = (String) request.getAttribute("dateSelectionnee");
    
    // Tous les horaires possibles (8h00 - 18h00 par tranche de 30 min)
    String[] tousLesHoraires = {
        "08:00", "08:30", "09:00", "09:30", "10:00", "10:30",
        "11:00", "11:30", "12:00", "12:30", "13:00", "13:30",
        "14:00", "14:30", "15:00", "15:30", "16:00", "16:30",
        "17:00", "17:30"
    };
    
    LocalDate today = LocalDate.now();
    LocalTime now = LocalTime.now();
    String todayStr = today.toString();
    
    if(dateSelectionnee == null) dateSelectionnee = todayStr;
    
    DateTimeFormatter affichageFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    String dateAffichage = LocalDate.parse(dateSelectionnee).format(affichageFormatter);
    
    // Compter les disponibilités
    int totalDisponibles = horairesDisponibles != null ? horairesDisponibles.size() : 0;
    int totalIndisponibles = horairesIndisponibles != null ? horairesIndisponibles.size() : 0;
    
    boolean isToday = dateSelectionnee.equals(todayStr);
%>

<style>
    /* ===== ANIMATIONS ET STYLES DYNAMIQUES ===== */
    @keyframes slideInUp {
        from {
            opacity: 0;
            transform: translateY(30px);
        }
        to {
            opacity: 1;
            transform: translateY(0);
        }
    }

    @keyframes pulse {
        0%, 100% { transform: scale(1); opacity: 1; }
        50% { transform: scale(1.05); opacity: 0.8; }
    }

    @keyframes gradientShift {
        0% { background-position: 0% 50%; }
        50% { background-position: 100% 50%; }
        100% { background-position: 0% 50%; }
    }

    @keyframes rotate {
        from { transform: rotate(0deg); }
        to { transform: rotate(360deg); }
    }

    @keyframes fadeIn {
        from { opacity: 0; transform: translateY(10px); }
        to { opacity: 1; transform: translateY(0); }
    }

    .horaires-page-wrap {
        max-width: 1000px;
        margin: 20px auto;
        animation: slideInUp 0.6s ease-out;
    }

    /* Breadcrumb */
    .breadcrumb {
        display: flex;
        align-items: center;
        gap: 8px;
        font-size: 13px;
        color: #64748b;
        margin-bottom: 20px;
    }

    .breadcrumb a {
        color: #667eea;
        text-decoration: none;
        font-weight: 500;
        transition: all 0.3s ease;
    }

    .breadcrumb a:hover { 
        color: #764ba2;
        transform: translateX(2px);
    }
    
    .breadcrumb span { color: #94a3b8; }

    /* Info Card */
    .info-card {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        padding: 25px;
        border-radius: 20px;
        margin-bottom: 25px;
        color: white;
        position: relative;
        overflow: hidden;
    }

    .info-card::before {
        content: '';
        position: absolute;
        top: -50%;
        right: -50%;
        width: 200%;
        height: 200%;
        background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 70%);
        animation: rotate 20s linear infinite;
    }

    .info-card p {
        margin: 10px 0;
        position: relative;
        z-index: 1;
    }

    .info-card p strong {
        font-weight: 700;
        opacity: 0.9;
    }

    /* Date Selector */
    .date-selector {
        background: white;
        padding: 20px;
        border-radius: 16px;
        margin-bottom: 25px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        flex-wrap: wrap;
        gap: 15px;
        box-shadow: 0 4px 15px rgba(0,0,0,0.08);
        border: 1px solid #e2e8f0;
    }

    .date-form {
        display: flex;
        gap: 10px;
        align-items: center;
        flex-wrap: wrap;
    }

    .date-form label {
        font-weight: 600;
        color: #475569;
    }

    .date-form input {
        padding: 10px 15px;
        border: 2px solid #e2e8f0;
        border-radius: 10px;
        font-size: 14px;
        transition: all 0.3s ease;
    }

    .date-form input:focus {
        outline: none;
        border-color: #667eea;
        box-shadow: 0 0 0 3px rgba(102,126,234,0.1);
    }

    /* Legend */
    .legend {
        display: flex;
        gap: 25px;
        margin-bottom: 25px;
        padding: 15px 20px;
        background: #f8fafc;
        border-radius: 12px;
        flex-wrap: wrap;
        border: 1px solid #e2e8f0;
    }

    .legend-item {
        display: flex;
        align-items: center;
        gap: 10px;
        font-size: 13px;
    }

    .legend-color {
        width: 24px;
        height: 24px;
        border-radius: 8px;
    }

    .legend-color.dispo { background: linear-gradient(135deg, #22c55e, #16a34a); }
    .legend-color.indispo { background: linear-gradient(135deg, #ef4444, #dc2626); }
    .legend-color.passe { background: linear-gradient(135deg, #6c757d, #495057); }

    /* Stats Cards */
    .stats-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
        gap: 15px;
        margin-bottom: 25px;
    }

    .stat-card {
        background: white;
        border-radius: 16px;
        padding: 15px;
        text-align: center;
        box-shadow: 0 4px 12px rgba(0,0,0,0.08);
        border: 1px solid #e2e8f0;
        transition: all 0.3s ease;
    }

    .stat-card:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 20px rgba(102,126,234,0.15);
    }

    .stat-value {
        font-size: 28px;
        font-weight: 800;
        color: #667eea;
    }

    .stat-label {
        font-size: 12px;
        color: #64748b;
        text-transform: uppercase;
        letter-spacing: 1px;
        margin-top: 5px;
    }

    /* Horaires Grid */
    .horaires-grid {
        display: grid;
        grid-template-columns: repeat(auto-fill, minmax(110px, 1fr));
        gap: 12px;
        margin: 20px 0;
    }

    .horaire-card {
        padding: 12px;
        text-align: center;
        border-radius: 12px;
        font-weight: 600;
        font-size: 14px;
        transition: all 0.3s ease;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 8px;
    }

    .horaire-disponible {
        background: linear-gradient(135deg, #d4edda, #c3e6cb);
        color: #155724;
        border: 1px solid #c3e6cb;
        text-decoration: none;
    }

    .horaire-disponible:hover {
        background: linear-gradient(135deg, #28a745, #218838);
        color: white;
        transform: scale(1.05);
        box-shadow: 0 4px 12px rgba(40,167,69,0.3);
    }

    .horaire-indisponible {
        background: linear-gradient(135deg, #f8d7da, #f5c6cb);
        color: #721c24;
        border: 1px solid #f5c6cb;
        cursor: not-allowed;
        opacity: 0.7;
    }

    .horaire-passe {
        background: linear-gradient(135deg, #e9ecef, #dee2e6);
        color: #6c757d;
        border: 1px solid #dee2e6;
        cursor: not-allowed;
        text-decoration: line-through;
        position: relative;
        opacity: 0.6;
    }

    .horaire-passe::after {
        content: '✖';
        margin-left: 5px;
        font-size: 12px;
        font-weight: bold;
        color: #dc3545;
    }

    /* Badge aujourd'hui */
    .today-badge {
        display: inline-flex;
        align-items: center;
        gap: 5px;
        background: rgba(255,255,255,0.2);
        padding: 4px 12px;
        border-radius: 50px;
        font-size: 11px;
        font-weight: 600;
        margin-left: 10px;
    }

    /* Buttons */
    .btn {
        padding: 10px 20px;
        border-radius: 10px;
        text-decoration: none;
        font-size: 14px;
        font-weight: 600;
        transition: all 0.3s ease;
        display: inline-flex;
        align-items: center;
        gap: 8px;
        border: none;
        cursor: pointer;
    }

    .btn-primary {
        background: linear-gradient(135deg, #667eea, #764ba2);
        color: white;
    }

    .btn-primary:hover {
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(102,126,234,0.4);
    }

    .btn-secondary {
        background: linear-gradient(135deg, #64748b, #475569);
        color: white;
    }

    .btn-secondary:hover {
        transform: translateY(-2px);
    }

    .btn-success {
        background: linear-gradient(135deg, #22c55e, #16a34a);
        color: white;
    }

    .btn-success:hover {
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(34,197,94,0.4);
    }

    .btn-info {
        background: linear-gradient(135deg, #06b6d4, #0891b2);
        color: white;
    }

    .btn-info:hover {
        transform: translateY(-2px);
    }

    .section-title {
        font-size: 18px;
        font-weight: 700;
        color: #1a1a2e;
        margin: 20px 0 15px 0;
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .action-buttons {
        display: flex;
        gap: 15px;
        justify-content: center;
        flex-wrap: wrap;
        margin-top: 25px;
        padding-top: 20px;
        border-top: 1px solid #e2e8f0;
    }

    .alert-err {
        background: linear-gradient(135deg, #fef2f2, #fee2e2);
        color: #991b1b;
        padding: 14px 20px;
        border-left: 4px solid #ef4444;
        border-radius: 12px;
        font-size: 14px;
        margin-bottom: 20px;
        display: flex;
        align-items: center;
        gap: 12px;
        font-weight: 500;
        animation: slideInUp 0.5s ease;
    }

    @media (max-width: 768px) {
        .horaires-grid { grid-template-columns: repeat(auto-fill, minmax(90px, 1fr)); }
        .horaire-card { padding: 8px; font-size: 12px; }
        .date-selector { flex-direction: column; align-items: stretch; }
        .date-form { justify-content: center; }
        .stats-grid { grid-template-columns: 1fr; }
    }
</style>

<div class="horaires-page-wrap">

    <!-- Breadcrumb -->
    <div class="breadcrumb">
        <a href="${pageContext.request.contextPath}/index.jsp">🏠 Accueil</a>
        <span>›</span>
        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list">👨‍⚕️ Médecins</a>
        <span>›</span>
        <span>📅 Horaires disponibles</span>
    </div>

    <!-- Alerte erreur -->
    <% if(error != null && !error.isEmpty()) { %>
        <div class="alert-err">
            <span>⚠️</span> 
            <span><%= error %></span>
        </div>
    <% } %>

    <% if(medecin != null) { %>
    <!-- Info Card -->
    <div class="info-card">
        <p><strong>👨‍⚕️ Médecin :</strong> <%= medecin.getIdmed() %> - <%= medecin.getNommed() %></p>
        <p><strong>🏷️ Spécialité :</strong> <%= medecin.getSpecialite() %></p>
        <p><strong>📍 Lieu :</strong> <%= medecin.getLieu() %></p>
        <p><strong>💰 Taux horaire :</strong> <%= medecin.getTaux_horaire() %> €/h</p>
    </div>

    <!-- Date Selector -->
    <div class="date-selector">
        <form action="${pageContext.request.contextPath}/MedecinServlet" method="get" class="date-form">
            <input type="hidden" name="action" value="showHoraires">
            <input type="hidden" name="idmed" value="<%= medecin.getIdmed() %>">
            <label for="date"><strong>📅 Choisir une date :</strong></label>
            <input type="date" id="date" name="date" value="<%= dateSelectionnee %>" min="<%= todayStr %>">
            <button type="submit" class="btn btn-primary">🔍 Voir les horaires</button>
        </form>
        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" class="btn btn-secondary">
            ← Retour à la liste
        </a>
    </div>

    <!-- Legend -->
    <div class="legend">
        <div class="legend-item">
            <div class="legend-color dispo"></div>
            <span>✅ Disponible - Cliquez pour prendre RDV</span>
        </div>
        <div class="legend-item">
            <div class="legend-color indispo"></div>
            <span>❌ Indisponible (déjà réservé)</span>
        </div>
        <div class="legend-item">
            <div class="legend-color passe"></div>
            <span>⌛ Horaire passé (non disponible)</span>
        </div>
    </div>

    <!-- Section Title -->
    <div class="section-title">
        <span>🕐</span> Horaires pour le <strong><%= dateAffichage %></strong>
        <% if(isToday) { %>
            <span class="today-badge">Aujourd'hui</span>
        <% } %>
    </div>

    <!-- Stats Cards -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-value"><%= totalDisponibles %></div>
            <div class="stat-label">Créneaux disponibles</div>
        </div>
        <div class="stat-card">
            <div class="stat-value"><%= totalIndisponibles %></div>
            <div class="stat-label">Créneaux réservés</div>
        </div>
        <div class="stat-card">
            <div class="stat-value"><%= tousLesHoraires.length %></div>
            <div class="stat-label">Total créneaux/jour</div>
        </div>
    </div>

    <!-- Horaires Grid -->
    <div class="horaires-grid">
        <%
            for(String horaire : tousLesHoraires) {
                boolean estDisponible = horairesDisponibles != null && horairesDisponibles.contains(horaire);
                boolean estIndisponible = horairesIndisponibles != null && horairesIndisponibles.contains(horaire);
                boolean estPasse = false;
                
                // Vérifier si l'horaire est déjà passé (uniquement si la date est aujourd'hui)
                if(isToday) {
                    LocalTime horaireTime = LocalTime.parse(horaire);
                    if(horaireTime.isBefore(now)) {
                        estPasse = true;
                    }
                }
                
                // Si l'horaire n'est ni disponible ni indisponible, il est disponible par défaut
                if (!estIndisponible && !estPasse) {
                    estDisponible = true;
                }
                
                if(estPasse) {
                    // Horaire passé - rouge barré
        %>
                <div class="horaire-card horaire-passe">
                    <%= horaire %>
                </div>
        <%
                } else if(estDisponible && !estIndisponible) {
                    // Horaire disponible - lien cliquable
                    String urlRDV = request.getContextPath() + "/RdvServlet?action=create"
                        + "&idmed=" + medecin.getIdmed()
                        + "&date=" + dateSelectionnee
                        + "&heure=" + horaire;
        %>
                <a href="<%= urlRDV %>" 
                   class="horaire-card horaire-disponible"
                   onclick="return confirm('✅ Prendre rendez-vous avec Dr <%= medecin.getNommed() %> le <%= dateAffichage %> à <%= horaire %> ?')">
                    <%= horaire %> ✅
                </a>
        <%
                } else {
                    // Horaire indisponible - grisé
        %>
                <div class="horaire-card horaire-indisponible">
                    <%= horaire %> ❌
                </div>
        <%
                }
            }
        %>
    </div>

    <!-- Action Buttons -->
    <div class="action-buttons">
        <a href="${pageContext.request.contextPath}/RdvServlet?action=create" class="btn btn-success">
            📅 Prendre un rendez-vous
        </a>
        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" class="btn btn-info">
            👨‍⚕️ Voir tous les médecins
        </a>
        <a href="${pageContext.request.contextPath}/RdvServlet?action=list" class="btn btn-secondary">
            📋 Voir les rendez-vous
        </a>
    </div>

    <% } else { %>
        <div class="alert-err">
            <span>⚠️</span> 
            <span>Médecin non trouvé</span>
        </div>
    <% } %>

</div>

<script>
    // Animation des cartes au chargement
    document.addEventListener('DOMContentLoaded', function() {
        var horaires = document.querySelectorAll('.horaire-card');
        for (var i = 0; i < horaires.length; i++) {
            horaires[i].style.animation = 'fadeIn 0.4s ease ' + (i * 0.02) + 's both';
        }
        
        var statsCards = document.querySelectorAll('.stat-card');
        for (var i = 0; i < statsCards.length; i++) {
            statsCards[i].style.animation = 'slideInUp 0.5s ease ' + (i * 0.1) + 's both';
        }
    });
</script>

