<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="Models.RdvBean, java.text.SimpleDateFormat, java.util.Date" %>
<jsp:include page="../includes/header.jsp">
    <jsp:param name="title" value="Détails du Rendez-vous" />
</jsp:include>

<%
    RdvBean rdv = (RdvBean) request.getAttribute("rdv");
    String medecinNom = (String) request.getAttribute("medecinNom");
    String patientNom = (String) request.getAttribute("patientNom");
    String error = (String) request.getAttribute("error");
    if(error == null) error = request.getParameter("error");
    
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
    SimpleDateFormat sdfHeure = new SimpleDateFormat("HH:mm");
    
    if(rdv == null) {
        if(error != null && !error.isEmpty()) {
            out.println("<div class='alert-err'>❌ " + error + "</div>");
        } else {
            out.println("<div class='alert-err'>❌ Rendez-vous non trouvé</div>");
        }
        out.println("<div class='text-center' style='margin-top: 20px;'><a href='${pageContext.request.contextPath}/RdvServlet?action=list' class='btn-cancel-form'>← Retour à la liste</a></div>");
    } else {
        String idRdv = rdv.getIdrdv();
        String statut = rdv.getStatut() != null ? rdv.getStatut() : "en attente";
        String dateStr = rdv.getDate_rdv() != null ? sdf.format(rdv.getDate_rdv()) : "Non renseignée";
        String heureStr = rdv.getHeure() != null ? rdv.getHeure() : "--:--";
        
        // Déterminer la classe CSS pour le statut
        String statutClass = "";
        String statutIcon = "";
        if("confirmé".equals(statut)) {
            statutClass = "statut-confirme";
            statutIcon = "✅";
        } else if("en attente".equals(statut)) {
            statutClass = "statut-attente";
            statutIcon = "⏳";
        } else {
            statutClass = "statut-annule";
            statutIcon = "❌";
        }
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

    /* Statut badges */
    .statut-badge {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        padding: 6px 16px;
        border-radius: 50px;
        font-size: 14px;
        font-weight: 600;
    }

    .statut-confirme {
        background: linear-gradient(135deg, #d4edda, #c3e6cb);
        color: #155724;
    }

    .statut-attente {
        background: linear-gradient(135deg, #fff3cd, #ffeaa7);
        color: #856404;
    }

    .statut-annule {
        background: linear-gradient(135deg, #f8d7da, #f5c6cb);
        color: #721c24;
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

    .btn-confirm {
        background: linear-gradient(135deg, #22c55e, #16a34a);
        color: white;
        box-shadow: 0 4px 15px rgba(34,197,94,0.3);
    }

    .btn-confirm:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 25px rgba(34,197,94,0.4);
    }

    .btn-cancel {
        background: linear-gradient(135deg, #ef4444, #dc2626);
        color: white;
        box-shadow: 0 4px 15px rgba(239,68,68,0.3);
    }

    .btn-cancel:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 25px rgba(239,68,68,0.4);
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
        <a href="${pageContext.request.contextPath}/RdvServlet?action=list">📅 Rendez-vous</a>
        <span>›</span>
        <span>📋 Détails du rendez-vous</span>
    </div>

    <div class="view-card">

        <!-- En-tête animé -->
        <div class="view-header">
            <h2>📋 Détails du rendez-vous</h2>
            <p>Consultez les informations complètes du rendez-vous</p>
        </div>

        <!-- Avatar -->
        <div class="avatar-section">
            <div class="avatar">
                <span>📅</span>
            </div>
        </div>

        <!-- Corps -->
        <div class="view-body">

            <!-- ID Badge -->
            <div class="id-badge" style="display: inline-block; width: auto;">
                <div class="id-label">🆔 ID RENDEZ-VOUS</div>
                <div class="id-value"><%= idRdv %></div>
            </div>

            <!-- Tableau des informations -->
            <table class="info-table">
                <tr>
                    <th>👨‍⚕️ Médecin</th>
                    <td><strong><%= medecinNom != null ? medecinNom : "Non renseigné" %></strong></td>
                </tr>
                <tr>
                    <th>👤 Patient</th>
                    <td><strong><%= patientNom != null ? patientNom : "Non renseigné" %></strong></td>
                </tr>
                <tr>
                    <th>📅 Date</th>
                    <td><%= dateStr %></td>
                </tr>
                <tr>
                    <th>🕐 Heure</th>
                    <td><%= heureStr %></td>
                </tr>
                <tr>
                    <th>📋 Statut</th>
                    <td>
                        <span class="statut-badge <%= statutClass %>">
                            <%= statutIcon %> <%= statut %>
                        </span>
                    </span>
                 </tr>
            </table>

            <!-- Actions -->
            <div class="action-buttons">
                <a href="${pageContext.request.contextPath}/RdvServlet?action=update&id=<%= idRdv %>" class="btn-action btn-edit">
                    ✏️ Modifier le rendez-vous
                </a>
                <a href="${pageContext.request.contextPath}/RdvServlet?action=delete&id=<%= idRdv %>" 
                   class="btn-action btn-delete"
                   onclick="return confirmDelete()">
                    🗑️ Supprimer le rendez-vous
                </a>
                <a href="${pageContext.request.contextPath}/RdvServlet?action=list" class="btn-action btn-back">
                    ← Retour à la liste
                </a>
            </div>
            
            <!-- Actions spéciales selon statut -->
            <div class="action-buttons" style="margin-top: 5px;">
                <% if("en attente".equals(statut)) { %>
                    <a href="${pageContext.request.contextPath}/RdvServlet?action=confirm&idrdv=<%= idRdv %>" 
                       class="btn-action btn-confirm"
                       onclick="return confirmConfirm()">
                        ✅ Confirmer le rendez-vous
                    </a>
                    <a href="${pageContext.request.contextPath}/RdvServlet?action=cancel&idrdv=<%= idRdv %>" 
                       class="btn-action btn-cancel"
                       onclick="return confirmCancel()">
                        ❌ Annuler le rendez-vous
                    </a>
                <% } else if("confirmé".equals(statut)) { %>
                    <a href="${pageContext.request.contextPath}/RdvServlet?action=cancel&idrdv=<%= idRdv %>" 
                       class="btn-action btn-cancel"
                       onclick="return confirmCancel()">
                        ❌ Annuler le rendez-vous
                    </a>
                <% } %>
            </div>

            <!-- Menu rapide -->
            <div class="quick-menu">
                <h4>Actions rapides</h4>
                <div class="quick-links">
                    <a href="${pageContext.request.contextPath}/PatientServlet?action=view&id=<%= rdv.getIdpat() %>" class="quick-link">
                        👤 Voir le patient
                    </a>
                    <a href="${pageContext.request.contextPath}/MedecinServlet?action=view&id=<%= rdv.getIdmed() %>" class="quick-link">
                        👨‍⚕️ Voir le médecin
                    </a>
                    <a href="${pageContext.request.contextPath}/RdvServlet?action=create" class="quick-link">
                        ➕ Nouveau rendez-vous
                    </a>
                </div>
            </div>

        </div>
    </div>
</div>

<script>
    // Confirmation de suppression
    function confirmDelete() {
        if (confirm('⚠️ Êtes-vous sûr de vouloir supprimer définitivement ce rendez-vous ?\n\nCette action est irréversible.')) {
            showToast('🗑️ Suppression en cours...', 'success');
            return true;
        }
        return false;
    }
    
    // Confirmation de confirmation
    function confirmConfirm() {
        if (confirm('✅ Confirmer ce rendez-vous ?\n\nLe patient recevra une notification par email.')) {
            showToast('✅ Confirmation en cours...', 'success');
            return true;
        }
        return false;
    }
    
    // Confirmation d'annulation
    function confirmCancel() {
        if (confirm('❌ Annuler ce rendez-vous ?\n\nLe patient sera notifié de l\'annulation.')) {
            showToast('❌ Annulation en cours...', 'success');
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

    // Animation au chargement
    document.addEventListener('DOMContentLoaded', function() {
        // Animation des lignes du tableau
        var rows = document.querySelectorAll('.info-table tr');
        for (var i = 0; i < rows.length; i++) {
            rows[i].style.animation = 'fadeIn 0.5s ease ' + (i * 0.1) + 's both';
        }
    });
</script>

<%
    }
%>

