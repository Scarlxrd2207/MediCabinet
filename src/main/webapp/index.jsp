<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<jsp:include page="includes/header.jsp">
    <jsp:param name="title" value="Accueil" />
</jsp:include>

<%
    // Récupération des données
    int nbRdv   = request.getAttribute("nbRdvAujourdhui") != null ? (int)request.getAttribute("nbRdvAujourdhui") : 0;
    String next = request.getAttribute("prochainCreneau") != null ? (String)request.getAttribute("prochainCreneau") : null;
    
    // Calcul du prochain créneau (toutes les 30 minutes)
    java.util.Calendar now = java.util.Calendar.getInstance();
    int currentHour = now.get(java.util.Calendar.HOUR_OF_DAY);
    int currentMinute = now.get(java.util.Calendar.MINUTE);
    
    String prochainCreneau = "";
    
    // Déterminer le prochain créneau (toutes les 30 minutes)
    if (currentMinute < 30) {
        // Entre HH:00 et HH:29 -> prochain créneau à HH:30
        prochainCreneau = String.format("%02d:30", currentHour);
    } else {
        // Entre HH:30 et HH:59 -> prochain créneau à (HH+1):00
        int nextHour = currentHour + 1;
        if (nextHour >= 24) {
            nextHour = 0; // Minuit
        }
        prochainCreneau = String.format("%02d:00", nextHour);
    }
    
    // Si on a une valeur venant du servlet, on la priorise
    if (next != null && !next.isEmpty()) {
        prochainCreneau = next;
    }
%>

<style>
    /* ══ RESET & BASE ══ */
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

    body {
        font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
        background: #f0f4ff;
        color: #1e293b;
        overflow-x: hidden;
    }

    /* ══ HERO SECTION ══ */
    .hero-fullscreen {
        min-height: 100vh;
        background: linear-gradient(135deg, #1a1a2e 0%, #16213e 40%, #0f3460 70%, #533483 100%);
        display: flex;
        align-items: center;
        justify-content: center;
        position: relative;
        overflow: hidden;
        padding: 60px 24px;
    }

    /* Animated background blobs */
    .hero-fullscreen::before {
        content: '';
        position: absolute;
        width: 600px; height: 600px;
        background: radial-gradient(circle, rgba(102,126,234,0.25) 0%, transparent 70%);
        top: -150px; left: -150px;
        border-radius: 50%;
        animation: blobFloat 8s ease-in-out infinite alternate;
    }
    .hero-fullscreen::after {
        content: '';
        position: absolute;
        width: 500px; height: 500px;
        background: radial-gradient(circle, rgba(118,75,162,0.2) 0%, transparent 70%);
        bottom: -100px; right: -100px;
        border-radius: 50%;
        animation: blobFloat 10s ease-in-out infinite alternate-reverse;
    }

    @keyframes blobFloat {
        from { transform: translate(0, 0) scale(1); }
        to   { transform: translate(40px, 30px) scale(1.1); }
    }

    .hero-particles {
        position: absolute;
        inset: 0;
        pointer-events: none;
        overflow: hidden;
        z-index: 0;
    }

    .particle {
        position: absolute;
        width: 5px; height: 5px;
        background: rgba(255,255,255,0.6);
        border-radius: 50%;
        animation: particleFloat 6s ease-in-out infinite alternate;
    }

    @keyframes particleFloat {
        from { transform: translateY(0) scale(1); opacity: 0.3; }
        to   { transform: translateY(-30px) scale(1.4); opacity: 0.8; }
    }

    .hero-content {
        position: relative;
        z-index: 1;
        text-align: center;
        max-width: 780px;
        animation: fadeInUp 0.9s ease both;
    }

    @keyframes fadeInUp {
        from { opacity: 0; transform: translateY(40px); }
        to   { opacity: 1; transform: translateY(0); }
    }

    .hero-badge {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        background: rgba(255,255,255,0.12);
        border: 1px solid rgba(255,255,255,0.2);
        color: rgba(255,255,255,0.9);
        font-size: 13px;
        font-weight: 600;
        padding: 8px 18px;
        border-radius: 50px;
        margin-bottom: 28px;
        letter-spacing: 0.5px;
        text-transform: uppercase;
        backdrop-filter: blur(8px);
    }

    .badge-dot {
        width: 8px; height: 8px;
        background: #4ade80;
        border-radius: 50%;
        box-shadow: 0 0 0 3px rgba(74,222,128,0.3);
        animation: pulse 2s infinite;
    }

    @keyframes pulse {
        0%, 100% { box-shadow: 0 0 0 3px rgba(74,222,128,0.3); }
        50%       { box-shadow: 0 0 0 7px rgba(74,222,128,0.1); }
    }

    .hero-h1 {
        font-size: clamp(2.2rem, 5vw, 3.5rem);
        font-weight: 800;
        line-height: 1.2;
        color: #ffffff;
        margin-bottom: 22px;
        letter-spacing: -0.5px;
    }

    .hero-h1 em {
        font-style: normal;
        background: linear-gradient(135deg, #a78bfa, #60a5fa, #34d399);
        -webkit-background-clip: text;
        -webkit-text-fill-color: transparent;
        background-clip: text;
    }

    .hero-sub {
        font-size: 1.1rem;
        color: rgba(255,255,255,0.65);
        line-height: 1.7;
        margin-bottom: 36px;
    }

    /* ══ CTA BUTTONS ══ */
    .hero-cta-row {
        display: flex;
        gap: 14px;
        justify-content: center;
        flex-wrap: wrap;
        margin-bottom: 56px;
    }

    .btn-hero-primary {
        background: linear-gradient(135deg, #667eea, #764ba2);
        color: white;
        font-weight: 700;
        font-size: 15px;
        padding: 14px 32px;
        border-radius: 50px;
        text-decoration: none;
        transition: all 0.3s ease;
        box-shadow: 0 4px 24px rgba(102,126,234,0.4);
        border: none;
    }

    .btn-hero-primary:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 32px rgba(102,126,234,0.6);
        background: linear-gradient(135deg, #7c8ef0, #8a5db8);
    }

    .btn-hero-outline {
        background: rgba(255,255,255,0.08);
        color: white;
        font-weight: 600;
        font-size: 15px;
        padding: 14px 32px;
        border-radius: 50px;
        text-decoration: none;
        border: 1.5px solid rgba(255,255,255,0.3);
        transition: all 0.3s ease;
        backdrop-filter: blur(8px);
    }

    .btn-hero-outline:hover {
        background: rgba(255,255,255,0.18);
        border-color: rgba(255,255,255,0.6);
        transform: translateY(-3px);
    }

    /* ══ STATS (2 cartes) ══ */
    .hero-stats {
        display: flex;
        gap: 0;
        justify-content: center;
        flex-wrap: wrap;
        background: rgba(255,255,255,0.07);
        border: 1px solid rgba(255,255,255,0.12);
        border-radius: 20px;
        backdrop-filter: blur(12px);
        overflow: hidden;
        max-width: 400px;
        margin: 0 auto;
    }

    .hero-stats > div {
        flex: 1;
        min-width: 140px;
        padding: 24px 20px;
        border-right: 1px solid rgba(255,255,255,0.1);
        transition: background 0.3s;
    }

    .hero-stats > div:last-child { border-right: none; }
    .hero-stats > div:hover { background: rgba(255,255,255,0.08); }

    .hstat-num {
        display: block;
        font-size: 2rem;
        font-weight: 800;
        color: #ffffff;
        line-height: 1;
        margin-bottom: 6px;
        font-variant-numeric: tabular-nums;
    }

    .hstat-lbl {
        font-size: 11px;
        color: rgba(255,255,255,0.55);
        text-transform: uppercase;
        letter-spacing: 0.8px;
        font-weight: 600;
    }

    /* ══ FEATURES SECTION ══ */
    .features-section {
        padding: 90px 40px;
        background: #f0f4ff;
    }

    .section-header {
        text-align: center;
        margin-bottom: 56px;
    }

    .section-eyebrow {
        display: inline-block;
        font-size: 12px;
        font-weight: 700;
        text-transform: uppercase;
        letter-spacing: 1.5px;
        color: #7c3aed;
        background: #ede9fe;
        padding: 6px 16px;
        border-radius: 50px;
        margin-bottom: 14px;
    }

    .section-title {
        font-size: 2rem;
        font-weight: 800;
        color: #1a1a2e;
        margin-bottom: 12px;
    }

    .section-sub {
        font-size: 1rem;
        color: #64748b;
        max-width: 460px;
        margin: 0 auto;
        line-height: 1.6;
    }

    .features-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
        gap: 20px;
        max-width: 1100px;
        margin: 0 auto;
    }

    .feature-card {
        background: white;
        border: 1.5px solid #e2e8f0;
        border-radius: 20px;
        padding: 32px 28px;
        text-decoration: none;
        color: inherit;
        display: block;
        transition: all 0.35s cubic-bezier(0.34, 1.56, 0.64, 1);
        position: relative;
        overflow: hidden;
    }

    .feature-card::before {
        content: '';
        position: absolute;
        top: 0; left: 0; right: 0;
        height: 4px;
        background: var(--card-accent, linear-gradient(90deg, #667eea, #764ba2));
        transform: scaleX(0);
        transform-origin: left;
        transition: transform 0.35s ease;
        border-radius: 20px 20px 0 0;
    }

    .feature-card:hover {
        transform: translateY(-8px);
        border-color: #c7d2fe;
        box-shadow: 0 20px 40px rgba(102,126,234,0.12);
    }

    .feature-card:hover::before { transform: scaleX(1); }

    .feature-card.accent-card {
        background: linear-gradient(135deg, #667eea, #764ba2);
        border: none;
        color: white;
    }

    .feature-card.accent-card:hover {
        transform: translateY(-8px);
        box-shadow: 0 20px 40px rgba(102,126,234,0.35);
    }

    .feature-icon {
        width: 56px; height: 56px;
        border-radius: 14px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 26px;
        margin-bottom: 20px;
        transition: transform 0.3s ease;
    }

    .feature-card:hover .feature-icon { transform: scale(1.1) rotate(-5deg); }

    .feature-card h3 {
        font-size: 17px;
        font-weight: 700;
        color: #1a1a2e;
        margin-bottom: 8px;
    }

    .feature-card.accent-card h3 { color: white; }

    .feature-card p {
        font-size: 14px;
        color: #64748b;
        line-height: 1.65;
    }

    .feature-card.accent-card p { color: rgba(255,255,255,0.72); }

    .feature-arrow {
        position: absolute;
        bottom: 20px; right: 24px;
        font-size: 20px;
        color: #c7d2fe;
        transition: transform 0.3s ease, color 0.3s;
    }

    .feature-card:hover .feature-arrow {
        transform: translate(4px, -4px);
        color: #667eea;
    }

    .feature-card.accent-card .feature-arrow { color: rgba(255,255,255,0.5); }

    /* ══ HOW IT WORKS ══ */
    .how-section {
        padding: 90px 40px;
        background: linear-gradient(135deg, #1a1a2e 0%, #0f3460 60%, #533483 100%);
        text-align: center;
        position: relative;
        overflow: hidden;
    }

    .how-section::before {
        content: '';
        position: absolute;
        width: 800px; height: 800px;
        background: radial-gradient(circle, rgba(102,126,234,0.15) 0%, transparent 60%);
        top: 50%; left: 50%;
        transform: translate(-50%, -50%);
        pointer-events: none;
    }

    .how-section .section-eyebrow {
        background: rgba(255,255,255,0.1);
        color: rgba(255,255,255,0.8);
        border: 1px solid rgba(255,255,255,0.15);
    }

    .how-section .section-title { color: white; }
    .how-section .section-sub   { color: rgba(255,255,255,0.55); }

    .steps-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
        gap: 0;
        max-width: 900px;
        margin: 0 auto;
        position: relative;
        z-index: 1;
    }

    .step-item {
        padding: 36px 28px;
        position: relative;
        transition: transform 0.3s ease;
    }

    .step-item:hover { transform: translateY(-6px); }

    .step-item:not(:last-child)::after {
        content: '→';
        position: absolute;
        right: -10px;
        top: 50%;
        transform: translateY(-50%);
        font-size: 20px;
        color: rgba(255,255,255,0.2);
    }

    @media (max-width: 600px) {
        .step-item:not(:last-child)::after { display: none; }
    }

    .step-num {
        width: 60px; height: 60px;
        border-radius: 50%;
        background: rgba(255,255,255,0.08);
        border: 2px solid rgba(255,255,255,0.2);
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 22px;
        font-weight: 800;
        color: white;
        margin: 0 auto 20px;
        position: relative;
        transition: all 0.3s ease;
    }

    .step-item:hover .step-num {
        background: rgba(102,126,234,0.4);
        border-color: #667eea;
        box-shadow: 0 0 0 8px rgba(102,126,234,0.15);
    }

    .step-label {
        font-size: 11px;
        font-weight: 700;
        text-transform: uppercase;
        letter-spacing: 1px;
        color: rgba(255,255,255,0.4);
        margin-bottom: 10px;
    }

    .step-title {
        font-size: 16px;
        font-weight: 700;
        color: white;
        margin-bottom: 10px;
    }

    .step-desc {
        font-size: 13px;
        color: rgba(255,255,255,0.55);
        line-height: 1.65;
    }

    /* ══ FOOTER ══ */
    .footer {
        background: #0f0f1a;
        color: rgba(255,255,255,0.4);
        text-align: center;
        padding: 28px 24px;
        font-size: 13px;
        letter-spacing: 0.3px;
    }

    .footer span {
        color: rgba(255,255,255,0.75);
        font-weight: 700;
    }

    /* ══ SCROLL REVEAL ══ */
    .reveal {
        opacity: 0;
        transform: translateY(30px);
        transition: opacity 0.6s ease, transform 0.6s ease;
    }

    .reveal.visible {
        opacity: 1;
        transform: translateY(0);
    }

    /* ══ RESPONSIVE ══ */
    @media (max-width: 640px) {
        .features-section, .how-section { padding: 60px 20px; }
        .hero-stats > div { min-width: 120px; }
        .hstat-num { font-size: 1.6rem; }
        .hero-stats { max-width: 300px; }
    }
</style>

<!-- ══ HERO PLEIN ÉCRAN ══ -->
<section class="hero-fullscreen">
    <div class="hero-particles" id="hParticles"></div>
    <div class="hero-content">

        <div class="hero-badge">
            <span class="badge-dot"></span>
            Système de gestion médicale
        </div>

        <h1 class="hero-h1">
            Simplifiez la gestion<br>de votre <em>cabinet médical</em>
        </h1>

        <p class="hero-sub">
            Une plateforme centralisée pour planifier, suivre et optimiser<br>
            tous les rendez-vous de votre équipe médicale.
        </p>

        <div class="hero-cta-row">
            <a href="${pageContext.request.contextPath}/RdvServlet?action=create" class="btn-hero-primary">
                ＋ Nouveau rendez-vous
            </a>
            <a href="${pageContext.request.contextPath}/RdvServlet?action=list" class="btn-hero-outline">
                Voir l'agenda →
            </a>
        </div>

        <div class="hero-stats">
            <div>
                <span class="hstat-num" data-target="<%= nbRdv %>">0</span>
                <div class="hstat-lbl">RDV aujourd'hui</div>
            </div>
            <div>
                <span class="hstat-num"><%= prochainCreneau %></span>
                <div class="hstat-lbl">Prochain créneau</div>
            </div>
        </div>

    </div>
</section>

<!-- ══ FONCTIONNALITÉS ══ -->
<section class="features-section">
    <div class="section-header reveal">
        <span class="section-eyebrow">Fonctionnalités</span>
        <h2 class="section-title">Tout pour votre cabinet</h2>
        <p class="section-sub">Des outils pensés pour le quotidien médical, accessibles en quelques clics.</p>
    </div>

    <div class="features-grid">

        <a href="${pageContext.request.contextPath}/PatientServlet?action=list"
           class="feature-card reveal"
           style="--card-accent: linear-gradient(90deg, #4ade80, #22c55e);">
            <div class="feature-icon" style="background:#f0fdf4;">👤</div>
            <h3>Dossiers patients</h3>
            <p>Créez et gérez les dossiers de vos patients, historiques médicaux et coordonnées en toute sécurité.</p>
            <span class="feature-arrow">↗</span>
        </a>

        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list"
           class="feature-card reveal"
           style="--card-accent: linear-gradient(90deg, #60a5fa, #3b82f6);">
            <div class="feature-icon" style="background:#eff6ff;">👨‍⚕️</div>
            <h3>Équipe médicale</h3>
            <p>Gérez vos praticiens, leurs spécialités et leurs disponibilités en temps réel.</p>
            <span class="feature-arrow">↗</span>
        </a>

        <a href="${pageContext.request.contextPath}/RdvServlet?action=list"
           class="feature-card reveal"
           style="--card-accent: linear-gradient(90deg, #fb923c, #f97316);">
            <div class="feature-icon" style="background:#fff7ed;">📅</div>
            <h3>Agenda centralisé</h3>
            <p>Visualisez et gérez tous les rendez-vous du cabinet depuis un tableau de bord unifié.</p>
            <span class="feature-arrow">↗</span>
        </a>

        <a href="${pageContext.request.contextPath}/RdvServlet?action=create"
           class="feature-card accent-card reveal">
            <div class="feature-icon" style="background:rgba(255,255,255,0.15);">➕</div>
            <h3>Nouveau rendez-vous</h3>
            <p>Planifiez rapidement un rendez-vous en choisissant le patient et le médecin disponible.</p>
            <span class="feature-arrow">↗</span>
        </a>

    </div>
</section>

<!-- ══ COMMENT ÇA MARCHE ══ -->
<section class="how-section">
    <div class="section-header reveal">
        <span class="section-eyebrow">Processus</span>
        <h2 class="section-title">Comment ça marche ?</h2>
        <p class="section-sub">Trois étapes simples pour un cabinet bien organisé.</p>
    </div>

    <div class="steps-grid">

        <div class="step-item reveal">
            <div class="step-num">1</div>
            <div class="step-label">Étape 1</div>
            <div class="step-title">Enregistrer le patient</div>
            <p class="step-desc">Créez ou retrouvez le dossier patient avec toutes ses informations médicales.</p>
        </div>

        <div class="step-item reveal">
            <div class="step-num">2</div>
            <div class="step-label">Étape 2</div>
            <div class="step-title">Choisir le médecin</div>
            <p class="step-desc">Sélectionnez le praticien et consultez ses disponibilités en direct.</p>
        </div>

        <div class="step-item reveal">
            <div class="step-num">3</div>
            <div class="step-label">Étape 3</div>
            <div class="step-title">Confirmer le RDV</div>
            <p class="step-desc">Planifiez et retrouvez immédiatement le RDV dans l'agenda du cabinet.</p>
        </div>

    </div>
</section>

<!-- ══ FOOTER ══ -->
<div class="footer">
    <span>MediRendezVous</span> &nbsp;·&nbsp; Cabinet Médical Numérique &nbsp;·&nbsp;
    <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %>
</div>

<script>
    /* ── Particules hero ── */
    (function () {
        var c = document.getElementById('hParticles');
        if (!c) return;
        for (var i = 0; i < 28; i++) {
            var d = document.createElement('div');
            d.className = 'particle';
            var size = (Math.random() * 4 + 3).toFixed(0);
            d.style.cssText = [
                'left:' + (Math.random() * 100).toFixed(1) + '%',
                'top:'  + (Math.random() * 100).toFixed(1) + '%',
                'width:' + size + 'px',
                'height:' + size + 'px',
                'animation-delay:' + (Math.random() * 4).toFixed(2) + 's',
                'animation-duration:' + (4 + Math.random() * 5).toFixed(1) + 's'
            ].join(';');
            c.appendChild(d);
        }
    })();

    /* ── Compteurs animés ── */
    document.querySelectorAll('.hstat-num[data-target]').forEach(function (el) {
        var target = parseInt(el.dataset.target, 10);
        if (!target || isNaN(target)) { 
            el.textContent = '0'; 
            return; 
        }
        var v = 0;
        var step = Math.max(1, Math.ceil(target / 50));
        var iv = setInterval(function () {
            v = Math.min(v + step, target);
            el.textContent = v;
            if (v >= target) clearInterval(iv);
        }, 30);
    });

    /* ── Scroll reveal ── */
    (function() {
        var items = document.querySelectorAll('.reveal');
        if (!items.length) return;
        
        var observer = new IntersectionObserver(function(entries) {
            entries.forEach(function(entry) {
                if (entry.isIntersecting) {
                    var siblings = Array.from(entry.target.parentElement.querySelectorAll('.reveal'));
                    var pos = siblings.indexOf(entry.target);
                    entry.target.style.transitionDelay = (pos * 80) + 'ms';
                    entry.target.classList.add('visible');
                    observer.unobserve(entry.target);
                }
            });
        }, { threshold: 0.12 });
        
        items.forEach(function(el) { observer.observe(el); });
    })();
</script>