<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="Models.MedecinBean, java.text.NumberFormat, java.util.Locale" %>

<jsp:include page="../includes/header.jsp">
    <jsp:param name="title" value="Détails Médecin" />
</jsp:include>

<%
    MedecinBean medecin = (MedecinBean) request.getAttribute("medecin");
    String error = (String) request.getAttribute("error");
    if(error == null) error = request.getParameter("error");
    
    if(medecin == null) {
        if(error != null && !error.isEmpty()) {
            out.println("<div class='alert-err'>❌ " + error + "</div>");
        } else {
            out.println("<div class='alert-err'>❌ Médecin non trouvé</div>");
        }
        out.println("<div class='text-center' style='margin-top: 20px;'><a href='${pageContext.request.contextPath}/MedecinServlet?action=list' class='btn-cancel-form'>← Retour à la liste</a></div>");
    } else {
        NumberFormat format = NumberFormat.getInstance(new Locale("fr", "FR"));
        String tauxHoraire = format.format(medecin.getTaux_horaire());
        
        String idMed = medecin.getIdmed();
        String nomMed = medecin.getNommed() != null ? medecin.getNommed() : "";
        String specialite = medecin.getSpecialite() != null ? medecin.getSpecialite() : "";
        String lieu = medecin.getLieu() != null ? medecin.getLieu() : "";
        double taux = medecin.getTaux_horaire();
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

    @keyframes shimmer {
        0% { background-position: -200px 0; }
        100% { background-position: 200px 0; }
    }

    @keyframes borderGlow {
        0% { border-color: rgba(102,126,234,0.2); }
        50% { border-color: rgba(102,126,234,0.6); }
        100% { border-color: rgba(102,126,234,0.2); }
    }

    .view-page-wrap {
        max-width: 700px;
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

    /* Card */
    .view-card {
        background: white;
        border-radius: 24px;
        overflow: hidden;
        box-shadow: 0 20px 35px -10px rgba(102,126,234,0.15);
        transition: transform 0.3s ease, box-shadow 0.3s ease;
        margin-bottom: 25px;
    }

    .view-card:hover {
        transform: translateY(-5px);
        box-shadow: 0 25px 40px -12px rgba(102,126,234,0.25);
    }

    /* Header dégradé animé */
    .view-header {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
        background-size: 200% 200%;
        animation: gradientShift 4s ease infinite;
        padding: 35px 35px;
        color: white;
        position: relative;
        overflow: hidden;
    }

    .view-header::before {
        content: '';
        position: absolute;
        top: -50%;
        right: -50%;
        width: 200%;
        height: 200%;
        background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 70%);
        animation: rotate 20s linear infinite;
    }

    .view-header h2 {
        font-size: 26px;
        font-weight: 800;
        margin-bottom: 8px;
        position: relative;
        z-index: 1;
    }

    .view-header p {
        font-size: 14px;
        color: rgba(255,255,255,0.85);
        position: relative;
        z-index: 1;
    }

    /* Avatar */
    .avatar-section {
        display: flex;
        justify-content: center;
        margin-top: -40px;
        margin-bottom: 20px;
        position: relative;
        z-index: 2;
    }

    .avatar {
        width: 100px;
        height: 100px;
        background: linear-gradient(135deg, #667eea, #764ba2);
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        border: 4px solid white;
        box-shadow: 0 8px 20px rgba(0,0,0,0.15);
        animation: pulse 2s ease-in-out infinite;
    }

    .avatar span {
        font-size: 48px;
    }

    /* Badge ID */
    .id-badge {
        display: inline-flex;
        flex-direction: column;
        align-items: center;
        background: rgba(102,126,234,0.1);
        border: 2px solid rgba(102,126,234,0.2);
        border-radius: 16px;
        padding: 16px 35px;
        margin: 20px auto 0;
        text-align: center;
        transition: all 0.3s ease;
        animation: borderGlow 2s ease-in-out infinite;
    }

    .id-badge:hover {
        transform: scale(1.02);
        background: rgba(102,126,234,0.15);
        border-color: rgba(102,126,234,0.6);
    }

    .id-badge .id-label {
        font-size: 11px;
        opacity: 0.7;
        letter-spacing: 1px;
        text-transform: uppercase;
        margin-bottom: 6px;
        color: #667eea;
    }

    .id-badge .id-value {
        font-size: 32px;
        font-weight: 800;
        letter-spacing: 3px;
        color: #667eea;
    }

    /* Corps */
    .view-body {
        padding: 25px 35px 35px;
    }

    /* Table d'informations */
    .info-table {
        width: 100%;
        border-collapse: collapse;
    }

    .info-table tr {
        border-bottom: 1px solid #f0f0f0;
        transition: background 0.3s ease;
    }

    .info-table tr:hover {
        background: #f8f9ff;
    }

    .info-table th {
        width: 40%;
        padding: 16px 15px;
        text-align: left;
        font-weight: 700;
        color: #475569;
        font-size: 13px;
        text-transform: uppercase;
        letter-spacing: 0.5px;
        background: #f8fafc;
    }

    .info-table td {
        padding: 16px 15px;
        color: #1a1a2e;
        font-size: 15px;
        font-weight: 500;
    }

    .info-table td strong {
        color: #667eea;
        font-size: 16px;
    }

    /* Badge spécialité */
    .specialty-badge {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        background: linear-gradient(135deg, #667eea, #764ba2);
        color: white;
        padding: 5px 15px;
        border-radius: 50px;
        font-size: 14px;
        font-weight: 600;
    }

    /* Badge taux */
    .rate-badge {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        background: linear-gradient(135deg, #10b981, #059669);
        color: white;
        padding: 5px 15px;
        border-radius: 50px;
        font-size: 14px;
        font-weight: 600;
    }

    /* Badge lieu */
    .location-badge {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        background: linear-gradient(135deg, #f59e0b, #d97706);
        color: white;
        padding: 5px 15px;
        border-radius: 50px;
        font-size: 14px;
        font-weight: 600;
    }

    /* Boutons d'action */
    .action-buttons {
        display: flex;
        gap: 15px;
        justify-content: center;
        flex-wrap: wrap;
        margin-top: 20px;
    }

    .btn-action {
        display: inline-flex;
        align-items: center;
        gap: 10px;
        padding: 14px 28px;
        border-radius: 12px;
        font-size: 14px;
        font-weight: 600;
        text-decoration: none;
        transition: all 0.3s ease;
        cursor: pointer;
        border: none;
    }

    .btn-edit {
        background: linear-gradient(135deg, #f59e0b, #d97706);
        color: white;
        box-shadow: 0 4px 15px rgba(245,158,11,0.3);
    }

    .btn-edit:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 25px rgba(245,158,11,0.4);
    }

    .btn-delete {
        background: linear-gradient(135deg, #ef4444, #dc2626);
        color: white;
        box-shadow: 0 4px 15px rgba(239,68,68,0.3);
    }

    .btn-delete:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 25px rgba(239,68,68,0.4);
    }

    .btn-back {
        background: linear-gradient(135deg, #64748b, #475569);
        color: white;
        box-shadow: 0 4px 15px rgba(100,116,139,0.3);
    }

    .btn-back:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 25px rgba(100,116,139,0.4);
    }

    .btn-horaires {
        background: linear-gradient(135deg, #8b5cf6, #7c3aed);
        color: white;
        box-shadow: 0 4px 15px rgba(139,92,246,0.3);
    }

    .btn-horaires:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 25px rgba(139,92,246,0.4);
    }

    /* Menu rapide */
    .quick-menu {
        margin-top: 30px;
        padding-top: 25px;
        border-top: 1px solid #e2e8f0;
        text-align: center;
    }

    .quick-menu h4 {
        font-size: 14px;
        color: #64748b;
        margin-bottom: 15px;
        text-transform: uppercase;
        letter-spacing: 1px;
    }

    .quick-links {
        display: flex;
        gap: 12px;
        justify-content: center;
        flex-wrap: wrap;
    }

    .quick-link {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        padding: 8px 16px;
        background: #f8fafc;
        border-radius: 50px;
        text-decoration: none;
        font-size: 13px;
        font-weight: 500;
        color: #475569;
        transition: all 0.3s ease;
    }

    .quick-link:hover {
        background: #667eea;
        color: white;
        transform: translateY(-2px);
    }

    /* Toast */
    .toast-container {
        position: fixed;
        bottom: 30px;
        right: 30px;
        z-index: 9999;
        pointer-events: none;
    }

    .toast {
        padding: 14px 22px;
        border-radius: 12px;
        font-size: 14px;
        font-weight: 600;
        color: white;
        transform: translateX(120%);
        opacity: 0;
        transition: all 0.4s cubic-bezier(0.34, 1.56, 0.64, 1);
        pointer-events: auto;
        margin-top: 12px;
        display: flex;
        align-items: center;
        gap: 10px;
        box-shadow: 0 10px 25px -5px rgba(0,0,0,0.1);
    }

    .toast.show { transform: translateX(0); opacity: 1; }
    .toast.success { background: linear-gradient(135deg, #22c55e, #16a34a); }
    .toast.error   { background: linear-gradient(135deg, #ef4444, #dc2626); }

    /* Alerte erreur */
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

    .text-center {
        text-align: center;
    }

    @media (max-width: 640px) {
        .view-header, .view-body { padding: 25px 20px; }
        .info-table th, .info-table td { padding: 12px 10px; font-size: 13px; }
        .id-badge .id-value { font-size: 24px; }
        .avatar { width: 80px; height: 80px; }
        .avatar span { font-size: 38px; }
        .action-buttons { flex-direction: column; }
        .btn-action { justify-content: center; }
    }
</style>

<!-- Toast container -->
<div class="toast-container" id="toastContainer"></div>

<div class="view-page-wrap">

    <!-- Breadcrumb -->
    <div class="breadcrumb">
        <a href="${pageContext.request.contextPath}/index.jsp">🏠 Accueil</a>
        <span>›</span>
        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list">👨‍⚕️ Médecins</a>
        <span>›</span>
        <span>👨‍⚕️ Détails du médecin</span>
    </div>

    <div class="view-card">

        <!-- En-tête animé -->
        <div class="view-header">
            <h2>👨‍⚕️ Détails du médecin</h2>
            <p>Consultez et gérez les informations du dossier médical</p>
        </div>

        <!-- Avatar -->
        <div class="avatar-section">
            <div class="avatar">
                <span>👨‍⚕️</span>
            </div>
        </div>

        <!-- Corps -->
        <div class="view-body">

            <!-- ID Badge -->
            <div class="id-badge" style="display: inline-block; width: auto;">
                <div class="id-label">🆔 ID MÉDECIN</div>
                <div class="id-value"><%= idMed %></div>
            </div>

            <!-- Tableau des informations -->
            <table class="info-table">
                <tr>
                    <th>👨‍⚕️ Nom complet</th>
                    <td><strong><%= nomMed %></strong></td>
                </tr>
                <tr>
                    <th>🏥 Spécialité</th>
                    <td>
                        <span class="specialty-badge">
                            <%= specialite %>
                        </span>
                    </span>
                 </tr>
                <tr>
                    <th>💰 Taux horaire</th>
                    <td>
                        <span class="rate-badge">
                            <%= taux %> €/h
                        </span>
                    </span>
                 </tr>
                <tr>
                    <th>📍 Lieu d'exercice</th>
                    <td>
                        <span class="location-badge">
                            📍 <%= lieu %>
                        </span>
                    </span>
                 </tr>
             </table>

            <!-- Actions -->
            <div class="action-buttons">
                <a href="${pageContext.request.contextPath}/MedecinServlet?action=update&id=<%= idMed %>" class="btn-action btn-edit">
                    ✏️ Modifier le médecin
                </a>
                <a href="${pageContext.request.contextPath}/MedecinServlet?action=showHoraires&idmed=<%= idMed %>" class="btn-action btn-horaires">
                    📅 Gérer les horaires
                </a>
                <a href="${pageContext.request.contextPath}/MedecinServlet?action=delete&id=<%= idMed %>" 
                   class="btn-action btn-delete"
                   onclick="return confirmDelete()">
                    🗑️ Supprimer le médecin
                </a>
                <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" class="btn-action btn-back">
                    ← Retour à la liste
                </a>
            </div>

            <!-- Menu rapide -->
            <div class="quick-menu">
                <h4>Actions rapides</h4>
                <div class="quick-links">
                    <a href="${pageContext.request.contextPath}/RdvServlet?action=create&idmed=<%= idMed %>" class="quick-link">
                        📅 Prendre rendez-vous
                    </a>
                    <a href="${pageContext.request.contextPath}/RdvServlet?action=list&idmed=<%= idMed %>" class="quick-link">
                        📋 Voir ses rendez-vous
                    </a>
                    <a href="${pageContext.request.contextPath}/PatientServlet?action=list" class="quick-link">
                        👥 Voir les patients
                    </a>
                    <a href="${pageContext.request.contextPath}/MedecinServlet?action=top5" class="quick-link">
                        🏆 Top 5 médecins
                    </a>
                </div>
            </div>

        </div>
    </div>
</div>

<script>
    // Confirmation de suppression avec animation
    function confirmDelete() {
        if (confirm('⚠️ Êtes-vous sûr de vouloir supprimer définitivement ce médecin ?\n\nCette action est irréversible et supprimera également tous ses rendez-vous associés.')) {
            showToast('🗑️ Suppression en cours...', 'success');
            return true;
        }
        return false;
    }

    // Toast notification
    function showToast(msg, type) {
        var tc = document.getElementById('toastContainer');
        if (!tc) return;
        var t = document.createElement('div');
        t.className = 'toast ' + (type || 'success');
        var icon = (type === 'success') ? '✅' : '❌';
        t.innerHTML = '<span>' + icon + '</span> ' + msg;
        tc.appendChild(t);
        setTimeout(function() { 
            t.classList.add('show'); 
        }, 10);
        setTimeout(function() {
            t.classList.remove('show');
            setTimeout(function() { 
                if (tc.contains(t)) tc.removeChild(t); 
            }, 400);
        }, 3500);
    }

    // Afficher erreur serveur en toast
    <% if(error != null && !error.isEmpty()) { %>
        showToast('<%= error.replace("'", "\\'") %>', 'error');
    <% } %>

    // Animation au chargement
    document.addEventListener('DOMContentLoaded', function() {
        // Ajouter une classe d'animation pour les lignes du tableau
        var rows = document.querySelectorAll('.info-table tr');
        for (var i = 0; i < rows.length; i++) {
            rows[i].style.animation = 'fadeIn 0.5s ease ' + (i * 0.1) + 's both';
        }
    });
</script>

<%
    }
%>

