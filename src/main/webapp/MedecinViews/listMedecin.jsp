<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="Models.MedecinBean, java.util.List" %>

<jsp:include page="../includes/header.jsp">
    <jsp:param name="title" value="Liste des Médecins" />
</jsp:include>

<%
    List<MedecinBean> medecins = (List<MedecinBean>) request.getAttribute("medecins");
    List<String> specialites = (List<String>) request.getAttribute("specialites");
    Integer totalMedecins = (Integer) request.getAttribute("totalMedecins");

    if(medecins == null) medecins = new java.util.ArrayList<>();
    if(specialites == null) specialites = new java.util.ArrayList<>();
    if(totalMedecins == null) totalMedecins = medecins.size();

    String message = (String) request.getAttribute("message");
    if(message == null) message = request.getParameter("message");

    String error = (String) request.getAttribute("error");
    if(error == null) error = request.getParameter("error");
%>

<style>
/* ===== STYLES SPECIFIQUES POUR LA PAGE MEDECINS ===== */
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

/* Carte Total Médecins - Violet */
.stats-card.total {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
}

/* Carte Résultats Affichés - Rose */
.stats-card.displayed {
    background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
    color: white;
}

.stats-card h3 {
    margin: 0 0 10px 0;
    font-size: 16px;
    opacity: 0.9;
    text-transform: uppercase;
    letter-spacing: 1px;
}

.stats-number {
    font-size: 42px;
    font-weight: bold;
    margin: 10px 0;
}

.stats-label {
    font-size: 12px;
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

/* FILTRE SPECIALITE */
.filter-wrap select {
    padding: 12px;
    border: 2px solid #e0e0e0;
    border-radius: 8px;
    font-size: 14px;
    transition: all 0.3s ease;
    background: white;
    cursor: pointer;
    min-width: 200px;
}

.filter-wrap select:focus {
    outline: none;
    border-color: #667eea;
}

/* BOUTON TOP 5 */
.btn-top5 {
    background: #ec4899;
    padding: 12px 20px;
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

.btn-top5:hover {
    background: #db2777;
    transform: translateY(-2px);
    box-shadow: 0 4px 12px rgba(236,72,153,0.3);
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

/* ===== BADGES ===== */
.badge {
    display: inline-block;
    padding: 4px 12px;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
    border-radius: 20px;
    font-size: 12px;
    font-weight: 500;
}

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
.btn-calendar { background: #8b5cf6; }

.btn:hover {
    transform: translateY(-2px);
    box-shadow: 0 2px 8px rgba(0,0,0,0.2);
}

/* ===== RÉSULTAT COUNT COLORÉ - FORME CARRÉE ===== */
.result-count {
    margin-bottom: 15px;
    padding: 12px 20px;
    border-radius: 12px;
    display: inline-block;
    font-size: 14px;
    font-weight: 500;
    width: auto;
    min-width: 280px;
    text-align: center;
}

.result-count strong {
    font-size: 18px;
    margin-right: 5px;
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
    
    .btn-top5, .btn-success {
        text-align: center;
        display: block;
    }
    
    .data-table th, 
    .data-table td {
        font-size: 12px;
        padding: 8px;
    }
    
    .action-buttons {
        display: flex;
        flex-wrap: wrap;
        gap: 5px;
    }
    
    .btn {
        font-size: 10px;
        padding: 4px 8px;
    }
    
    .result-count {
        width: 100%;
        text-align: center;
    }
}
</style>

<div class="container">
    <!-- STATISTIQUES COLORÉES -->
    <div class="stats-container">
        <div class="stats-card total">
            <h3>📊 TOTAL MÉDECINS</h3>
            <div class="stats-number" id="totalMedecins"><%= totalMedecins %></div>
            <div class="stats-label">Médecins enregistrés dans le système</div>
        </div>
        
        <div class="stats-card displayed">
            <h3>✅ RÉSULTATS AFFICHÉS</h3>
            <div class="stats-number" id="displayedCount">0</div>
            <div class="stats-label">Médecins correspondant à la recherche</div>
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
            <input type="text" id="searchInput" placeholder="Rechercher..." onkeyup="filterTable()">
        </div>
        
        <div class="filters-group">
            <div class="filter-wrap">
                <select id="specialiteFilter" onchange="filterTable()">
                    <option value="">🏷️ Toutes les spécialités</option>
                    <% if(specialites != null) {
                        for(String s : specialites){ %>
                            <option value="<%= s %>"><%= s %></option>
                    <% } } %>
                </select>
            </div>
            
            <a href="${pageContext.request.contextPath}/MedecinServlet?action=top5" class="btn-top5">🏆 Top 5 Médecins</a>
            
            <a href="${pageContext.request.contextPath}/MedecinServlet?action=create" class="btn-success">➕ Ajouter</a>
        </div>
    </div>
    
    <!-- RÉSULTAT COUNT COLORÉ - FORME CARRÉE -->
    <div class="result-count" id="resultCount"></div>
    
    <!-- TABLEAU -->
    <div class="table-wrap">
        <table class="data-table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Nom Complet</th>
                    <th>Spécialité</th>
                    <th>Taux Horaire</th>
                    <th>Lieu</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody id="tableBody">
            <% if(medecins.isEmpty()){ %>
                <tr>
                    <td colspan="6" class="no-results">📭 Aucun médecin trouvé dans la base de données</td>
                </tr>
            <% } else { 
                for(MedecinBean m : medecins) { %>
                <tr>
                    <td><strong><%= m.getIdmed() %></strong></td>
                    <td style="font-weight: bold; color: #667eea;"><%= m.getNommed() %></td>
                    <td><span class="badge"><%= m.getSpecialite() %></span></td>
                    <td><%= m.getTaux_horaire() %> €/h</td>
                    <td><%= m.getLieu() %></td>
                    <td class="action-buttons">
                        <a href="MedecinServlet?action=view&id=<%= m.getIdmed() %>" class="btn btn-view">👁️ Voir</a>
                        <a href="MedecinServlet?action=update&id=<%= m.getIdmed() %>" class="btn btn-edit">✏️ Modifier</a>
                        <a href="MedecinServlet?action=showHoraires&idmed=<%= m.getIdmed() %>" class="btn btn-calendar">📅 Horaires</a>
                        <a href="MedecinServlet?action=delete&id=<%= m.getIdmed() %>" class="btn btn-delete"
                           onclick="return confirm('⚠️ Êtes-vous sûr de vouloir supprimer ce médecin ?')">🗑️ Supprimer</a>
                    </td>
                </tr>
            <% } } %>
            </tbody>
        </table>
    </div>
    
    <!-- LIENS RAPIDES -->
    <div class="quick-links">
        <a href="${pageContext.request.contextPath}/PatientServlet?action=list" class="btn btn-view">👥 Voir les patients</a>
        <a href="${pageContext.request.contextPath}/RdvServlet?action=create" class="btn btn-view" style="background: #06b6d4;">📅 Prendre Rendez-vous</a>
    </div>
</div>

<script>
function filterTable() {
    let searchInput = document.getElementById("searchInput").value.toLowerCase();
    let specialiteFilter = document.getElementById("specialiteFilter").value.toLowerCase();
    let rows = document.querySelectorAll("#tableBody tr");
    let visibleCount = 0;
    
    rows.forEach(row => {
        if(row.cells && row.cells.length > 0 && row.cells[0]) {
            let text = row.innerText.toLowerCase();
            let specialite = row.cells[2] ? row.cells[2].innerText.toLowerCase() : "";
            
            let matchesSearch = text.includes(searchInput);
            let matchesSpecialite = specialiteFilter === "" || specialite.includes(specialiteFilter);
            
            if(matchesSearch && matchesSpecialite) {
                row.style.display = "";
                visibleCount++;
            } else {
                row.style.display = "none";
            }
        } else if(row.cells && row.cells.length === 1) {
            if(searchInput === "" && specialiteFilter === "") {
                row.style.display = "";
            } else {
                row.style.display = "none";
            }
        }
    });
    
    // Mettre à jour le compteur coloré
    document.getElementById("displayedCount").innerText = visibleCount;
    
    // Mettre à jour le message du nombre de résultats (FORME CARRÉE)
    let resultCountDiv = document.getElementById("resultCount");
    let totalMedecins = <%= totalMedecins %>;
    
    if (visibleCount === 0) {
        resultCountDiv.innerHTML = '<strong>⚠️ 0</strong> résultat trouvé';
        resultCountDiv.style.background = "#fff3cd";
        resultCountDiv.style.color = "#856404";
        resultCountDiv.style.border = "2px solid #ffc107";
        resultCountDiv.style.borderRadius = "12px";
    } else if (visibleCount === totalMedecins) {
        resultCountDiv.innerHTML = '<strong>📊 ' + visibleCount + '</strong> médecins affichés';
        resultCountDiv.style.background = "#d4edda";
        resultCountDiv.style.color = "#155724";
        resultCountDiv.style.border = "2px solid #28a745";
        resultCountDiv.style.borderRadius = "12px";
    } else {
        resultCountDiv.innerHTML = '<strong>🔍 ' + visibleCount + '</strong> médecins trouvés sur ' + totalMedecins;
        resultCountDiv.style.background = "#d1ecf1";
        resultCountDiv.style.color = "#0c5460";
        resultCountDiv.style.border = "2px solid #17a2b8";
        resultCountDiv.style.borderRadius = "12px";
    }
}

// Initialiser au chargement
document.addEventListener('DOMContentLoaded', function() {
    filterTable();
});
</script>

