<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="Models.MedecinBean" %>
<jsp:include page="../includes/header.jsp">
    <jsp:param name="title" value="Modifier un Médecin" />
</jsp:include>

<%
    MedecinBean medecin = (MedecinBean) request.getAttribute("medecin");
    String error = (String) request.getAttribute("error");
    if(error == null) error = request.getParameter("error");
    
    if(error != null && !error.isEmpty()) {
        out.println("<div class='alert-err'>❌ " + error + "</div>");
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

    @keyframes shimmer {
        0% { background-position: -1000px 0; }
        100% { background-position: 1000px 0; }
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

    @keyframes shake {
        0%, 100% { transform: translateX(0); }
        25% { transform: translateX(-5px); }
        75% { transform: translateX(5px); }
    }

    @keyframes fadeIn {
        from { opacity: 0; transform: translateY(-5px); }
        to { opacity: 1; transform: translateY(0); }
    }

    .form-page-wrap {
        max-width: 680px;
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
    .form-card {
        background: white;
        border-radius: 20px;
        overflow: hidden;
        box-shadow: 0 20px 35px -10px rgba(102,126,234,0.15);
        transition: transform 0.3s ease, box-shadow 0.3s ease;
    }

    .form-card:hover {
        transform: translateY(-5px);
        box-shadow: 0 25px 40px -12px rgba(102,126,234,0.25);
    }

    /* Header dégradé violet */
    .form-header {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
        background-size: 200% 200%;
        animation: gradientShift 4s ease infinite;
        padding: 35px 35px;
        color: white;
        position: relative;
        overflow: hidden;
    }

    .form-header::before {
        content: '';
        position: absolute;
        top: -50%;
        right: -50%;
        width: 200%;
        height: 200%;
        background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 70%);
        animation: rotate 20s linear infinite;
    }

    .form-header h2 {
        font-size: 26px;
        font-weight: 800;
        margin-bottom: 8px;
        position: relative;
        z-index: 1;
    }

    .form-header p {
        font-size: 14px;
        color: rgba(255,255,255,0.85);
        position: relative;
        z-index: 1;
    }

    /* Badge ID animé */
    .id-badge {
        display: inline-flex;
        flex-direction: column;
        align-items: center;
        background: rgba(255,255,255,0.15);
        backdrop-filter: blur(10px);
        border: 1.5px solid rgba(255,255,255,0.3);
        border-radius: 16px;
        padding: 16px 35px;
        margin-top: 25px;
        text-align: center;
        position: relative;
        z-index: 1;
        transition: all 0.3s ease;
    }

    .id-badge:hover {
        transform: scale(1.02);
        background: rgba(255,255,255,0.2);
        box-shadow: 0 8px 25px rgba(0,0,0,0.1);
    }

    .id-badge .id-label {
        font-size: 11px;
        opacity: 0.8;
        letter-spacing: 1px;
        text-transform: uppercase;
        margin-bottom: 6px;
    }

    .id-badge .id-value {
        font-size: 32px;
        font-weight: 800;
        letter-spacing: 3px;
        font-variant-numeric: tabular-nums;
        animation: pulse 2s ease-in-out infinite;
    }

    .id-badge .id-note {
        font-size: 11px;
        opacity: 0.6;
        margin-top: 5px;
    }

    /* Badge "N champs modifiés" */
    .changed-badge {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        background: rgba(255,255,255,0.18);
        border: 1px solid rgba(255,255,255,0.3);
        border-radius: 20px;
        padding: 6px 16px;
        font-size: 12px;
        font-weight: 600;
        margin-top: 15px;
        opacity: 0;
        transition: opacity 0.3s;
        position: relative;
        z-index: 1;
    }

    .changed-badge.show { opacity: 1; }

    /* Barre de progression animée */
    .progress-bar {
        height: 4px;
        background: rgba(255,255,255,0.2);
        border-radius: 4px;
        margin-top: 25px;
        overflow: hidden;
        position: relative;
        z-index: 1;
    }

    .progress-fill {
        height: 100%;
        background: linear-gradient(90deg, #fff, rgba(255,255,255,0.7));
        width: 100%;
        transition: width 0.6s cubic-bezier(0.65, 0, 0.35, 1);
        border-radius: 4px;
        position: relative;
        overflow: hidden;
    }

    .progress-fill::after {
        content: '';
        position: absolute;
        top: 0;
        left: 0;
        bottom: 0;
        right: 0;
        background: linear-gradient(90deg, transparent, rgba(255,255,255,0.4), transparent);
        animation: shimmer 1.5s infinite;
    }

    /* Corps du formulaire */
    .form-body {
        padding: 35px 35px 40px;
    }

    /* Groupes de champs avec animations */
    .form-group {
        margin-bottom: 25px;
        animation: slideInUp 0.5s ease-out;
        animation-fill-mode: both;
    }

    .form-group:nth-child(1) { animation-delay: 0.1s; }
    .form-group:nth-child(2) { animation-delay: 0.2s; }
    .form-group:nth-child(3) { animation-delay: 0.3s; }
    .form-group:nth-child(4) { animation-delay: 0.4s; }

    .form-group label {
        display: flex;
        align-items: center;
        gap: 8px;
        font-size: 13px;
        font-weight: 700;
        color: #475569;
        margin-bottom: 10px;
        letter-spacing: 0.5px;
        text-transform: uppercase;
        transition: color 0.3s ease;
    }

    .form-group:focus-within label {
        color: #667eea;
    }

    .req { 
        color: #ef4444; 
        font-size: 14px;
        animation: pulse 1s ease-in-out infinite;
    }

    .input-wrap {
        position: relative;
        transition: transform 0.2s ease;
    }

    .input-wrap:focus-within {
        transform: scale(1.01);
    }

    .input-wrap input, .input-wrap select {
        width: 100%;
        padding: 14px 45px 14px 45px;
        border: 2px solid #e2e8f0;
        border-radius: 12px;
        font-size: 15px;
        color: #1a1a2e;
        background: white;
        outline: none;
        transition: all 0.3s ease;
        font-family: 'Segoe UI', sans-serif;
    }

    .input-wrap select {
        padding: 14px 45px;
        cursor: pointer;
        appearance: none;
        background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='%2394a3b8' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpolyline points='6 9 12 15 18 9'%3E%3C/polyline%3E%3C/svg%3E");
        background-repeat: no-repeat;
        background-position: right 15px center;
    }

    .input-wrap input:hover, .input-wrap select:hover {
        border-color: #cbd5e1;
    }

    .input-wrap input:focus, .input-wrap select:focus {
        border-color: #667eea;
        box-shadow: 0 0 0 4px rgba(102,126,234,0.15);
    }

    .input-wrap input.valid-field, .input-wrap select.valid-field {
        border-color: #22c55e;
        background: linear-gradient(135deg, #f0fdf4 0%, #ffffff 100%);
    }

    .input-wrap input.invalid-field, .input-wrap select.invalid-field {
        border-color: #ef4444;
        background: linear-gradient(135deg, #fef2f2 0%, #ffffff 100%);
        animation: shake 0.3s ease-in-out;
    }

    /* Champ modifié */
    .input-wrap input.modified, .input-wrap select.modified {
        border-color: #f59e0b;
        background: linear-gradient(135deg, #fffbeb 0%, #ffffff 100%);
        box-shadow: 0 0 0 2px rgba(245,158,11,0.1);
    }

    .input-icon {
        position: absolute;
        left: 15px;
        top: 50%;
        transform: translateY(-50%);
        font-size: 18px;
        pointer-events: none;
        color: #94a3b8;
        transition: all 0.3s ease;
    }

    .input-wrap:focus-within .input-icon {
        color: #667eea;
        transform: translateY(-50%) scale(1.1);
    }

    .valid-icon-right {
        position: absolute;
        right: 15px;
        top: 50%;
        transform: translateY(-50%);
        font-size: 18px;
        color: #22c55e;
        font-weight: 700;
        opacity: 0;
        transition: all 0.3s ease;
    }

    .field-hint {
        font-size: 12px;
        color: #94a3b8;
        margin-top: 8px;
        display: flex;
        align-items: center;
        gap: 6px;
        min-height: 20px;
        transition: all 0.3s ease;
    }

    .field-hint.hint-ok  { 
        color: #16a34a;
        animation: fadeIn 0.3s ease;
    }
    
    .field-hint.hint-err { 
        color: #dc2626;
        animation: shake 0.3s ease;
    }

    .field-hint.hint-mod { 
        color: #d97706;
        animation: fadeIn 0.3s ease;
    }

    /* Séparateur */
    .form-divider {
        height: 1px;
        background: linear-gradient(90deg, transparent, #e2e8f0, transparent);
        margin: 15px 0 25px;
    }

    /* Boutons */
    .form-actions {
        display: flex;
        gap: 15px;
        align-items: center;
        margin-top: 10px;
    }

    .btn-submit {
        flex: 1;
        background: linear-gradient(135deg, #667eea, #764ba2);
        color: white;
        border: none;
        padding: 15px 25px;
        border-radius: 12px;
        font-size: 15px;
        font-weight: 700;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 10px;
        transition: all 0.3s ease;
        box-shadow: 0 4px 15px rgba(102,126,234,0.3);
        font-family: 'Segoe UI', sans-serif;
        position: relative;
        overflow: hidden;
    }

    .btn-submit::before {
        content: '';
        position: absolute;
        top: 50%;
        left: 50%;
        width: 0;
        height: 0;
        border-radius: 50%;
        background: rgba(255,255,255,0.3);
        transform: translate(-50%, -50%);
        transition: width 0.6s, height 0.6s;
    }

    .btn-submit:hover::before {
        width: 300px;
        height: 300px;
    }

    .btn-submit:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 25px rgba(102,126,234,0.4);
    }

    .btn-submit:active { transform: scale(0.98); }

    .btn-submit:disabled {
        opacity: 0.6;
        cursor: not-allowed;
        transform: none;
    }

    .btn-cancel-form {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        background: #f8fafc;
        color: #475569;
        border: 2px solid #e2e8f0;
        padding: 14px 25px;
        border-radius: 12px;
        font-size: 14px;
        font-weight: 600;
        text-decoration: none;
        cursor: pointer;
        transition: all 0.3s ease;
        font-family: 'Segoe UI', sans-serif;
    }

    .btn-cancel-form:hover { 
        background: #f1f5f9;
        border-color: #cbd5e1;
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
    .toast.warning { background: linear-gradient(135deg, #f59e0b, #d97706); }

    /* Alerte erreur serveur */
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

    @media (max-width: 640px) {
        .form-header, .form-body { padding: 25px 20px; }
        .form-actions { flex-direction: column; }
        .btn-submit, .btn-cancel-form { width: 100%; justify-content: center; }
        .id-badge .id-value { font-size: 24px; }
    }
</style>

<!-- Toast container -->
<div class="toast-container" id="toastContainer"></div>

<div class="form-page-wrap">

    <!-- Breadcrumb -->
    <div class="breadcrumb">
        <a href="${pageContext.request.contextPath}/index.jsp">🏠 Accueil</a>
        <span>›</span>
        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list">👨‍⚕️ Médecins</a>
        <span>›</span>
        <span>✏️ Modifier un médecin</span>
    </div>

    <% if(medecin == null) { %>
        <div class="alert-err">
            <span>⚠️</span> 
            <span>Médecin non trouvé. <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" style="color: #991b1b; font-weight: bold;">Retour à la liste</a></span>
        </div>
    <% } else { 
        String idMed = medecin.getIdmed();
        String nomMed = medecin.getNommed() != null ? medecin.getNommed() : "";
        String specialite = medecin.getSpecialite() != null ? medecin.getSpecialite() : "";
        double tauxHoraire = medecin.getTaux_horaire();
        String lieu = medecin.getLieu() != null ? medecin.getLieu() : "";
    %>

    <div class="form-card">

        <!-- En-tête animé -->
        <div class="form-header">
            <h2>✏️ Modifier un médecin</h2>
            <p>Mettez à jour les informations du dossier médical</p>

            <div class="id-badge">
                <span class="id-label">🆔 ID Médecin — Non modifiable</span>
                <span class="id-value"><%= idMed %></span>
                <span class="id-note">Identifiant unique du dossier</span>
            </div>

            <div class="changed-badge" id="changedBadge">
                ✏️ <span id="changedCount">0</span> champ(s) modifié(s)
            </div>

            <div class="progress-bar">
                <div class="progress-fill" id="progressFill" style="width:100%"></div>
            </div>
        </div>

        <!-- Formulaire -->
        <div class="form-body">
            <form action="${pageContext.request.contextPath}/MedecinServlet" method="post" id="medecinForm" novalidate>
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="idmed" value="<%= idMed %>">

                <!-- Nom complet -->
                <div class="form-group">
                    <label>
                        <span>👨‍⚕️</span> Nom complet <span class="req">*</span>
                    </label>
                    <div class="input-wrap">
                        <span class="input-icon">👨‍⚕️</span>
                        <input type="text" name="nommed" id="fNom"
                               value="<%= nomMed %>"
                               autocomplete="name"
                               oninput="validateField(this, 'nom')">
                        <span class="valid-icon-right" id="vNom">✓</span>
                    </div>
                    <div class="field-hint" id="hNom">
                        <span>ℹ️</span> Nom complet du médecin
                    </div>
                </div>

                <!-- Spécialité -->
                <div class="form-group">
                    <label>
                        <span>🏥</span> Spécialité <span class="req">*</span>
                    </label>
                    <div class="input-wrap">
                        <span class="input-icon">🏥</span>
                        <select name="specialite" id="fSpecialite" onchange="validateField(this, 'specialite')">
                            <option value="">-- Sélectionnez une spécialité --</option>
                            <option value="Généraliste" <%= "Généraliste".equals(specialite) ? "selected" : "" %>>Généraliste</option>
                            <option value="Cardiologue" <%= "Cardiologue".equals(specialite) ? "selected" : "" %>>Cardiologue</option>
                            <option value="Dermatologue" <%= "Dermatologue".equals(specialite) ? "selected" : "" %>>Dermatologue</option>
                            <option value="Pédiatre" <%= "Pédiatre".equals(specialite) ? "selected" : "" %>>Pédiatre</option>
                            <option value="Gynécologue" <%= "Gynécologue".equals(specialite) ? "selected" : "" %>>Gynécologue</option>
                            <option value="Ophtalmologue" <%= "Ophtalmologue".equals(specialite) ? "selected" : "" %>>Ophtalmologue</option>
                            <option value="Dentiste" <%= "Dentiste".equals(specialite) ? "selected" : "" %>>Dentiste</option>
                            <option value="Neurologue" <%= "Neurologue".equals(specialite) ? "selected" : "" %>>Neurologue</option>
                            <option value="Psychiatre" <%= "Psychiatre".equals(specialite) ? "selected" : "" %>>Psychiatre</option>
                            <option value="Radiologue" <%= "Radiologue".equals(specialite) ? "selected" : "" %>>Radiologue</option>
                            <option value="Orthopédiste" <%= "Orthopédiste".equals(specialite) ? "selected" : "" %>>Orthopédiste</option>
                            <option value="ORL" <%= "ORL".equals(specialite) ? "selected" : "" %>>ORL</option>
                        </select>
                        <span class="valid-icon-right" id="vSpecialite">✓</span>
                    </div>
                    <div class="field-hint" id="hSpecialite">
                        <span>ℹ️</span> Spécialité médicale du praticien
                    </div>
                </div>

                <!-- Taux horaire -->
                <div class="form-group">
                    <label>
                        <span>💰</span> Taux horaire (€) <span class="req">*</span>
                    </label>
                    <div class="input-wrap">
                        <span class="input-icon">💰</span>
                        <input type="number" name="taux_horaire" id="fTaux"
                               value="<%= tauxHoraire %>"
                               step="0.01"
                               oninput="validateField(this, 'taux')">
                        <span class="valid-icon-right" id="vTaux">✓</span>
                    </div>
                    <div class="field-hint" id="hTaux">
                        <span>ℹ️</span> Tarif horaire en euros (minimum 0€)
                    </div>
                </div>

                <!-- Lieu d'exercice -->
                <div class="form-group">
                    <label>
                        <span>📍</span> Lieu d'exercice <span class="req">*</span>
                    </label>
                    <div class="input-wrap">
                        <span class="input-icon">📍</span>
                        <input type="text" name="lieu" id="fLieu"
                               value="<%= lieu %>"
                               oninput="validateField(this, 'lieu')">
                        <span class="valid-icon-right" id="vLieu">✓</span>
                    </div>
                    <div class="field-hint" id="hLieu">
                        <span>ℹ️</span> Ville ou cabinet d'exercice
                    </div>
                </div>

                <div class="form-divider"></div>

                <!-- Actions -->
                <div class="form-actions">
                    <button type="submit" class="btn-submit" id="submitBtn">
                        <span>💾</span> Enregistrer les modifications
                    </button>
                    <a href="${pageContext.request.contextPath}/MedecinServlet?action=list"
                       class="btn-cancel-form">
                        <span>↩</span> Annuler
                    </a>
                </div>

            </form>
        </div>
    </div>

<%
    }
%>

</div>

<script>
(function() {

    <% if(medecin != null) { 
        String idMed2 = medecin.getIdmed();
        String nomMed2 = medecin.getNommed() != null ? medecin.getNommed() : "";
        String specialite2 = medecin.getSpecialite() != null ? medecin.getSpecialite() : "";
        double tauxHoraire2 = medecin.getTaux_horaire();
        String lieu2 = medecin.getLieu() != null ? medecin.getLieu() : "";
    %>
    // Valeurs originales pour détecter les modifications
    var ORIGINALS = {
        nom: '<%= nomMed2.replace("'", "\\'") %>',
        specialite: '<%= specialite2.replace("'", "\\'") %>',
        taux: '<%= tauxHoraire2 %>',
        lieu: '<%= lieu2.replace("'", "\\'") %>'
    };
    <% } %>

    // Règles de validation
    var RULES = {
        nom: function(v) { 
            return v.trim().length >= 3; 
        },
        specialite: function(v) { 
            return v !== "" && v !== "-- Sélectionnez une spécialité --"; 
        },
        taux: function(v) { 
            var num = parseFloat(v);
            return !isNaN(num) && num > 0 && num <= 1000;
        },
        lieu: function(v) { 
            return v.trim().length >= 2; 
        }
    };

    // Messages
    var HINTS = {
        nom: { ok: '✓ Nom valide', err: '⚠ Minimum 3 caractères requis' },
        specialite: { ok: '✓ Spécialité valide', err: '⚠ Veuillez sélectionner une spécialité' },
        taux: { ok: '✓ Tarif valide', err: '⚠ Tarif invalide (entre 1€ et 1000€)' },
        lieu: { ok: '✓ Lieu valide', err: '⚠ Minimum 2 caractères requis' }
    };

    var DEFAULT_HINTS = {
        nom: 'ℹ️ Nom complet du médecin',
        specialite: 'ℹ️ Spécialité médicale du praticien',
        taux: 'ℹ️ Tarif horaire en euros',
        lieu: 'ℹ️ Ville ou cabinet d\'exercice'
    };

    var FIELDS = ['nom', 'specialite', 'taux', 'lieu'];
    var valid = { nom: false, specialite: false, taux: false, lieu: false };
    var changed = { nom: false, specialite: false, taux: false, lieu: false };
    var typingTimeout;

    function capitalize(s) { 
        return s.charAt(0).toUpperCase() + s.slice(1); 
    }

    window.validateField = function(el, key) {
        clearTimeout(typingTimeout);
        typingTimeout = setTimeout(function() {
            var ok = RULES[key](el.value);
            var mod = false;
            <% if(medecin != null) { %>
            mod = (el.value != ORIGINALS[key]);
            <% } %>
            
            valid[key] = ok;
            changed[key] = (mod && ok);

            // Animation des classes
            if (ok && !mod) {
                el.classList.add('valid-field');
                el.classList.remove('invalid-field');
                el.classList.remove('modified');
            } else if (ok && mod) {
                el.classList.add('modified');
                el.classList.remove('valid-field');
                el.classList.remove('invalid-field');
            } else if (!ok && el.value.length > 0) {
                el.classList.add('invalid-field');
                el.classList.remove('valid-field');
                el.classList.remove('modified');
            } else {
                el.classList.remove('valid-field');
                el.classList.remove('invalid-field');
                el.classList.remove('modified');
            }

            // Icône de validation
            var vi = document.getElementById('v' + capitalize(key));
            if (vi) {
                vi.style.opacity = ok ? '1' : '0';
            }

            // Message d'aide
            var hi = document.getElementById('h' + capitalize(key));
            if (hi) {
                if (!ok && el.value.length > 0) {
                    hi.innerHTML = '<span>⚠️</span> ' + HINTS[key].err;
                    hi.className = 'field-hint hint-err';
                } else if (ok && mod) {
                    hi.innerHTML = '<span>✏️</span> ' + HINTS[key].ok + ' — modifié';
                    hi.className = 'field-hint hint-mod';
                } else if (ok) {
                    hi.innerHTML = '<span>✅</span> ' + HINTS[key].ok;
                    hi.className = 'field-hint hint-ok';
                } else {
                    hi.innerHTML = '<span>ℹ️</span> ' + DEFAULT_HINTS[key];
                    hi.className = 'field-hint';
                }
            }

            updateMeta();
        }, 300);
    };

    function updateMeta() {
        // Mettre à jour la barre de progression
        var done = 0;
        for (var i = 0; i < FIELDS.length; i++) {
            if (valid[FIELDS[i]]) done++;
        }
        var percent = (done / FIELDS.length * 100);
        var progressFill = document.getElementById('progressFill');
        if (progressFill) {
            progressFill.style.width = percent + '%';
        }

        <% if(medecin != null) { %>
        // Mettre à jour le compteur de champs modifiés
        var cnt = 0;
        for (var i = 0; i < FIELDS.length; i++) {
            if (changed[FIELDS[i]]) cnt++;
        }
        var changedCountSpan = document.getElementById('changedCount');
        if (changedCountSpan) changedCountSpan.textContent = cnt;
        
        var changedBadge = document.getElementById('changedBadge');
        if (changedBadge) {
            if (cnt > 0) {
                changedBadge.classList.add('show');
            } else {
                changedBadge.classList.remove('show');
            }
        }
        <% } %>
    }

    // Validation au submit
    var form = document.getElementById('medecinForm');
    if (form) {
        form.addEventListener('submit', function(e) {
            // Valider tous les champs
            for (var i = 0; i < FIELDS.length; i++) {
                var k = FIELDS[i];
                var el = document.getElementById('f' + capitalize(k));
                if (el) {
                    validateField(el, k);
                }
            }

            // Vérifier si tous les champs sont valides
            var allValid = true;
            for (var i = 0; i < FIELDS.length; i++) {
                if (!valid[FIELDS[i]]) {
                    allValid = false;
                    break;
                }
            }

            if (!allValid) {
                e.preventDefault();
                showToast('❌ Veuillez corriger les champs en erreur avant de continuer.', 'error');
                // Focus sur le premier champ invalide
                for (var i = 0; i < FIELDS.length; i++) {
                    var k = FIELDS[i];
                    if (!valid[k]) {
                        var field = document.getElementById('f' + capitalize(k));
                        if (field) {
                            field.focus();
                        }
                        break;
                    }
                }
                return;
            }

            <% if(medecin != null) { %>
            // Vérifier s'il y a des modifications
            var hasChanges = false;
            for (var i = 0; i < FIELDS.length; i++) {
                if (changed[FIELDS[i]]) {
                    hasChanges = true;
                    break;
                }
            }

            if (!hasChanges) {
                e.preventDefault();
                showToast('⚠️ Aucune modification détectée.', 'warning');
                return;
            }
            <% } %>

            // Afficher le chargement
            var btn = document.getElementById('submitBtn');
            if (btn) {
                btn.innerHTML = '<span>⏳</span> Enregistrement en cours...';
                btn.disabled = true;
            }
        });
    }

    // Toast notification
    function showToast(msg, type) {
        var tc = document.getElementById('toastContainer');
        if (!tc) return;
        var t = document.createElement('div');
        t.className = 'toast ' + (type || 'success');
        var icon = (type === 'success') ? '✅' : (type === 'warning') ? '⚠️' : '❌';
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

    // Initialisation au chargement
    document.addEventListener('DOMContentLoaded', function() {
        // Valider les champs pré-remplis
        for (var i = 0; i < FIELDS.length; i++) {
            var k = FIELDS[i];
            var el = document.getElementById('f' + capitalize(k));
            if (el && el.value) {
                validateField(el, k);
            }
        }
    });

})();
</script>

