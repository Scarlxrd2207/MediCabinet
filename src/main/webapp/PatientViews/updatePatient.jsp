<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="Models.PatientBean, java.text.SimpleDateFormat, java.util.Date, java.util.Calendar" %>
<jsp:include page="../includes/header.jsp">
    <jsp:param name="title" value="Modifier un Patient" />
</jsp:include>

<%
    PatientBean patient = (PatientBean) request.getAttribute("patient");
    String error = request.getParameter("error");
    String success = request.getParameter("success");
    
    // Afficher les messages
    if(success != null && success.equals("1")) {
        out.println("<div class='alert-success'>✅ Patient modifié avec succès !</div>");
    }
    
    if(error != null && !error.isEmpty()) {
        out.println("<div class='alert-err'>❌ " + error + "</div>");
    }

    if(patient == null) {
%>
    <div class="alert-err">❌ Patient introuvable. <a href="${pageContext.request.contextPath}/PatientServlet?action=list">Retour à la liste</a></div>
<%
    } else {
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
        String dateNaissance = patient.getDatenais() != null ? sdf.format(patient.getDatenais()) : "";
        String nomPat   = patient.getNom_pat()  != null ? patient.getNom_pat()  : "";
        String emailPat = patient.getEmail()    != null ? patient.getEmail()    : "";
        
        // Recalculer l'âge à partir de la date de naissance pour l'affichage
        int ageCalcule = 0;
        if(patient.getDatenais() != null) {
            Calendar today = Calendar.getInstance();
            Calendar birth = Calendar.getInstance();
            birth.setTime(patient.getDatenais());
            ageCalcule = today.get(Calendar.YEAR) - birth.get(Calendar.YEAR);
            if (today.get(Calendar.MONTH) < birth.get(Calendar.MONTH) ||
                (today.get(Calendar.MONTH) == birth.get(Calendar.MONTH) &&
                 today.get(Calendar.DAY_OF_MONTH) < birth.get(Calendar.DAY_OF_MONTH))) {
                ageCalcule--;
            }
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

    @keyframes fadeIn {
        from { opacity: 0; transform: translateY(-5px); }
        to { opacity: 1; transform: translateY(0); }
    }
    
    @keyframes shake {
        0%, 100% { transform: translateX(0); }
        25% { transform: translateX(-5px); }
        75% { transform: translateX(5px); }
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
        flex-wrap: wrap;
    }

    .breadcrumb a {
        color: #667eea;
        text-decoration: none;
        font-weight: 500;
        transition: all 0.3s ease;
    }

    .breadcrumb a:hover { 
        color: #764ba2;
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

    /* Header dégradé */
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
        animation: pulse 3s ease-in-out infinite;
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

    /* Badge ID */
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
    }

    .id-badge .id-note {
        font-size: 11px;
        opacity: 0.6;
        margin-top: 5px;
    }

    /* Badge modification */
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

    /* Barre de progression */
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
        width: 0%;
        transition: width 0.6s cubic-bezier(0.65, 0, 0.35, 1);
        border-radius: 4px;
    }

    /* Corps du formulaire */
    .form-body {
        padding: 35px 35px 40px;
    }

    /* Groupes de champs */
    .form-group {
        margin-bottom: 25px;
        animation: slideInUp 0.5s ease-out;
        animation-fill-mode: both;
    }

    .form-group:nth-child(1) { animation-delay: 0.1s; }
    .form-group:nth-child(2) { animation-delay: 0.2s; }
    .form-group:nth-child(3) { animation-delay: 0.3s; }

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
    }

    .input-wrap {
        position: relative;
        transition: transform 0.2s ease;
    }

    .input-wrap:focus-within {
        transform: scale(1.01);
    }

    .input-wrap input {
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

    .input-wrap input:hover {
        border-color: #cbd5e1;
    }

    .input-wrap input:focus {
        border-color: #667eea;
        box-shadow: 0 0 0 4px rgba(102,126,234,0.15);
    }

    .input-wrap input.valid-field {
        border-color: #22c55e;
        background: #f0fdf4;
    }

    .input-wrap input.invalid-field {
        border-color: #ef4444;
        background: #fef2f2;
        animation: shake 0.3s ease-in-out;
    }

    .input-wrap input.modified {
        border-color: #f59e0b;
        background: #fffbeb;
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
    }
    
    .field-hint.hint-err { 
        color: #dc2626;
    }

    .field-hint.hint-mod { 
        color: #d97706;
    }
    
    /* Info âge */
    .age-info {
        background: #f1f5f9;
        padding: 12px 16px;
        border-radius: 12px;
        margin-bottom: 20px;
        display: flex;
        align-items: center;
        gap: 12px;
        font-size: 13px;
        color: #475569;
    }
    
    .age-info span:first-child {
        font-size: 20px;
    }

    /* Séparateur */
    .form-divider {
        height: 1px;
        background: linear-gradient(90deg, transparent, #e2e8f0, transparent);
        margin: 15px 0 25px;
    }

    /* Alertes */
    .alert-success {
        background: linear-gradient(135deg, #f0fdf4, #dcfce7);
        color: #166534;
        padding: 14px 20px;
        border-left: 4px solid #22c55e;
        border-radius: 12px;
        font-size: 14px;
        margin-bottom: 20px;
        display: flex;
        align-items: center;
        gap: 12px;
        font-weight: 500;
        animation: slideInUp 0.5s ease;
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

    .alert-err a, .alert-success a {
        color: inherit;
        font-weight: bold;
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
        <a href="${pageContext.request.contextPath}/PatientServlet?action=list">👥 Patients</a>
        <span>›</span>
        <span>✏️ Modifier — <%= nomPat %></span>
    </div>

    <div class="form-card">

        <!-- En-tête -->
        <div class="form-header">
            <h2>✏️ Modifier un patient</h2>
            <p>Mettez à jour les informations du dossier patient</p>

            <div class="id-badge">
                <span class="id-label">🆔 ID Patient — Non modifiable</span>
                <span class="id-value"><%= patient.getIdpat() %></span>
                <span class="id-note">Identifiant unique du dossier</span>
            </div>

            <div class="changed-badge" id="changedBadge">
                ✏️ <span id="changedCount">0</span> champ(s) modifié(s)
            </div>

            <div class="progress-bar">
                <div class="progress-fill" id="progressFill" style="width: 0%;"></div>
            </div>
        </div>

        <!-- Formulaire -->
        <div class="form-body">
            <!-- Affichage de l'âge calculé -->
            <div class="age-info">
                <span>🎂</span>
                <span>Âge actuel : <strong><%= ageCalcule %> ans</strong> (calculé automatiquement à partir de la date de naissance)</span>
            </div>
            
            <form action="${pageContext.request.contextPath}/PatientServlet" method="post"
                  id="patientForm" novalidate>
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="idpat" value="<%= patient.getIdpat() %>">
                <input type="hidden" name="original_nom" id="originalNom" value="<%= nomPat %>">
                <input type="hidden" name="original_date" id="originalDate" value="<%= dateNaissance %>">
                <input type="hidden" name="original_email" id="originalEmail" value="<%= emailPat %>">

                <!-- Nom complet -->
                <div class="form-group">
                    <label>
                        <span>👤</span> Nom complet <span class="req">*</span>
                    </label>
                    <div class="input-wrap">
                        <span class="input-icon">👤</span>
                        <input type="text" name="nom_pat" id="fNom"
                               value="<%= nomPat %>"
                               autocomplete="name"
                               required>
                        <span class="valid-icon-right" id="vNom">✓</span>
                    </div>
                    <div class="field-hint" id="hNom">
                        <span>ℹ️</span> Prénom et nom de famille du patient (minimum 3 caractères)
                    </div>
                </div>

                <!-- Date de naissance -->
                <div class="form-group">
                    <label>
                        <span>📅</span> Date de naissance <span class="req">*</span>
                    </label>
                    <div class="input-wrap">
                        <span class="input-icon">📅</span>
                        <input type="date" name="datenais" id="fDate"
                               value="<%= dateNaissance %>"
                               required>
                        <span class="valid-icon-right" id="vDate">✓</span>
                    </div>
                    <div class="field-hint" id="hDate">
                        <span>ℹ️</span> Format : AAAA-MM-JJ (le patient doit avoir entre 0 et 120 ans)
                    </div>
                </div>

                <!-- Email -->
                <div class="form-group">
                    <label>
                        <span>📧</span> Email <span class="req">*</span>
                    </label>
                    <div class="input-wrap">
                        <span class="input-icon">📧</span>
                        <input type="email" name="email" id="fEmail"
                               value="<%= emailPat %>"
                               autocomplete="email"
                               required>
                        <span class="valid-icon-right" id="vEmail">✓</span>
                    </div>
                    <div class="field-hint" id="hEmail">
                        <span>ℹ️</span> Adresse email valide du patient (ex: nom@domaine.fr)
                    </div>
                </div>

                <div class="form-divider"></div>

                <!-- Actions -->
                <div class="form-actions">
                    <button type="submit" class="btn-submit" id="submitBtn">
                        <span>💾</span> Enregistrer les modifications
                    </button>
                    <a href="${pageContext.request.contextPath}/PatientServlet?action=list"
                       class="btn-cancel-form">
                        <span>↩</span> Annuler
                    </a>
                </div>

            </form>
        </div>
    </div>
</div>

<script>
(function() {
    // Valeurs originales
    var ORIGINALS = {
        nom: document.getElementById('originalNom') ? document.getElementById('originalNom').value : '',
        date: document.getElementById('originalDate') ? document.getElementById('originalDate').value : '',
        email: document.getElementById('originalEmail') ? document.getElementById('originalEmail').value : ''
    };
    
    // Éléments
    var fNom = document.getElementById('fNom');
    var fDate = document.getElementById('fDate');
    var fEmail = document.getElementById('fEmail');
    var submitBtn = document.getElementById('submitBtn');
    
    // État de validation
    var valid = { nom: false, date: false, email: false };
    var changed = { nom: false, date: false, email: false };
    
    // Fonction de validation du nom
    function validateNom() {
        var value = fNom.value.trim();
        var isValid = value.length >= 3;
        var isChanged = value !== ORIGINALS.nom;
        
        valid.nom = isValid;
        changed.nom = isChanged && isValid;
        
        // Mise à jour visuelle
        if (isValid && !isChanged) {
            fNom.classList.add('valid-field');
            fNom.classList.remove('invalid-field', 'modified');
            document.getElementById('vNom').style.opacity = '1';
            document.getElementById('hNom').innerHTML = '<span>✅</span> Nom valide';
            document.getElementById('hNom').className = 'field-hint hint-ok';
        } else if (isValid && isChanged) {
            fNom.classList.add('modified');
            fNom.classList.remove('valid-field', 'invalid-field');
            document.getElementById('vNom').style.opacity = '1';
            document.getElementById('hNom').innerHTML = '<span>✏️</span> Nom modifié - valide';
            document.getElementById('hNom').className = 'field-hint hint-mod';
        } else if (!isValid && value.length > 0) {
            fNom.classList.add('invalid-field');
            fNom.classList.remove('valid-field', 'modified');
            document.getElementById('vNom').style.opacity = '0';
            document.getElementById('hNom').innerHTML = '<span>⚠️</span> Minimum 3 caractères requis';
            document.getElementById('hNom').className = 'field-hint hint-err';
        } else {
            fNom.classList.remove('valid-field', 'invalid-field', 'modified');
            document.getElementById('vNom').style.opacity = '0';
            document.getElementById('hNom').innerHTML = '<span>ℹ️</span> Prénom et nom (minimum 3 caractères)';
            document.getElementById('hNom').className = 'field-hint';
        }
        
        updateProgress();
        return isValid;
    }
    
    // Calculer l'âge à partir d'une date
    function calculerAge(dateStr) {
        if (!dateStr) return 0;
        var today = new Date();
        var birth = new Date(dateStr);
        var age = today.getFullYear() - birth.getFullYear();
        var monthDiff = today.getMonth() - birth.getMonth();
        if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birth.getDate())) {
            age--;
        }
        return age;
    }
    
    // Validation de la date
    function validateDate() {
        var value = fDate.value;
        var isValid = false;
        var ageMsg = '';
        
        if (value) {
            var birth = new Date(value);
            var today = new Date();
            var age = calculerAge(value);
            isValid = birth < today && age >= 0 && age <= 120;
            ageMsg = age + ' ans';
        }
        
        var isChanged = value !== ORIGINALS.date;
        
        valid.date = isValid;
        changed.date = isChanged && isValid;
        
        if (isValid && !isChanged) {
            fDate.classList.add('valid-field');
            fDate.classList.remove('invalid-field', 'modified');
            document.getElementById('vDate').style.opacity = '1';
            document.getElementById('hDate').innerHTML = '<span>✅</span> Date valide (' + ageMsg + ')';
            document.getElementById('hDate').className = 'field-hint hint-ok';
        } else if (isValid && isChanged) {
            fDate.classList.add('modified');
            fDate.classList.remove('valid-field', 'invalid-field');
            document.getElementById('vDate').style.opacity = '1';
            document.getElementById('hDate').innerHTML = '<span>✏️</span> Date modifiée - ' + ageMsg;
            document.getElementById('hDate').className = 'field-hint hint-mod';
        } else if (!isValid && value) {
            fDate.classList.add('invalid-field');
            fDate.classList.remove('valid-field', 'modified');
            document.getElementById('vDate').style.opacity = '0';
            document.getElementById('hDate').innerHTML = '<span>⚠️</span> Date invalide (doit être dans le passé, 0-120 ans)';
            document.getElementById('hDate').className = 'field-hint hint-err';
        } else {
            fDate.classList.remove('valid-field', 'invalid-field', 'modified');
            document.getElementById('vDate').style.opacity = '0';
            document.getElementById('hDate').innerHTML = '<span>ℹ️</span> Format : AAAA-MM-JJ';
            document.getElementById('hDate').className = 'field-hint';
        }
        
        updateProgress();
        return isValid;
    }
    
    // Validation email
    function validateEmail() {
        var value = fEmail.value.trim();
        var emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        var isValid = emailRegex.test(value);
        var isChanged = value !== ORIGINALS.email;
        
        valid.email = isValid;
        changed.email = isChanged && isValid;
        
        if (isValid && !isChanged) {
            fEmail.classList.add('valid-field');
            fEmail.classList.remove('invalid-field', 'modified');
            document.getElementById('vEmail').style.opacity = '1';
            document.getElementById('hEmail').innerHTML = '<span>✅</span> Email valide';
            document.getElementById('hEmail').className = 'field-hint hint-ok';
        } else if (isValid && isChanged) {
            fEmail.classList.add('modified');
            fEmail.classList.remove('valid-field', 'invalid-field');
            document.getElementById('vEmail').style.opacity = '1';
            document.getElementById('hEmail').innerHTML = '<span>✏️</span> Email modifié - valide';
            document.getElementById('hEmail').className = 'field-hint hint-mod';
        } else if (!isValid && value.length > 0) {
            fEmail.classList.add('invalid-field');
            fEmail.classList.remove('valid-field', 'modified');
            document.getElementById('vEmail').style.opacity = '0';
            document.getElementById('hEmail').innerHTML = '<span>⚠️</span> Format email invalide (ex: nom@domaine.fr)';
            document.getElementById('hEmail').className = 'field-hint hint-err';
        } else {
            fEmail.classList.remove('valid-field', 'invalid-field', 'modified');
            document.getElementById('vEmail').style.opacity = '0';
            document.getElementById('hEmail').innerHTML = '<span>ℹ️</span> Adresse email valide';
            document.getElementById('hEmail').className = 'field-hint';
        }
        
        updateProgress();
        return isValid;
    }
    
    // Mettre à jour la barre de progression
    function updateProgress() {
        var completed = 0;
        if (valid.nom) completed++;
        if (valid.date) completed++;
        if (valid.email) completed++;
        
        var percent = (completed / 3) * 100;
        var progressFill = document.getElementById('progressFill');
        if (progressFill) {
            progressFill.style.width = percent + '%';
        }
        
        // Compter les modifications
        var modCount = 0;
        if (changed.nom) modCount++;
        if (changed.date) modCount++;
        if (changed.email) modCount++;
        
        var changedCountSpan = document.getElementById('changedCount');
        if (changedCountSpan) changedCountSpan.textContent = modCount;
        
        var changedBadge = document.getElementById('changedBadge');
        if (changedBadge) {
            if (modCount > 0) {
                changedBadge.classList.add('show');
            } else {
                changedBadge.classList.remove('show');
            }
        }
        
        // Activer/désactiver bouton submit
        if (submitBtn) {
            if (completed === 3 && modCount > 0) {
                submitBtn.disabled = false;
                submitBtn.style.opacity = '1';
            } else {
                submitBtn.disabled = true;
                submitBtn.style.opacity = '0.6';
            }
        }
    }
    
    // Limiter la date max = aujourd'hui
    if (fDate) {
        var today = new Date();
        var yyyy = today.getFullYear();
        var mm = String(today.getMonth() + 1).padStart(2, '0');
        var dd = String(today.getDate()).padStart(2, '0');
        fDate.max = yyyy + '-' + mm + '-' + dd;
    }
    
    // Attacher les événements
    if (fNom) fNom.addEventListener('input', validateNom);
    if (fDate) fDate.addEventListener('input', validateDate);
    if (fEmail) fEmail.addEventListener('input', validateEmail);
    
    // Validation initiale
    validateNom();
    validateDate();
    validateEmail();
    
    // Validation avant soumission
    var form = document.getElementById('patientForm');
    if (form) {
        form.addEventListener('submit', function(e) {
            validateNom();
            validateDate();
            validateEmail();
            
            if (!valid.nom || !valid.date || !valid.email) {
                e.preventDefault();
                showToast('❌ Veuillez corriger les champs en erreur', 'error');
                return;
            }
            
            var hasChanges = changed.nom || changed.date || changed.email;
            if (!hasChanges) {
                e.preventDefault();
                showToast('⚠️ Aucune modification détectée', 'warning');
                return;
            }
            
            showToast('📝 Enregistrement en cours...', 'success');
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
        setTimeout(function() { t.classList.add('show'); }, 10);
        setTimeout(function() {
            t.classList.remove('show');
            setTimeout(function() { if (tc.contains(t)) tc.removeChild(t); }, 400);
        }, 3500);
    }
    
    // Afficher les messages d'erreur serveur
    <% if(error != null && !error.isEmpty()) { %>
        showToast('<%= error.replace("'", "\\'") %>', 'error');
    <% } %>
    <% if(success != null && success.equals("1")) { %>
        showToast('Patient modifié avec succès !', 'success');
    <% } %>
})();
</script>

<%
    } // fin else patient != null
%>

