<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="Models.MedecinBean, DAO.MedecinDAO.MedecinTop5, java.util.List, java.text.NumberFormat, java.util.Locale" %>
<jsp:include page="../includes/header.jsp">
    <jsp:param name="title" value="Top 5 Médecins" />
</jsp:include>

<%
    List<MedecinTop5> top5 = (List<MedecinTop5>) request.getAttribute("top5");
    Integer totalConsultations = (Integer) request.getAttribute("totalConsultations");
    
    if(top5 == null) top5 = new java.util.ArrayList<>();
    if(totalConsultations == null) totalConsultations = 0;
    
    NumberFormat format = NumberFormat.getInstance(new Locale("fr", "FR"));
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
        0%, 100% { transform: scale(1); }
        50% { transform: scale(1.05); }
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
        from { opacity: 0; }
        to { opacity: 1; }
    }

    @keyframes bounce {
        0%, 100% { transform: translateY(0); }
        50% { transform: translateY(-10px); }
    }

    @keyframes medalGlow {
        0% { text-shadow: 0 0 5px rgba(255,215,0,0.5); }
        50% { text-shadow: 0 0 20px rgba(255,215,0,0.8); }
        100% { text-shadow: 0 0 5px rgba(255,215,0,0.5); }
    }

    .top-page-wrap {
        max-width: 1100px;
        margin: 0 auto;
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

    /* Top Card */
    .top-card {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
        background-size: 200% 200%;
        animation: gradientShift 4s ease infinite;
        padding: 40px 35px;
        border-radius: 24px;
        margin-bottom: 25px;
        text-align: center;
        color: white;
        position: relative;
        overflow: hidden;
    }

    .top-card::before {
        content: '';
        position: absolute;
        top: -50%;
        right: -50%;
        width: 200%;
        height: 200%;
        background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 70%);
        animation: rotate 20s linear infinite;
    }

    .top-card h1 {
        font-size: 32px;
        font-weight: 800;
        margin-bottom: 10px;
        position: relative;
        z-index: 1;
    }

    .top-card p {
        font-size: 14px;
        color: rgba(255,255,255,0.85);
        position: relative;
        z-index: 1;
    }

    .trophy-icon {
        font-size: 48px;
        margin-bottom: 15px;
        position: relative;
        z-index: 1;
        animation: bounce 2s ease-in-out infinite;
    }

    /* Stats Cards */
    .stats-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
        gap: 20px;
        margin-bottom: 30px;
    }

    .stat-card {
        background: white;
        border-radius: 20px;
        padding: 20px;
        text-align: center;
        box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        transition: all 0.3s ease;
        border: 1px solid #e2e8f0;
    }

    .stat-card:hover {
        transform: translateY(-5px);
        box-shadow: 0 8px 25px rgba(102,126,234,0.15);
    }

    .stat-icon {
        font-size: 32px;
        margin-bottom: 10px;
    }

    .stat-value {
        font-size: 28px;
        font-weight: 800;
        color: #667eea;
        margin-bottom: 5px;
    }

    .stat-label {
        font-size: 12px;
        color: #64748b;
        text-transform: uppercase;
        letter-spacing: 1px;
    }

    /* Tableau */
    .table-wrap {
        background: white;
        border-radius: 20px;
        overflow: hidden;
        box-shadow: 0 4px 20px rgba(0,0,0,0.08);
        margin-bottom: 25px;
    }

    .ranking-table {
        width: 100%;
        border-collapse: collapse;
    }

    .ranking-table thead {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    }

    .ranking-table th {
        padding: 15px 12px;
        text-align: left;
        color: white;
        font-weight: 600;
        font-size: 13px;
        text-transform: uppercase;
        letter-spacing: 0.5px;
    }

    .ranking-table td {
        padding: 14px 12px;
        border-bottom: 1px solid #f0f0f0;
        color: #333;
        font-size: 14px;
    }

    .ranking-table tbody tr {
        transition: all 0.3s ease;
    }

    .ranking-table tbody tr:hover {
        background: #f8f9ff;
        transform: scale(1.01);
    }

    /* Rang styles */
    .rank-cell {
        text-align: center;
        font-weight: bold;
        width: 80px;
    }

    .rank-1 {
        background: linear-gradient(135deg, #ffd700 0%, #ffed4e 100%);
        border-left: 4px solid #ffd700;
    }

    .rank-2 {
        background: linear-gradient(135deg, #e0e0e0 0%, #f5f5f5 100%);
        border-left: 4px solid #c0c0c0;
    }

    .rank-3 {
        background: linear-gradient(135deg, #cd7f32 0%, #e8a95b 100%);
        color: white;
        border-left: 4px solid #cd7f32;
    }

    .rank-1 td, .rank-2 td, .rank-3 td {
        font-weight: 600;
    }

    /* Correction des badges - pas d'override de couleur */
    .rank-1 .badge, .rank-2 .badge, .rank-3 .badge {
        background: linear-gradient(135deg, #667eea, #764ba2);
        color: white;
    }

    .medal {
        font-size: 24px;
        margin-right: 8px;
        display: inline-block;
    }

    .rank-1 .medal {
        animation: medalGlow 1.5s ease-in-out infinite;
    }

    /* Badges */
    .badge {
        display: inline-block;
        padding: 4px 12px;
        background: linear-gradient(135deg, #667eea, #764ba2);
        color: white;
        border-radius: 20px;
        font-size: 12px;
        font-weight: 500;
    }

    .consultation-count {
        display: inline-flex;
        align-items: center;
        gap: 5px;
        font-size: 18px;
        font-weight: 700;
        color: #667eea;
    }

    .rate-value {
        font-weight: 600;
        color: #10b981;
    }

    /* Correction pour la 1ère ligne - texte en blanc sur fond or */
    .rank-1 .rate-value,
    .rank-1 .consultation-count {
        color: #5a4a00;
    }
    
    .rank-2 .rate-value,
    .rank-2 .consultation-count {
        color: #4a4a4a;
    }
    
    .rank-3 .rate-value,
    .rank-3 .consultation-count {
        color: #ffffff;
    }

    /* Buttons */
    .btn {
        padding: 12px 24px;
        border-radius: 12px;
        text-decoration: none;
        font-size: 14px;
        font-weight: 600;
        transition: all 0.3s ease;
        display: inline-flex;
        align-items: center;
        gap: 8px;
    }

    .btn-primary {
        background: linear-gradient(135deg, #667eea, #764ba2);
        color: white;
        box-shadow: 0 4px 15px rgba(102,126,234,0.3);
    }

    .btn-primary:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 25px rgba(102,126,234,0.4);
    }

    .btn-secondary {
        background: linear-gradient(135deg, #64748b, #475569);
        color: white;
        box-shadow: 0 4px 15px rgba(100,116,139,0.3);
    }

    .btn-secondary:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 25px rgba(100,116,139,0.4);
    }

    .btn-outline {
        background: transparent;
        border: 2px solid #e2e8f0;
        color: #475569;
    }

    .btn-outline:hover {
        background: #f8fafc;
        border-color: #667eea;
        transform: translateY(-2px);
    }

    /* Actions bar */
    .actions-bar {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 20px;
        flex-wrap: wrap;
        gap: 15px;
    }

    /* Empty state */
    .empty-state {
        text-align: center;
        padding: 60px 20px;
    }

    .empty-icon {
        font-size: 64px;
        margin-bottom: 20px;
        opacity: 0.5;
    }

    .empty-title {
        font-size: 20px;
        font-weight: 600;
        color: #333;
        margin-bottom: 10px;
    }

    .empty-text {
        font-size: 14px;
        color: #666;
        margin-bottom: 20px;
    }

    /* Footer stats */
    .footer-stats {
        background: linear-gradient(135deg, #f8fafc, #f1f5f9);
        border-radius: 16px;
        padding: 20px 25px;
        text-align: center;
        margin-top: 20px;
    }

    .footer-stats strong {
        color: #667eea;
        font-size: 18px;
    }

    /* Quick links */
    .quick-links {
        display: flex;
        gap: 12px;
        justify-content: center;
        flex-wrap: wrap;
        margin-top: 25px;
    }

    @media (max-width: 768px) {
        .top-card h1 { font-size: 24px; }
        .stats-grid { grid-template-columns: 1fr; }
        .ranking-table th, .ranking-table td { font-size: 12px; padding: 10px 8px; }
        .medal { font-size: 18px; }
        .consultation-count { font-size: 14px; }
        .actions-bar { flex-direction: column; align-items: stretch; }
        .btn { justify-content: center; }
    }
</style>

<div class="top-page-wrap">

    <!-- Breadcrumb -->
    <div class="breadcrumb">
        <a href="${pageContext.request.contextPath}/index.jsp">🏠 Accueil</a>
        <span>›</span>
        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list">👨‍⚕️ Médecins</a>
        <span>›</span>
        <span>🏆 Top 5 Médecins</span>
    </div>

    <!-- Top Card -->
    <div class="top-card">
        <div class="trophy-icon">🏆</div>
        <h1>Top 5 des Médecins les plus consultés</h1>
        <p>Classement basé sur le nombre total de rendez-vous</p>
    </div>

    <!-- Stats Grid -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-icon">👨‍⚕️</div>
            <div class="stat-value" id="totalMedecins"><%= top5.size() %></div>
            <div class="stat-label">Médecins classés</div>
        </div>
        <div class="stat-card">
            <div class="stat-icon">📊</div>
            <div class="stat-value"><%= format.format(totalConsultations) %></div>
            <div class="stat-label">Total des consultations</div>
        </div>
        <div class="stat-card">
            <div class="stat-icon">⭐</div>
            <div class="stat-value" id="moyenneConsultations">
                <%= top5.isEmpty() ? 0 : format.format(totalConsultations / top5.size()) %>
            </div>
            <div class="stat-label">Moyenne par médecin</div>
        </div>
    </div>

    <!-- Actions Bar -->
    <div class="actions-bar">
        <div></div>
        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" class="btn btn-secondary">
            ← Retour à la liste des médecins
        </a>
    </div>

    <!-- Tableau -->
    <div class="table-wrap">
        <table class="ranking-table">
            <thead>
                <tr>
                    <th style="width: 80px;">Rang</th>
                    <th>ID</th>
                    <th>Médecin</th>
                    <th>Spécialité</th>
                    <th>Lieu</th>
                    <th style="text-align: center;">Consultations</th>
                    <th>Taux horaire</th>
                </tr>
            </thead>
            <tbody>
                <% if(!top5.isEmpty()) {
                    int rang = 1;
                    for(MedecinTop5 item : top5) {
                        MedecinBean m = item.getMedecin();
                        int nbConsultations = item.getNbConsultations();
                        String rowClass = "";
                        String medal = "";
                        String rankText = "";
                        if(rang == 1) {
                            rowClass = "rank-1";
                            medal = "🥇";
                            rankText = "1er";
                        } else if(rang == 2) {
                            rowClass = "rank-2";
                            medal = "🥈";
                            rankText = "2ème";
                        } else if(rang == 3) {
                            rowClass = "rank-3";
                            medal = "🥉";
                            rankText = "3ème";
                        } else {
                            medal = "📌";
                            rankText = rang + "ème";
                        }
                %>
                <tr class="<%= rowClass %>">
                    <td class="rank-cell">
                        <span class="medal"><%= medal %></span> <%= rankText %>
                    </td>
                    <td><%= m.getIdmed() %></td>
                    <td><strong><%= m.getNommed() %></strong></td>
                    <td><span class="badge"><%= m.getSpecialite() %></span></td>
                    <td>📍 <%= m.getLieu() %></td>
                    <td style="text-align: center;">
                        <span class="consultation-count">
                            📅 <%= nbConsultations %>
                        </span>
                    </td>
                    <td><span class="rate-value"><%= m.getTaux_horaire() %> €/h</span></td>
                </tr>
                <%
                        rang++;
                    }
                } else { %>
                <tr>
                    <td colspan="7" class="empty-state">
                        <div class="empty-icon">📭</div>
                        <div class="empty-title">Aucune donnée de consultation disponible</div>
                        <div class="empty-text">
                            Pour voir le classement, il faut d'abord créer des rendez-vous.
                        </div>
                        <a href="${pageContext.request.contextPath}/RdvServlet?action=create" class="btn btn-primary">
                            ➕ Créer un rendez-vous
                        </a>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>
    </div>

    <!-- Footer Stats -->
    <div class="footer-stats">
        <strong>📊 Statistiques globales</strong><br>
        Total des consultations enregistrées : <strong><%= format.format(totalConsultations) %></strong> rendez-vous
    </div>

    <!-- Quick Links -->
    <div class="quick-links">
        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" class="btn btn-outline">
            👨‍⚕️ Voir tous les médecins
        </a>
        <a href="${pageContext.request.contextPath}/RdvServlet?action=list" class="btn btn-outline">
            📅 Voir tous les rendez-vous
        </a>
        <a href="${pageContext.request.contextPath}/RdvServlet?action=create" class="btn btn-primary">
            ➕ Nouveau rendez-vous
        </a>
    </div>

</div>

<script>
    // Animation des compteurs
    (function() {
        var totalConsultations = <%= totalConsultations %>;
        var totalMedecins = <%= top5.size() %>;
        var moyenne = totalMedecins > 0 ? Math.round(totalConsultations / totalMedecins) : 0;
        
        function animateNumber(element, start, end, duration) {
            if (!element) return;
            var startTime = null;
            
            function animation(currentTime) {
                if (startTime === null) startTime = currentTime;
                var elapsed = currentTime - startTime;
                var progress = Math.min(elapsed / duration, 1);
                var value = Math.floor(start + (end - start) * progress);
                element.textContent = value.toLocaleString('fr-FR');
                
                if (progress < 1) {
                    requestAnimationFrame(animation);
                } else {
                    element.textContent = end.toLocaleString('fr-FR');
                }
            }
            
            requestAnimationFrame(animation);
        }
        
        // Animer les compteurs
        var totalConsultationsEl = document.querySelector('.stat-card:nth-child(2) .stat-value');
        var moyenneEl = document.getElementById('moyenneConsultations');
        
        if (totalConsultationsEl && totalConsultations > 0) {
            animateNumber(totalConsultationsEl, 0, totalConsultations, 1000);
        }
        if (moyenneEl && moyenne > 0) {
            animateNumber(moyenneEl, 0, moyenne, 800);
        }
        
        // Animation des lignes du tableau
        var rows = document.querySelectorAll('.ranking-table tbody tr');
        for (var i = 0; i < rows.length; i++) {
            if (!rows[i].classList.contains('empty-state')) {
                rows[i].style.animation = 'fadeIn 0.5s ease ' + (i * 0.1) + 's both';
            }
        }
        
        // Animation des cartes statistiques
        var statsCards = document.querySelectorAll('.stat-card');
        for (var i = 0; i < statsCards.length; i++) {
            statsCards[i].style.animation = 'slideInUp 0.5s ease ' + (i * 0.15) + 's both';
        }
    })();
</script>

