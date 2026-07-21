package Controllers;

import Models.*;
import DAO.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Date;
import java.time.LocalDate;
import java.util.*;

@WebServlet("/RdvServlet")
public class RdvServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private RdvDAO rdvDAO;
    private MedecinDAO medecinDAO;
    private PatientDAO patientDAO;

    @Override
    public void init() throws ServletException {
        rdvDAO = new RdvDAO();
        medecinDAO = new MedecinDAO();
        patientDAO = new PatientDAO();
        System.out.println("=== RdvServlet initialisé ===");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) action = "list";
        
        System.out.println("RdvServlet GET - Action: " + action);
        
        switch (action) {
            case "create":
                showCreateForm(request, response);
                break;
            case "list":
                listRdvs(request, response);
                break;
            case "view":
                viewRdv(request, response);
                break;
            case "update":
                showUpdateForm(request, response);
                break;
            case "delete":
                deleteRdv(request, response);
                break;
            case "confirm":
                confirmRdv(request, response);
                break;
            case "cancel":
                cancelRdv(request, response);
                break;
            case "diagnostic":
                showDiagnostic(request, response);
                break;
            default:
                listRdvs(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        System.out.println("RdvServlet POST - Action: " + action);
        switch (action) {
            case "create":
                createRdv(request, response);
                break;
            case "update":
                updateRdv(request, response);
                break;
            case "updateStatus":
                updateStatus(request, response);
                break;
            default:
                listRdvs(request, response);
        }
    }

    // ================= PAGE DE DIAGNOSTIC =================
    private void showDiagnostic(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<!DOCTYPE html>");
        out.println("<html>");
        out.println("<head><title>Diagnostic RDV</title>");
        out.println("<style>");
        out.println("body { font-family: Arial; margin: 20px; }");
        out.println(".success { color: green; background: #d4edda; padding: 10px; margin: 10px 0; border-radius: 5px; }");
        out.println(".error { color: red; background: #f8d7da; padding: 10px; margin: 10px 0; border-radius: 5px; }");
        out.println(".info { background: #e3f2fd; padding: 10px; margin: 10px 0; border-radius: 5px; }");
        out.println("table { border-collapse: collapse; width: 100%; }");
        out.println("th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }");
        out.println("th { background: #4CAF50; color: white; }");
        out.println("</style>");
        out.println("</head><body>");
        out.println("<h1>🔧 Diagnostic - Rendez-vous</h1>");
        out.println("<a href='RdvServlet?action=list' style='display:inline-block;margin-bottom:20px;'>&larr; Retour</a>");
        
        try {
            // Test: Afficher les rendez-vous existants
            out.println("<div class='info'>");
            out.println("<h3>📅 Rendez-vous existants</h3>");
            List<RdvBean> rdvs = rdvDAO.getAll();
            if (rdvs != null && !rdvs.isEmpty()) {
                out.println("<table border='1'>");
                out.println("<tr><th>ID</th><th>Médecin</th><th>Patient</th><th>Date</th><th>Heure</th><th>Statut</th></tr>");
                for (RdvBean r : rdvs) {
                    out.println("<tr>");
                    out.println("<td>" + r.getIdrdv() + "</td>");
                    out.println("<td>" + r.getIdmed() + "</td>");
                    out.println("<td>" + r.getIdpat() + "</td>");
                    out.println("<td>" + r.getDate_rdv() + "</td>");
                    out.println("<td>" + r.getHeure() + "</td>");
                    out.println("<td>" + r.getStatut() + "</td>");
                    out.println("</tr>");
                }
                out.println("</table>");
            } else {
                out.println("<p>Aucun rendez-vous trouvé</p>");
            }
            out.println("</div>");
            
        } catch (Exception e) {
            out.println("<div class='error'>");
            out.println("<h3>❌ Erreur</h3>");
            out.println("<p>" + e.getMessage() + "</p>");
            out.println("</div>");
        }
        
        out.println("</body></html>");
    }

    // ================= AFFICHER FORMULAIRE DE CREATION =================
    private void showCreateForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String nextId = rdvDAO.getNextId();
        List<MedecinBean> medecins = medecinDAO.getAll();
        List<PatientBean> patients = patientDAO.getAll();
        
        String preIdmed = request.getParameter("idmed");
        String preDate = request.getParameter("date");
        String preHeure = request.getParameter("heure");
        
        request.setAttribute("nextId", nextId);
        request.setAttribute("medecins", medecins);
        request.setAttribute("patients", patients);
        request.setAttribute("preIdmed", preIdmed);
        request.setAttribute("preDate", preDate);
        request.setAttribute("preHeure", preHeure);
        
        request.getRequestDispatcher("/RdvViews/createRdv.jsp").forward(request, response);
    }

    // ================= CRÉER UN RENDEZ-VOUS =================
    private void createRdv(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        try {
            String idmed = request.getParameter("idmed");
            String idpat = request.getParameter("idpat");
            String dateStr = request.getParameter("date");
            String heureStr = request.getParameter("heure");
            
            System.out.println("=== CRÉATION RDV ===");
            System.out.println("Médecin: [" + idmed + "]");
            System.out.println("Patient: [" + idpat + "]");
            System.out.println("Date: [" + dateStr + "]");
            System.out.println("Heure: [" + heureStr + "]");
            
            // Validation
            if (idmed == null || idmed.trim().isEmpty()) {
                response.sendRedirect("RdvServlet?action=create&error=Veuillez sélectionner un médecin");
                return;
            }
            if (idpat == null || idpat.trim().isEmpty()) {
                response.sendRedirect("RdvServlet?action=create&error=Veuillez sélectionner un patient");
                return;
            }
            if (dateStr == null || dateStr.trim().isEmpty()) {
                response.sendRedirect("RdvServlet?action=create&error=Veuillez sélectionner une date");
                return;
            }
            if (heureStr == null || heureStr.trim().isEmpty()) {
                response.sendRedirect("RdvServlet?action=create&error=Veuillez sélectionner une heure");
                return;
            }
            
            // Vérifier médecin
            MedecinBean medecin = medecinDAO.getById(idmed);
            if (medecin == null) {
                response.sendRedirect("RdvServlet?action=create&error=Médecin non trouvé");
                return;
            }
            
            // Vérifier patient
            PatientBean patient = patientDAO.getById(idpat);
            if (patient == null) {
                response.sendRedirect("RdvServlet?action=create&error=Patient non trouvé");
                return;
            }
            
            // Convertir date
            LocalDate localDate = LocalDate.parse(dateStr);
            Date sqlDate = Date.valueOf(localDate);
            
            // Vérifier date passée
            if (localDate.isBefore(LocalDate.now())) {
                response.sendRedirect("RdvServlet?action=create&error=Impossible de prendre un rendez-vous dans le passé");
                return;
            }
            
            // Vérifier disponibilité
            if (!rdvDAO.isHoraireDisponible(idmed, localDate, heureStr)) {
                response.sendRedirect("RdvServlet?action=create&error=Cet horaire n'est pas disponible");
                return;
            }
            
            // Créer RDV
            RdvBean rdv = new RdvBean();
            rdv.setIdmed(idmed);
            rdv.setIdpat(idpat);
            rdv.setDate_rdv(sqlDate);
            rdv.setHeure(heureStr);
            rdv.setStatut("en attente");
            
            if (rdvDAO.create(rdv)) {
                response.sendRedirect("RdvServlet?action=list&message=Rendez-vous créé avec succès");
            } else {
                response.sendRedirect("RdvServlet?action=create&error=Erreur lors de la création");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("RdvServlet?action=create&error=" + e.getMessage());
        }
    }

    // ================= AFFICHER FORMULAIRE DE MODIFICATION =================
    private void showUpdateForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String id = request.getParameter("id");
        
        System.out.println("=== showUpdateForm RDV ===");
        System.out.println("ID reçu: " + id);
        
        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect("RdvServlet?action=list&error=ID manquant");
            return;
        }
        
        RdvBean rdv = rdvDAO.getById(id);
        if (rdv == null) {
            response.sendRedirect("RdvServlet?action=list&error=Rendez-vous non trouvé");
            return;
        }
        
        List<MedecinBean> medecins = medecinDAO.getAll();
        List<PatientBean> patients = patientDAO.getAll();
        
        request.setAttribute("rdv", rdv);
        request.setAttribute("medecins", medecins);
        request.setAttribute("patients", patients);
        
        String error = request.getParameter("error");
        if (error != null && !error.isEmpty()) {
            request.setAttribute("error", error);
        }
        
        request.getRequestDispatcher("/RdvViews/updateRdv.jsp").forward(request, response);
    }

    // ================= MODIFIER UN RENDEZ-VOUS =================
    private void updateRdv(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        
        try {
            String idrdv = request.getParameter("idrdv");
            String idmed = request.getParameter("idmed");
            String idpat = request.getParameter("idpat");
            String dateStr = request.getParameter("date");
            String heureStr = request.getParameter("heure");
            String statut = request.getParameter("statut");
            
            System.out.println("=== UPDATE RDV ===");
            System.out.println("ID RDV: [" + idrdv + "]");
            System.out.println("Médecin: [" + idmed + "]");
            System.out.println("Patient: [" + idpat + "]");
            System.out.println("Date: [" + dateStr + "]");
            System.out.println("Heure: [" + heureStr + "]");
            System.out.println("Statut: [" + statut + "]");
            
            // Validation
            if (idrdv == null || idrdv.trim().isEmpty()) {
                response.sendRedirect("RdvServlet?action=list&error=ID du rendez-vous manquant");
                return;
            }
            if (idmed == null || idmed.trim().isEmpty()) {
                response.sendRedirect("RdvServlet?action=update&id=" + idrdv + "&error=Veuillez sélectionner un médecin");
                return;
            }
            if (idpat == null || idpat.trim().isEmpty()) {
                response.sendRedirect("RdvServlet?action=update&id=" + idrdv + "&error=Veuillez sélectionner un patient");
                return;
            }
            if (dateStr == null || dateStr.trim().isEmpty()) {
                response.sendRedirect("RdvServlet?action=update&id=" + idrdv + "&error=Veuillez sélectionner une date");
                return;
            }
            if (heureStr == null || heureStr.trim().isEmpty()) {
                response.sendRedirect("RdvServlet?action=update&id=" + idrdv + "&error=Veuillez sélectionner une heure");
                return;
            }
            
            // Vérifier médecin
            MedecinBean medecin = medecinDAO.getById(idmed);
            if (medecin == null) {
                response.sendRedirect("RdvServlet?action=update&id=" + idrdv + "&error=Médecin non trouvé");
                return;
            }
            
            // Vérifier patient
            PatientBean patient = patientDAO.getById(idpat);
            if (patient == null) {
                response.sendRedirect("RdvServlet?action=update&id=" + idrdv + "&error=Patient non trouvé");
                return;
            }
            
            // Convertir date
            LocalDate localDate = LocalDate.parse(dateStr);
            Date sqlDate = Date.valueOf(localDate);
            
            // Vérifier rendez-vous existant
            RdvBean existingRdv = rdvDAO.getById(idrdv);
            if (existingRdv == null) {
                response.sendRedirect("RdvServlet?action=list&error=Rendez-vous non trouvé");
                return;
            }
            
            // Vérifier disponibilité si changement
            boolean dateHeureChanged = !existingRdv.getDate_rdv().equals(sqlDate) || 
                                       !existingRdv.getHeure().equals(heureStr);
            if (dateHeureChanged && !rdvDAO.isHoraireDisponible(idmed, localDate, heureStr)) {
                response.sendRedirect("RdvServlet?action=update&id=" + idrdv + "&error=Cet horaire n'est pas disponible");
                return;
            }
            
            // Mettre à jour
            RdvBean rdv = new RdvBean();
            rdv.setIdrdv(idrdv);
            rdv.setIdmed(idmed);
            rdv.setIdpat(idpat);
            rdv.setDate_rdv(sqlDate);
            rdv.setHeure(heureStr);
            rdv.setStatut(statut);
            
            if (rdvDAO.update(rdv)) {
                response.sendRedirect("RdvServlet?action=list&message=Rendez-vous modifié avec succès");
            } else {
                response.sendRedirect("RdvServlet?action=update&id=" + idrdv + "&error=Erreur lors de la modification");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            String idrdv = request.getParameter("idrdv");
            response.sendRedirect("RdvServlet?action=update&id=" + idrdv + "&error=" + e.getMessage());
        }
    }

    // ================= LISTER LES RENDEZ-VOUS =================
    private void listRdvs(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String message = request.getParameter("message");
        String error = request.getParameter("error");
        String filterStatus = request.getParameter("status");
        
        List<RdvBean> rdvs = rdvDAO.getAll();
        List<MedecinBean> medecins = medecinDAO.getAll();
        List<PatientBean> patients = patientDAO.getAll();
        
        Map<String, String> medecinNoms = new HashMap<>();
        Map<String, String> patientNoms = new HashMap<>();
        
        for (MedecinBean m : medecins) {
            medecinNoms.put(m.getIdmed(), m.getNommed() + " (" + m.getSpecialite() + ")");
        }
        for (PatientBean p : patients) {
            patientNoms.put(p.getIdpat(), p.getNom_pat());
        }
        
        // Filtrer par statut
        if (filterStatus != null && !filterStatus.isEmpty() && !"all".equals(filterStatus)) {
            List<RdvBean> filtered = new ArrayList<>();
            for (RdvBean rdv : rdvs) {
                if (filterStatus.equals(rdv.getStatut())) {
                    filtered.add(rdv);
                }
            }
            rdvs = filtered;
        }
        
        request.setAttribute("rdvs", rdvs);
        request.setAttribute("medecinNoms", medecinNoms);
        request.setAttribute("patientNoms", patientNoms);
        request.setAttribute("message", message);
        request.setAttribute("error", error);
        request.setAttribute("totalRdvs", rdvs.size());
        
        request.getRequestDispatcher("/RdvViews/listRdv.jsp").forward(request, response);
    }

    // ================= VOIR UN RENDEZ-VOUS =================
    private void viewRdv(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String id = request.getParameter("id");
        
        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect("RdvServlet?action=list&error=ID manquant");
            return;
        }
        
        RdvBean rdv = rdvDAO.getById(id);
        if (rdv == null) {
            response.sendRedirect("RdvServlet?action=list&error=Rendez-vous non trouvé");
            return;
        }
        
        request.setAttribute("rdv", rdv);
        request.setAttribute("medecin", medecinDAO.getById(rdv.getIdmed()));
        request.setAttribute("patient", patientDAO.getById(rdv.getIdpat()));
        
        request.getRequestDispatcher("/RdvViews/viewRdv.jsp").forward(request, response);
    }

    // ================= SUPPRIMER UN RENDEZ-VOUS =================
    private void deleteRdv(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        
        String id = request.getParameter("id");
        
        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect("RdvServlet?action=list&error=ID manquant");
            return;
        }
        
        if (rdvDAO.delete(id)) {
            response.sendRedirect("RdvServlet?action=list&message=Rendez-vous supprimé avec succès");
        } else {
            response.sendRedirect("RdvServlet?action=list&error=Erreur lors de la suppression");
        }
    }

    // ================= CONFIRMER UN RENDEZ-VOUS =================
    private void confirmRdv(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String id = request.getParameter("idrdv");
        
        if (id == null || id.isEmpty()) {
            response.sendRedirect("RdvServlet?action=list&error=ID du rendez-vous manquant");
            return;
        }
        
        if (rdvDAO.updateStatut(id, "confirmé")) {
            response.sendRedirect("RdvServlet?action=list&message=Rendez-vous confirmé avec succès");
        } else {
            response.sendRedirect("RdvServlet?action=list&error=Erreur lors de la confirmation");
        }
    }

    // ================= ANNULER UN RENDEZ-VOUS =================
    private void cancelRdv(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String id = request.getParameter("idrdv");
        
        if (id == null || id.isEmpty()) {
            response.sendRedirect("RdvServlet?action=list&error=ID du rendez-vous manquant");
            return;
        }
        
        if (rdvDAO.updateStatut(id, "annulé")) {
            response.sendRedirect("RdvServlet?action=list&message=Rendez-vous annulé avec succès");
        } else {
            response.sendRedirect("RdvServlet?action=list&error=Erreur lors de l'annulation");
        }
    }

    // ================= MISE À JOUR STATUT EN MASSE =================
    private void updateStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String[] ids = request.getParameterValues("selectedRdvs");
        String action = request.getParameter("statusAction");
        
        if (ids == null || ids.length == 0) {
            response.sendRedirect("RdvServlet?action=list&error=Aucun rendez-vous sélectionné");
            return;
        }
        
        String statut = "confirmer".equals(action) ? "confirmé" : "annulé";
        int count = 0;
        
        for (String id : ids) {
            if (rdvDAO.updateStatut(id, statut)) {
                count++;
            }
        }
        
        String message = count + " rendez-vous " + ("confirmer".equals(action) ? "confirmés" : "annulés");
        response.sendRedirect("RdvServlet?action=list&message=" + message);
    }
}