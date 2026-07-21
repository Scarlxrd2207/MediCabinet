<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="Models.MedecinBean, java.util.List" %>
<jsp:include page="../includes/header.jsp">
    <jsp:param name="title" value="Modifier un Médecin" />
</jsp:include>

<%
    MedecinBean medecin = (MedecinBean) request.getAttribute("medecin");
    String error = (String) request.getAttribute("error");
    if(error == null) error = request.getParameter("error");
%>

<div style="max-width: 600px; margin: 0 auto; padding: 20px;">

    <div style="margin-bottom: 20px;">
        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" style="color: #667eea; text-decoration: none;">← Retour à la liste</a>
    </div>

    <% if(error != null && !error.isEmpty()) { %>
        <div style="background: #fef2f2; color: #991b1b; padding: 12px; border-radius: 8px; margin-bottom: 20px; border-left: 4px solid #ef4444;">
            ❌ <%= error %>
        </div>
    <% } %>

    <% if(medecin == null) { %>
        <div style="background: #fef2f2; color: #991b1b; padding: 20px; border-radius: 12px; text-align: center;">
            <h3>⚠️ Médecin non trouvé</h3>
            <p>Le médecin que vous cherchez n'existe pas ou a été supprimé.</p>
            <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" 
               style="background: #667eea; color: white; padding: 10px 20px; border-radius: 8px; text-decoration: none; display: inline-block; margin-top: 15px;">
                Voir la liste des médecins
            </a>
        </div>
    <% } else { %>
        <div style="background: white; border-radius: 20px; box-shadow: 0 20px 35px -10px rgba(102,126,234,0.15); overflow: hidden;">
            
            <div style="background: linear-gradient(135deg, #667eea, #764ba2); padding: 30px; color: white; text-align: center;">
                <h2 style="margin: 0 0 10px 0;">✏️ Modifier un médecin</h2>
                <p style="margin: 0; opacity: 0.9;">Mettez à jour les informations du dossier médical</p>
                
                <div style="background: rgba(255,255,255,0.15); border-radius: 16px; padding: 15px 25px; margin-top: 20px; display: inline-block;">
                    <div style="font-size: 12px; opacity: 0.8;">ID Médecin</div>
                    <div style="font-size: 24px; font-weight: 800; letter-spacing: 2px;"><%= medecin.getIdmed() %></div>
                </div>
            </div>

            <div style="padding: 30px;">
                <form action="${pageContext.request.contextPath}/MedecinServlet" method="post">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="idmed" value="<%= medecin.getIdmed() %>">

                    <div style="margin-bottom: 20px;">
                        <label style="display: block; font-weight: 600; margin-bottom: 8px; color: #475569;">👨‍⚕️ Nom complet *</label>
                        <input type="text" name="nommed" value="<%= medecin.getNommed() %>" required
                               style="width: 100%; padding: 12px 15px; border: 2px solid #e2e8f0; border-radius: 12px; font-size: 15px;">
                    </div>

                    <div style="margin-bottom: 20px;">
                        <label style="display: block; font-weight: 600; margin-bottom: 8px; color: #475569;">🏥 Spécialité *</label>
                        <select name="specialite" required style="width: 100%; padding: 12px 15px; border: 2px solid #e2e8f0; border-radius: 12px; font-size: 15px;">
                            <option value="">-- Sélectionnez --</option>
                            <option value="Généraliste" <%= "Généraliste".equals(medecin.getSpecialite()) ? "selected" : "" %>>Généraliste</option>
                            <option value="Cardiologue" <%= "Cardiologue".equals(medecin.getSpecialite()) ? "selected" : "" %>>Cardiologue</option>
                            <option value="Dermatologue" <%= "Dermatologue".equals(medecin.getSpecialite()) ? "selected" : "" %>>Dermatologue</option>
                            <option value="Pédiatre" <%= "Pédiatre".equals(medecin.getSpecialite()) ? "selected" : "" %>>Pédiatre</option>
                            <option value="Gynécologue" <%= "Gynécologue".equals(medecin.getSpecialite()) ? "selected" : "" %>>Gynécologue</option>
                            <option value="Ophtalmologue" <%= "Ophtalmologue".equals(medecin.getSpecialite()) ? "selected" : "" %>>Ophtalmologue</option>
                            <option value="Dentiste" <%= "Dentiste".equals(medecin.getSpecialite()) ? "selected" : "" %>>Dentiste</option>
                        </select>
                    </div>

                    <div style="margin-bottom: 20px;">
                        <label style="display: block; font-weight: 600; margin-bottom: 8px; color: #475569;">💰 Taux horaire (€) *</label>
                        <input type="number" name="taux_horaire" value="<%= medecin.getTaux_horaire() %>" step="1" min="0" required
                               style="width: 100%; padding: 12px 15px; border: 2px solid #e2e8f0; border-radius: 12px; font-size: 15px;">
                    </div>

                    <div style="margin-bottom: 25px;">
                        <label style="display: block; font-weight: 600; margin-bottom: 8px; color: #475569;">📍 Lieu d'exercice *</label>
                        <input type="text" name="lieu" value="<%= medecin.getLieu() %>" required
                               style="width: 100%; padding: 12px 15px; border: 2px solid #e2e8f0; border-radius: 12px; font-size: 15px;">
                    </div>

                    <div style="display: flex; gap: 15px;">
                        <button type="submit" style="flex: 1; background: linear-gradient(135deg, #667eea, #764ba2); color: white; border: none; padding: 14px; border-radius: 12px; font-size: 15px; font-weight: 600; cursor: pointer;">
                            💾 Enregistrer
                        </button>
                        <a href="${pageContext.request.contextPath}/MedecinServlet?action=list" 
                           style="display: inline-flex; align-items: center; justify-content: center; background: #f8fafc; color: #475569; border: 2px solid #e2e8f0; padding: 14px 25px; border-radius: 12px; text-decoration: none; font-weight: 600;">
                            ↩ Annuler
                        </a>
                    </div>
                </form>
            </div>
        </div>
    <% } %>
</div>

