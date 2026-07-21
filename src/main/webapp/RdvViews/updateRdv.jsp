<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="Models.RdvBean, java.text.SimpleDateFormat, java.util.List"%>
<%@ page import="Models.MedecinBean"%>
<%@ page import="Models.PatientBean"%>

<jsp:include page="../includes/header.jsp">
    <jsp:param name="title" value="Modifier Rendez-vous" />
</jsp:include>

<%
    String error = request.getParameter("error");
    if(error == null) error = (String) request.getAttribute("error");

    RdvBean rdv = (RdvBean) request.getAttribute("rdv");
    List<MedecinBean> medecins = (List<MedecinBean>) request.getAttribute("medecins");
    List<PatientBean> patients = (List<PatientBean>) request.getAttribute("patients");
    
    if(rdv == null) {
        response.sendRedirect(request.getContextPath() + "/RdvServlet?action=list&error=Rendez-vous non trouvé");
        return;
    }
    
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    String dateStr = "";
    if(rdv.getDate_rdv() != null) {
        dateStr = sdf.format(rdv.getDate_rdv());
    }
    
    String idrdv = rdv.getIdrdv();
    String idmed = rdv.getIdmed();
    String idpat = rdv.getIdpat();
    String heure = rdv.getHeure() != null ? rdv.getHeure() : "";
    String statut = rdv.getStatut() != null ? rdv.getStatut() : "en attente";
%>

<style>
    .form-page-wrap { max-width: 600px; margin: 0 auto; padding: 20px; }
    .breadcrumb { margin-bottom: 20px; }
    .breadcrumb a { color: #667eea; text-decoration: none; }
    .form-card { background: white; border-radius: 20px; box-shadow: 0 5px 20px rgba(0,0,0,0.1); overflow: hidden; }
    .form-header { background: linear-gradient(135deg, #667eea, #764ba2); padding: 30px; color: white; text-align: center; }
    .form-header h2 { margin: 0 0 10px 0; }
    .id-badge { background: rgba(255,255,255,0.2); border-radius: 10px; padding: 10px; margin-top: 15px; display: inline-block; }
    .id-value { font-size: 20px; font-weight: bold; letter-spacing: 2px; }
    .form-body { padding: 30px; }
    .form-group { margin-bottom: 20px; }
    .form-group label { display: block; font-weight: 600; margin-bottom: 8px; color: #475569; }
    .req { color: red; }
    .input-wrap input, .input-wrap select { width: 100%; padding: 12px; border: 2px solid #e2e8f0; border-radius: 10px; font-size: 15px; }
    .input-wrap input:focus, .input-wrap select:focus { border-color: #667eea; outline: none; }
    .form-actions { display: flex; gap: 15px; margin-top: 25px; }
    .btn-submit { flex: 1; background: linear-gradient(135deg, #667eea, #764ba2); color: white; border: none; padding: 12px; border-radius: 10px; font-size: 16px; font-weight: bold; cursor: pointer; }
    .btn-cancel-form { display: inline-flex; align-items: center; justify-content: center; background: #f8fafc; color: #475569; border: 2px solid #e2e8f0; padding: 12px 25px; border-radius: 10px; text-decoration: none; }
    .alert-err { background: #fef2f2; color: #991b1b; padding: 12px; border-radius: 10px; margin-bottom: 20px; border-left: 4px solid #ef4444; }
    @media (max-width: 640px) { .form-actions { flex-direction: column; } }
</style>

<div class="form-page-wrap">

    <div class="breadcrumb">
        <a href="${pageContext.request.contextPath}/index.jsp">Accueil</a> ›
        <a href="${pageContext.request.contextPath}/RdvServlet?action=list">Rendez-vous</a> ›
        <span>Modifier</span>
    </div>

    <% if(error != null && !error.isEmpty()) { %>
        <div class="alert-err">❌ <%= error %></div>
    <% } %>

    <div class="form-card">
        <div class="form-header">
            <h2>✏️ Modifier un rendez-vous</h2>
            <p>Mettez à jour les informations</p>
            <div class="id-badge">
                <div>ID Rendez-vous</div>
                <div class="id-value"><%= idrdv %></div>
            </div>
        </div>

        <div class="form-body">
            <form action="${pageContext.request.contextPath}/RdvServlet" method="post">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="idrdv" value="<%= idrdv %>">

                <div class="form-group">
                    <label>👨‍⚕️ Médecin <span class="req">*</span></label>
                    <div class="input-wrap">
                        <select name="idmed" required>
                            <option value="">-- Sélectionnez --</option>
                            <% if(medecins != null) {
                                for(MedecinBean m : medecins){ %>
                                    <option value="<%= m.getIdmed() %>" <%= (idmed != null && idmed.equals(m.getIdmed())) ? "selected" : "" %>>
                                        <%= m.getNommed() %> (<%= m.getSpecialite() %>)
                                    </option>
                            <% } } %>
                        </select>
                    </div>
                </div>

                <div class="form-group">
                    <label>👤 Patient <span class="req">*</span></label>
                    <div class="input-wrap">
                        <select name="idpat" required>
                            <option value="">-- Sélectionnez --</option>
                            <% if(patients != null) {
                                for(PatientBean p : patients){ %>
                                    <option value="<%= p.getIdpat() %>" <%= (idpat != null && idpat.equals(p.getIdpat())) ? "selected" : "" %>>
                                        <%= p.getNom_pat() %>
                                    </option>
                            <% } } %>
                        </select>
                    </div>
                </div>

                <div class="form-group">
                    <label>📅 Date <span class="req">*</span></label>
                    <div class="input-wrap">
                        <input type="date" name="date" value="<%= dateStr %>" required>
                    </div>
                </div>

                <div class="form-group">
                    <label>🕐 Heure <span class="req">*</span></label>
                    <div class="input-wrap">
                        <select name="heure" required>
                            <option value="">-- Sélectionnez --</option>
                            <%
                                String[] heures = {"08:00", "08:30", "09:00", "09:30", "10:00", "10:30",
                                                   "11:00", "11:30", "12:00", "12:30", "13:00", "13:30",
                                                   "14:00", "14:30", "15:00", "15:30", "16:00", "16:30",
                                                   "17:00", "17:30"};
                                for(String h : heures) { %>
                                    <option value="<%= h %>" <%= (heure != null && heure.equals(h)) ? "selected" : "" %>><%= h %></option>
                            <% } %>
                        </select>
                    </div>
                </div>

                <div class="form-group">
                    <label>📋 Statut</label>
                    <div class="input-wrap">
                        <select name="statut">
                            <option value="en attente" <%= "en attente".equals(statut) ? "selected" : "" %>>En attente</option>
                            <option value="confirmé" <%= "confirmé".equals(statut) ? "selected" : "" %>>Confirmé</option>
                            <option value="annulé" <%= "annulé".equals(statut) ? "selected" : "" %>>Annulé</option>
                        </select>
                    </div>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn-submit">💾 Enregistrer</button>
                    <a href="${pageContext.request.contextPath}/RdvServlet?action=list" class="btn-cancel-form">↩ Annuler</a>
                </div>
            </form>
        </div>
    </div>
</div>

