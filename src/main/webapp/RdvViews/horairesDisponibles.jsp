<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="Models.MedecinBean, java.util.List, java.time.LocalDate, java.time.format.DateTimeFormatter" %>
<jsp:include page="../includes/header.jsp">
    <jsp:param name="title" value="Horaires Disponibles" />
</jsp:include>

<h2>📅 Horaires Disponibles du Médecin</h2>

<%
    MedecinBean medecin = (MedecinBean) request.getAttribute("medecin");
    List<String> horairesDisponibles = (List<String>) request.getAttribute("horairesDisponibles");
    List<String> horairesIndisponibles = (List<String>) request.getAttribute("horairesIndisponibles");
    String dateSelectionnee = (String) request.getAttribute("dateSelectionnee");
    Integer totalDisponibles = (Integer) request.getAttribute("totalDisponibles");
    
    if(totalDisponibles == null) totalDisponibles = horairesDisponibles != null ? horairesDisponibles.size() : 0;
    
    LocalDate today = LocalDate.now();
    String todayStr = today.toString();
    
    if(dateSelectionnee == null) dateSelectionnee = todayStr;
    
    DateTimeFormatter affichageFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    String dateAffichage = LocalDate.parse(dateSelectionnee).format(affichageFormatter);
%>

<div class="card">
    <% if(medecin != null) { %>
        <div style="background: #f8f9fa; padding: 15px; border-radius: 10px; margin-bottom: 20px; border-left: 4px solid #28a745;">
            <p><strong>👨‍⚕️ Médecin :</strong> <%= medecin.getIdmed() %> - <%= medecin.getNommed() %></p>
            <p><strong>🏷️ Spécialité :</strong> <%= medecin.getSpecialite() %></p>
            <p><strong>📍 Lieu :</strong> <%= medecin.getLieu() %></p>
            <p><strong>💰 Taux horaire :</strong> <%= medecin.getTaux_horaire() %> €/h</p>
        </div>
    <% } %>
    
    <!-- Sélecteur de date -->
    <div style="margin-bottom: 20px; padding: 15px; background: #f8f9fa; border-radius: 10px;">
        <label for="date"><strong>📅 Sélectionner une date :</strong></label>
        <input type="date" id="date" name="date" value="<%= dateSelectionnee %>" min="<%= todayStr %>" 
               onchange="window.location.href='${pageContext.request.contextPath}/MedecinServlet?action=showHoraires&idmed=<%= medecin.getIdmed() %>&date='+this.value"
               style="padding: 8px; margin-left: 10px; border: 1px solid #ddd; border-radius: 5px;">
        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" class="btn btn-secondary" style="margin-left: 15px;">↩ Retour</a>
    </div>
    
    <h3>🕐 Horaires disponibles pour le <strong><%= dateAffichage %></strong></h3>
    
    <% if(horairesDisponibles != null && !horairesDisponibles.isEmpty()) { %>
        <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(100px, 1fr)); gap: 10px; margin-top: 15px;">
            <% for(String horaire : horairesDisponibles) { %>
                <a href="${pageContext.request.contextPath}/RdvServlet?action=create&idmed=<%= medecin.getIdmed() %>&date=<%= dateSelectionnee %>&heure=<%= horaire %>" 
                   style="background: #d4edda; color: #155724; padding: 10px; text-align: center; border-radius: 8px; text-decoration: none; font-weight: bold; display: block;">
                    <%= horaire %>
                </a>
            <% } %>
        </div>
        <div style="margin-top: 15px; text-align: center; color: #155724;">
            ✅ <%= totalDisponibles %> créneau(x) disponible(s)
        </div>
    <% } else { %>
        <div class="error" style="text-align: center;">
            ⚠️ Aucun horaire disponible pour cette date.<br>
            <small>Horaires disponibles : 8h00 - 18h00 (tranche de 30 minutes)</small>
        </div>
    <% } %>
    
    <!-- Horaires indisponibles (déroulant) - Données provenant de la table rdv -->
    <% if(horairesIndisponibles != null && !horairesIndisponibles.isEmpty()) { %>
        <details style="margin-top: 20px;">
            <summary style="cursor: pointer; color: #666;">📋 Horaires déjà réservés (<%= horairesIndisponibles.size() %>)</summary>
            <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(100px, 1fr)); gap: 10px; margin-top: 10px;">
                <% for(String horaire : horairesIndisponibles) { %>
                    <div style="background: #f8d7da; color: #721c24; padding: 10px; text-align: center; border-radius: 8px;">
                        <%= horaire %> ❌
                    </div>
                <% } %>
            </div>
        </details>
    <% } %>
</div>

