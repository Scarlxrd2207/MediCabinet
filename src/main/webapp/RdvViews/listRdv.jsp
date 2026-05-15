<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="Models.RdvBean, java.util.List, java.util.Map, java.text.SimpleDateFormat" %>

<jsp:include page="../includes/header.jsp">
    <jsp:param name="title" value="Liste des Rendez-vous" />
</jsp:include>

<%
    String message = (String) request.getAttribute("message");
    if(message == null) message = request.getParameter("message");
    
    String error = (String) request.getAttribute("error");
    if(error == null) error = request.getParameter("error");

    List<RdvBean> rdvs = (List<RdvBean>) request.getAttribute("rdvs");
    Map<String, String> medecinNoms = (Map<String, String>) request.getAttribute("medecinNoms");
    Map<String, String> patientNoms = (Map<String, String>) request.getAttribute("patientNoms");

    if(rdvs == null) rdvs = new java.util.ArrayList<>();
    if(medecinNoms == null) medecinNoms = new java.util.HashMap<>();
    if(patientNoms == null) patientNoms = new java.util.HashMap<>();

    int totalRdvs = rdvs.size();
    
    int countConfirmes = 0, countAttente = 0, countAnnules = 0;
    for(RdvBean rdv : rdvs) {
        String statut = rdv.getStatut();
        if(statut == null) statut = "en attente";
        if("confirmé".equals(statut)) countConfirmes++;
        else if("en attente".equals(statut)) countAttente++;
        else if("annulé".equals(statut)) countAnnules++;
    }

    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
%>

<style>
/* ===== STYLES SPECIFIQUES POUR LA PAGE RDV ===== */
.container {
    max-width: 1200px;
    margin: 20px auto;
    padding: 20px;
    background: white;
    border-radius: 15px;
    box-shadow: 0 4px 6px rgba(0,0,0,0.1);
}

/* ===== STATS COLORÉES ===== */
.stats-container {
    display: flex;
    gap: 20px;
    margin-bottom: 25px;
    flex-wrap: wrap;
}

.stats-card {
    flex: 1;
    min-width: 200px;
    padding: 20px;
    border-radius: 15px;
    text-align: center;
    box-shadow: 0 4px 15px rgba(0,0,0,0.2);
    transition: transform 0.3s ease;
}

.stats-card:hover {
    transform: translateY(-5px);
}

/* Cartes colorées */
.stats-card.total {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
}

.stats-card.confirme {
    background: linear-gradient(135deg, #10b981 0%, #059669 100%);
    color: white;
}

.stats-card.attente {
    background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
    color: white;
}

.stats-card.annule {
    background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
    color: white;
}

.stats-card h3 {
    margin: 0 0 10px 0;
    font-size: 14px;
    opacity: 0.9;
    text-transform: uppercase;
    letter-spacing: 1px;
}

.stats-number {
    font-size: 36px;
    font-weight: bold;
    margin: 10px 0;
}

.stats-label {
    font-size: 11px;
    opacity: 0.8;
}

/* ===== MESSAGES ===== */
.message {
    background: #d4edda;
    color: #155724;
    padding: 12px;
    margin-bottom: 20px;
    border-radius: 8px;
    border-left: 4px solid #28a745;
}

.error {
    background: #f8d7da;
    color: #721c24;
    padding: 12px;
    margin-bottom: 20px;
    border-radius: 8px;
    border-left: 4px solid #dc3545;
}

/* ===== TOOLBAR : RECHERCHE À GAUCHE, FILTRES À DROITE ===== */
.toolbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 20px;
    flex-wrap: wrap;
    gap: 15px;
}

/* RECHERCHE À GAUCHE */
.search-wrap {
    width: 300px;
    position: relative;
}

.search-wrap input {
    width: 100%;
    padding: 12px 12px 12px 40px;
    border: 2px solid #e0e0e0;
    border-radius: 25px;
    font-size: 14px;
    transition: all 0.3s ease;
    background: white;
}

.search-wrap input:focus {
    outline: none;
    border-color: #667eea;
    box-shadow: 0 0 0 3px rgba(102,126,234,0.1);
}

.search-icon {
    position: absolute;
    left: 15px;
    top: 50%;
    transform: translateY(-50%);
    font-size: 16px;
    color: #999;
}

/* GROUPE FILTRES À DROITE */
.filters-group {
    display: flex;
    gap: 15px;
    align-items: center;
}

/* FILTRE STATUT */
.filter-wrap select {
    padding: 12px;
    border: 2px solid #e0e0e0;
    border-radius: 8px;
    font-size: 14px;
    transition: all 0.3s ease;
    background: white;
    cursor: pointer;
    min-width: 160px;
}

.filter-wrap select:focus {
    outline: none;
    border-color: #667eea;
}

/* BOUTON AJOUTER */
.btn-success {
    background: #10b981;
    padding: 12px 24px;
    border-radius: 8px;
    text-decoration: none;
    color: white;
    font-weight: 600;
    font-size: 14px;
    display: inline-block;
    transition: all 0.3s ease;
    border: none;
    cursor: pointer;
    white-space: nowrap;
}

.btn-success:hover {
    background: #059669;
    transform: translateY(-2px);
    box-shadow: 0 4px 12px rgba(16,185,129,0.3);
}

/* ===== TABLEAU AVEC THEME VIOLET ===== */
.table-wrap {
    background: white;
    border-radius: 15px;
    overflow: hidden;
    box-shadow: 0 2px 8px rgba(0,0,0,0.1);
    border: 1px solid #eee;
}

.data-table {
    width: 100%;
    border-collapse: collapse;
}

/* En-tête du tableau avec dégradé violet */
.data-table thead {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.data-table th {
    padding: 15px 12px;
    text-align: left;
    color: white;
    font-weight: 600;
    font-size: 14px;
    text-transform: uppercase;
    letter-spacing: 0.5px;
}

.data-table td {
    padding: 12px;
    border-bottom: 1px solid #f0f0f0;
    color: #333;
    font-size: 14px;
}

/* Alternance des lignes */
.data-table tbody tr:nth-child(even) {
    background: #f8f9ff;
}

.data-table tbody tr:hover {
    background: #e8eaff;
    transform: scale(1.01);
    transition: all 0.2s ease;
}

/* ===== BADGES STATUT ===== */
.badge {
    display: inline-block;
    padding: 4px 12px;
    border-radius: 20px;
    font-size: 12px;
    font-weight: 500;
}

.badge-confirme { background: #d4edda; color: #155724; }
.badge-attente { background: #fff3cd; color: #856404; }
.badge-annule { background: #f8d7da; color: #721c24; }

/* ===== BOUTONS ACTIONS ===== */
.btn {
    padding: 6px 12px;
    border-radius: 6px;
    text-decoration: none;
    font-size: 12px;
    font-weight: 500;
    color: white;
    margin: 0 2px;
    display: inline-block;
    transition: all 0.3s ease;
    border: none;
    cursor: pointer;
}

.btn-view { background: #3b82f6; }
.btn-edit { background: #f59e0b; }
.btn-delete { background: #ef4444; }
.btn-confirm { background: #10b981; }
.btn-cancel { background: #ef4444; }

.btn:hover {
    transform: translateY(-2px);
    box-shadow: 0 2px 8px rgba(0,0,0,0.2);
}

/* ===== RÉSULTAT COUNT COLORÉ ===== */
.result-count {
    margin-bottom: 15px;
    padding: 10px 15px;
    border-radius: 8px;
    display: inline-block;
    font-size: 14px;
    font-weight: 500;
}

.result-count strong {
    font-size: 16px;
}

/* ===== AUCUN RÉSULTAT ===== */
.no-results {
    text-align: center;
    padding: 40px;
    color: #999;
    font-size: 16px;
}

/* ===== LIENS RAPIDES ===== */
.quick-links {
    margin-top: 20px;
    text-align: center;
    display: flex;
    gap: 10px;
    justify-content: center;
    flex-wrap: wrap;
}

.actions-cell {
    white-space: nowrap;
}

/* ===== RESPONSIVE ===== */
@media (max-width: 768px) {
    .stats-container {
        flex-direction: column;
    }
    
    .toolbar {
        flex-direction: column;
        align-items: stretch;
    }
    
    .search-wrap {
        width: 100%;
    }
    
    .filters-group {
        flex-direction: column;
        width: 100%;
    }
    
    .filter-wrap select {
        width: 100%;
    }
    
    .btn-success {
        text-align: center;
        display: block;
    }
    
    .data-table th, 
    .data-table td {
        font-size: 12px;
        padding: 8px;
    }
    
    .actions-cell {
        display: flex;
        flex-wrap: wrap;
        gap: 5px;
    }
    
    .btn {
        font-size: 10px;
        padding: 4px 8px;
    }
}
</style>

<div class="container">
    <!-- STATISTIQUES COLORÉES -->
    <div class="stats-container">
        <div class="stats-card total">
            <h3>📊 TOTAL RDV</h3>
            <div class="stats-number" id="totalRdvs"><%= totalRdvs %></div>
            <div class="stats-label">Rendez-vous enregistrés</div>
        </div>
        
        <div class="stats-card confirme">
            <h3>✅ CONFIRMÉS</h3>
            <div class="stats-number"><%= countConfirmes %></div>
            <div class="stats-label">Rendez-vous confirmés</div>
        </div>
        
        <div class="stats-card attente">
            <h3>⏳ EN ATTENTE</h3>
            <div class="stats-number"><%= countAttente %></div>
            <div class="stats-label">Rendez-vous en attente</div>
        </div>
        
        <div class="stats-card annule">
            <h3>❌ ANNULÉS</h3>
            <div class="stats-number"><%= countAnnules %></div>
            <div class="stats-label">Rendez-vous annulés</div>
        </div>
    </div>
    
    <!-- MESSAGES -->
    <% if(message != null && !message.isEmpty()) { %>
        <div class="message">✅ <%= message %></div>
    <% } %>
    
    <% if(error != null && !error.isEmpty()) { %>
        <div class="error">❌ <%= error %></div>
    <% } %>
    
    <!-- TOOLBAR : RECHERCHE À GAUCHE | FILTRES À DROITE -->
    <div class="toolbar">
        <div class="search-wrap">
            <span class="search-icon">🔍</span>
            <input type="text" id="searchInput" placeholder="Rechercher médecin/patient..." onkeyup="filterTable()">
        </div>
        
        <div class="filters-group">
            <div class="filter-wrap">
                <select id="statusFilter" onchange="filterTable()">
                    <option value="">🏷️ Tous les statuts</option>
                    <option value="en attente">⏳ En attente</option>
                    <option value="confirmé">✅ Confirmé</option>
                    <option value="annulé">❌ Annulé</option>
                </select>
            </div>
            
            <div>
                <a href="${pageContext.request.contextPath}/RdvServlet?action=create" class="btn-success">➕ Nouveau RDV</a>
            </div>
        </div>
    </div>
    
    <!-- RÉSULTAT COUNT COLORÉ -->
    <div class="result-count" id="resultCount"></div>
    
    <!-- TABLEAU -->
    <div class="table-wrap">
        <table class="data-table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Médecin</th>
                    <th>Patient</th>
                    <th>Date</th>
                    <th>Heure</th>
                    <th>Statut</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody id="tableBody">
            <% if(rdvs.isEmpty()){ %>
                <tr>
                    <td colspan="7" class="no-results">📭 Aucun rendez-vous trouvé dans la base de données</td>
                </tr>
            <% } else { 
                for(RdvBean rdv : rdvs) {
                    String medecinNom = medecinNoms.get(rdv.getIdmed());
                    if(medecinNom == null) medecinNom = rdv.getIdmed();

                    String patientNom = patientNoms.get(rdv.getIdpat());
                    if(patientNom == null) patientNom = rdv.getIdpat();

                    String dateStr = (rdv.getDate_rdv() != null) ? sdf.format(rdv.getDate_rdv()) : "-";
                    String heureStr = (rdv.getHeure() != null && !rdv.getHeure().trim().isEmpty()) ? rdv.getHeure() : "--:--";

                    String statut = rdv.getStatut();
                    if(statut == null) statut = "en attente";

                    String badgeClass = "";
                    String badgeIcon = "";
                    if("confirmé".equals(statut)) {
                        badgeClass = "badge-confirme";
                        badgeIcon = "✅";
                    } else if("en attente".equals(statut)) {
                        badgeClass = "badge-attente";
                        badgeIcon = "⏳";
                    } else {
                        badgeClass = "badge-annule";
                        badgeIcon = "❌";
                    }
            %>
                <tr>
                    <td><strong><%= rdv.getIdrdv() %></strong></td>
                    <td style="font-weight: bold; color: #667eea;"><%= medecinNom %></td>
                    <td><%= patientNom %></td>
                    <td><%= dateStr %></td>
                    <td><%= heureStr %></td>
                    <td><span class="badge <%= badgeClass %>"><%= badgeIcon %> <%= statut %></span></td>
                    <td class="actions-cell">
                        <a href="${pageContext.request.contextPath}/RdvServlet?action=view&id=<%= rdv.getIdrdv() %>" class="btn btn-view">👁️ Voir</a>
                        <a href="${pageContext.request.contextPath}/RdvServlet?action=update&id=<%= rdv.getIdrdv() %>" class="btn btn-edit">✏️ Modifier</a>
                        <% if("en attente".equals(statut)) { %>
                            <a href="${pageContext.request.contextPath}/RdvServlet?action=confirm&idrdv=<%= rdv.getIdrdv() %>" class="btn btn-confirm" onclick="return confirm('✅ Confirmer ce rendez-vous ?')">Confirmer</a>
                        <% } %>
                        <% if(!"annulé".equals(statut)) { %>
                            <a href="${pageContext.request.contextPath}/RdvServlet?action=cancel&idrdv=<%= rdv.getIdrdv() %>" class="btn btn-cancel" onclick="return confirm('❌ Annuler ce rendez-vous ?')">Annuler</a>
                        <% } %>
                        <a href="${pageContext.request.contextPath}/RdvServlet?action=delete&id=<%= rdv.getIdrdv() %>" class="btn btn-delete" onclick="return confirm('🗑️ Supprimer ce rendez-vous ?')">🗑️ Supprimer</a>
                    </td>
                </tr>
            <% } } %>
            </tbody>
        </table>
    </div>
    
    <!-- LIENS RAPIDES -->
    <div class="quick-links">
        <a href="${pageContext.request.contextPath}/PatientServlet?action=list" class="btn btn-view">👥 Voir les patients</a>
        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" class="btn btn-view">👨‍⚕️ Voir les médecins</a>
    </div>
</div>

<script>
function filterTable() {
    let searchInput = document.getElementById("searchInput").value.toLowerCase();
    let statusFilter = document.getElementById("statusFilter").value.toLowerCase();
    let rows = document.querySelectorAll("#tableBody tr");
    let visibleCount = 0;
    
    rows.forEach(row => {
        if(row.cells && row.cells.length > 0 && row.cells[0]) {
            let medecin = row.cells[1] ? row.cells[1].innerText.toLowerCase() : "";
            let patient = row.cells[2] ? row.cells[2].innerText.toLowerCase() : "";
            let statut = row.cells[5] ? row.cells[5].innerText.toLowerCase() : "";
            
            let matchesSearch = medecin.includes(searchInput) || patient.includes(searchInput);
            let matchesStatus = statusFilter === "" || statut.includes(statusFilter);
            
            if(matchesSearch && matchesStatus) {
                row.style.display = "";
                visibleCount++;
            } else {
                row.style.display = "none";
            }
        } else if(row.cells && row.cells.length === 1) {
            if(searchInput === "" && statusFilter === "") {
                row.style.display = "";
            } else {
                row.style.display = "none";
            }
        }
    });
    
    // Mettre à jour le compteur coloré
    let resultCountDiv = document.getElementById("resultCount");
    let totalRdvs = <%= totalRdvs %>;
    
    if (visibleCount === 0) {
        resultCountDiv.innerHTML = '<strong>⚠️ Aucun résultat</strong> ne correspond à votre recherche';
        resultCountDiv.style.background = "#fff3cd";
        resultCountDiv.style.color = "#856404";
        resultCountDiv.style.borderLeft = "4px solid #ffc107";
    } else if (visibleCount === totalRdvs) {
        resultCountDiv.innerHTML = '<strong>📊 ' + visibleCount + '</strong> rendez-vous affiché(s) sur ' + totalRdvs;
        resultCountDiv.style.background = "#d4edda";
        resultCountDiv.style.color = "#155724";
        resultCountDiv.style.borderLeft = "4px solid #28a745";
    } else {
        resultCountDiv.innerHTML = '<strong>🔍 ' + visibleCount + '</strong> rendez-vous trouvé(s) sur ' + totalRdvs;
        resultCountDiv.style.background = "#d1ecf1";
        resultCountDiv.style.color = "#0c5460";
        resultCountDiv.style.borderLeft = "4px solid #17a2b8";
    }
}

// Initialiser au chargement
document.addEventListener('DOMContentLoaded', function() {
    filterTable();
});
</script>

