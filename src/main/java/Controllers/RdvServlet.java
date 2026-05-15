package Controllers;

import Models.*;
import DAO.*;
import utils.EmailUtil;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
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
        out.println("<h1>🔧 Diagnostic - Création Rendez-vous</h1>");
        out.println("<a href='RdvServlet?action=list' style='display:inline-block;margin-bottom:20px;'>&larr; Retour</a>");
        
        try {
            // Test 1: Vérifier les médecins
            out.println("<div class='info'>");
            out.println("<h3>📋 Liste des médecins</h3>");
            List<MedecinBean> medecins = medecinDAO.getAll();
            if (medecins != null && !medecins.isEmpty()) {
                out.println("<table>");
                out.println("<tr><th>ID</th><th>Nom</th><th>Spécialité</th></tr>");
                for (MedecinBean m : medecins) {
                    out.println("<tr>");
                    out.println("<td>" + m.getIdmed() + "</td>");
                    out.println("<td>" + m.getNommed() + "</td>");
                    out.println("<td>" + m.getSpecialite() + "</td>");
                    out.println("</tr>");
                }
                out.println("</table>");
            } else {
                out.println("<p class='error'>❌ Aucun médecin trouvé !</p>");
            }
            out.println("</div>");
            
            // Test 2: Vérifier les patients
            out.println("<div class='info'>");
            out.println("<h3>📋 Liste des patients</h3>");
            List<PatientBean> patients = patientDAO.getAll();
            if (patients != null && !patients.isEmpty()) {
                out.println("<table>");
                out.println("<tr><th>ID</th><th>Nom</th><th>Email</th></tr>");
                for (PatientBean p : patients) {
                    out.println("<tr>");
                    out.println("<td>" + p.getIdpat() + "</td>");
                    out.println("<td>" + p.getNom_pat() + "</td>");
                    out.println("<td>" + (p.getEmail() != null ? p.getEmail() : "Non renseigné") + "</td>");
                    out.println("</tr>");
                }
                out.println("</table>");
            } else {
                out.println("<p class='error'>❌ Aucun patient trouvé !</p>");
            }
            out.println("</div>");
            
            // Test 3: Tester la création avec les premiers éléments
            if (medecins != null && !medecins.isEmpty() && patients != null && !patients.isEmpty()) {
                out.println("<div class='info'>");
                out.println("<h3>🧪 Test de création automatique</h3>");
                
                MedecinBean premierMedecin = medecins.get(0);
                PatientBean premierPatient = patients.get(0);
                LocalDate demain = LocalDate.now().plusDays(1);
                String heureTest = "10:00";
                
                out.println("<p><strong>Médecin test:</strong> " + premierMedecin.getIdmed() + " - " + premierMedecin.getNommed() + "</p>");
                out.println("<p><strong>Patient test:</strong> " + premierPatient.getIdpat() + " - " + premierPatient.getNom_pat() + "</p>");
                out.println("<p><strong>Date test:</strong> " + demain + "</p>");
                out.println("<p><strong>Heure test:</strong> " + heureTest + "</p>");
                
                // Vérifier disponibilité
                boolean disponible = rdvDAO.isHoraireDisponible(premierMedecin.getIdmed(), demain, heureTest);
                out.println("<p><strong>Disponibilité:</strong> " + (disponible ? "✅ Disponible" : "❌ Non disponible") + "</p>");
                
                if (disponible) {
                    RdvBean rdv = new RdvBean();
                    rdv.setIdmed(premierMedecin.getIdmed());
                    rdv.setIdpat(premierPatient.getIdpat());
                    rdv.setDate_rdv(Date.valueOf(demain));
                    rdv.setHeure(heureTest);
                    
                    boolean cree = rdvDAO.create(rdv);
                    if (cree) {
                        out.println("<p class='success'>✅ Rendez-vous créé avec succès ! ID: " + rdv.getIdrdv() + "</p>");
                    } else {
                        out.println("<p class='error'>❌ Échec de la création malgré la disponibilité</p>");
                    }
                } else {
                    out.println("<p class='error'>❌ L'horaire n'est pas disponible</p>");
                }
                out.println("</div>");
            }
            
            // Test 4: Afficher les rendez-vous existants
            out.println("<div class='info'>");
            out.println("<h3>📅 Rendez-vous existants</h3>");
            List<RdvBean> rdvs = rdvDAO.getAll();
            if (rdvs != null && !rdvs.isEmpty()) {
                out.println("<table>");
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
            out.println("<h3>❌ Erreur lors du diagnostic</h3>");
            out.println("<p>" + e.getMessage() + "</p>");
            out.println("<pre>");
            e.printStackTrace(out);
            out.println("</pre>");
            out.println("</div>");
        }
        
        out.println("</body></html>");
    }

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

    // ================= CRÉER UN RENDEZ-VOUS (CORRIGÉ) =================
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
            
            // Validation complète des champs
            if (idmed == null || idmed.trim().isEmpty()) {
                String errorMsg = "Veuillez sélectionner un médecin";
                System.err.println("❌ " + errorMsg);
                response.sendRedirect("RdvServlet?action=create&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
                return;
            }
            
            if (idpat == null || idpat.trim().isEmpty()) {
                String errorMsg = "Veuillez sélectionner un patient";
                System.err.println("❌ " + errorMsg);
                response.sendRedirect("RdvServlet?action=create&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
                return;
            }
            
            if (dateStr == null || dateStr.trim().isEmpty()) {
                String errorMsg = "Veuillez sélectionner une date";
                System.err.println("❌ " + errorMsg);
                response.sendRedirect("RdvServlet?action=create&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
                return;
            }
            
            if (heureStr == null || heureStr.trim().isEmpty()) {
                String errorMsg = "Veuillez sélectionner une heure";
                System.err.println("❌ " + errorMsg);
                response.sendRedirect("RdvServlet?action=create&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
                return;
            }
            
            // Vérifier si le médecin existe
            MedecinBean medecin = medecinDAO.getById(idmed);
            if (medecin == null) {
                String errorMsg = "Médecin non trouvé avec l'ID: " + idmed;
                System.err.println("❌ " + errorMsg);
                response.sendRedirect("RdvServlet?action=create&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
                return;
            }
            System.out.println("✅ Médecin trouvé: " + medecin.getNommed());
            
            // Vérifier si le patient existe
            PatientBean patient = patientDAO.getById(idpat);
            if (patient == null) {
                String errorMsg = "Patient non trouvé avec l'ID: " + idpat;
                System.err.println("❌ " + errorMsg);
                response.sendRedirect("RdvServlet?action=create&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
                return;
            }
            System.out.println("✅ Patient trouvé: " + patient.getNom_pat());
            
            // Convertir la date
            LocalDate localDate;
            try {
                localDate = LocalDate.parse(dateStr);
            } catch (Exception e) {
                String errorMsg = "Format de date invalide: " + dateStr;
                System.err.println("❌ " + errorMsg);
                response.sendRedirect("RdvServlet?action=create&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
                return;
            }
            Date sqlDate = Date.valueOf(localDate);
            System.out.println("✅ Date convertie: " + sqlDate);
            
            // Vérifier que la date n'est pas passée
            if (localDate.isBefore(LocalDate.now())) {
                String errorMsg = "Impossible de prendre un rendez-vous dans le passé (date: " + localDate + ")";
                System.err.println("❌ " + errorMsg);
                response.sendRedirect("RdvServlet?action=create&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
                return;
            }
            
            // Vérifier la disponibilité
            boolean disponible = rdvDAO.isHoraireDisponible(idmed, localDate, heureStr);
            System.out.println("Disponibilité: " + disponible);
            
            if (!disponible) {
                String errorMsg = "Cet horaire n'est pas disponible (déjà réservé)";
                System.err.println("❌ " + errorMsg);
                response.sendRedirect("RdvServlet?action=create&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
                return;
            }
            
            // Créer le rendez-vous
            RdvBean rdv = new RdvBean();
            rdv.setIdmed(idmed);
            rdv.setIdpat(idpat);
            rdv.setDate_rdv(sqlDate);
            rdv.setHeure(heureStr);
            rdv.setStatut("en attente");
            
            boolean success = rdvDAO.create(rdv);
            System.out.println("Résultat création: " + (success ? "SUCCÈS" : "ÉCHEC"));
            
            if (success) {
                response.sendRedirect("RdvServlet?action=list&message=Rendez-vous créé avec succès (en attente de confirmation)");
            } else {
                String errorMsg = "Erreur lors de la création. Vérifiez que l'horaire est disponible.";
                response.sendRedirect("RdvServlet?action=create&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
            }
        } catch (Exception e) {
            System.err.println("❌ Exception dans createRdv: " + e.getMessage());
            e.printStackTrace();
            String errorMsg = "Erreur: " + e.getMessage();
            response.sendRedirect("RdvServlet?action=create&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
        }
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
            
            if (idrdv == null || idrdv.trim().isEmpty()) {
                response.sendRedirect("RdvServlet?action=list&error=ID manquant");
                return;
            }
            
            LocalDate localDate = LocalDate.parse(dateStr);
            Date sqlDate = Date.valueOf(localDate);
            
            RdvBean rdv = new RdvBean();
            rdv.setIdrdv(idrdv);
            rdv.setIdmed(idmed);
            rdv.setIdpat(idpat);
            rdv.setDate_rdv(sqlDate);
            rdv.setHeure(heureStr);
            rdv.setStatut(statut);
            
            if (rdvDAO.update(rdv)) {
                response.sendRedirect("RdvServlet?action=list&message=Rendez-vous modifié");
            } else {
                response.sendRedirect("RdvServlet?action=update&id=" + idrdv + "&error=Erreur lors de la modification");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("RdvServlet?action=update&error=" + e.getMessage());
        }
    }

    private void listRdvs(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String message = request.getParameter("message");
        String error = request.getParameter("error");
        String filterStatus = request.getParameter("status");
        String searchMedecin = request.getParameter("medecin");
        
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
        if (filterStatus != null && !filterStatus.isEmpty()) {
            List<RdvBean> filtered = new ArrayList<>();
            for (RdvBean rdv : rdvs) {
                if (filterStatus.equals(rdv.getStatut())) {
                    filtered.add(rdv);
                }
            }
            rdvs = filtered;
        }
        
        // Filtrer par médecin
        if (searchMedecin != null && !searchMedecin.isEmpty()) {
            List<RdvBean> filtered = new ArrayList<>();
            for (RdvBean rdv : rdvs) {
                String nom = medecinNoms.get(rdv.getIdmed());
                if (nom != null && nom.toLowerCase().contains(searchMedecin.toLowerCase())) {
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

    private void showUpdateForm(HttpServletRequest request, HttpServletResponse response)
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
        request.setAttribute("medecins", medecinDAO.getAll());
        request.setAttribute("patients", patientDAO.getAll());
        
        request.getRequestDispatcher("/RdvViews/updateRdv.jsp").forward(request, response);
    }

    private void deleteRdv(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        
        String id = request.getParameter("id");
        
        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect("RdvServlet?action=list&error=ID manquant");
            return;
        }
        
        if (rdvDAO.delete(id)) {
            response.sendRedirect("RdvServlet?action=list&message=Rendez-vous supprimé");
        } else {
            response.sendRedirect("RdvServlet?action=list&error=Erreur suppression");
        }
    }

    // ================= CONFIRMER UN RENDEZ-VOUS (AVEC EMAIL) =================
    private void confirmRdv(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String id = request.getParameter("idrdv");
        
        if (id == null || id.isEmpty()) {
            response.sendRedirect("RdvServlet?action=list&error=ID du rendez-vous manquant");
            return;
        }
        
        RdvBean rdv = rdvDAO.getByIdWithDetails(id);
        if (rdv == null) {
            response.sendRedirect("RdvServlet?action=list&error=Rendez-vous non trouvé");
            return;
        }
        
        if (rdvDAO.updateStatut(id, "confirmé")) {
            String dateFormatee = rdv.getDate_rdv().toString() + " à " + rdv.getHeure();
            
            boolean emailEnvoye = false;
            if (rdv.getEmailPatient() != null && !rdv.getEmailPatient().isEmpty()) {
                emailEnvoye = EmailUtil.envoyerEmailConfirmation(
                    rdv.getEmailPatient(),
                    rdv.getNomPatient(),
                    rdv.getNomMedecin(),
                    dateFormatee,
                    id
                );
            }
            
            if (emailEnvoye) {
                response.sendRedirect("RdvServlet?action=list&message=Rendez-vous confirmé - Un email a été envoyé au patient");
            } else {
                response.sendRedirect("RdvServlet?action=list&message=Rendez-vous confirmé - Attention: L'email n'a pas pu être envoyé");
            }
        } else {
            response.sendRedirect("RdvServlet?action=list&error=Erreur lors de la confirmation");
        }
    }

    // ================= ANNULER UN RENDEZ-VOUS (AVEC EMAIL) =================
    private void cancelRdv(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String id = request.getParameter("idrdv");
        
        if (id == null || id.isEmpty()) {
            response.sendRedirect("RdvServlet?action=list&error=ID du rendez-vous manquant");
            return;
        }
        
        RdvBean rdv = rdvDAO.getByIdWithDetails(id);
        if (rdv == null) {
            response.sendRedirect("RdvServlet?action=list&error=Rendez-vous non trouvé");
            return;
        }
        
        if (rdvDAO.updateStatut(id, "annulé")) {
            String dateFormatee = rdv.getDate_rdv().toString() + " à " + rdv.getHeure();
            
            boolean emailEnvoye = false;
            if (rdv.getEmailPatient() != null && !rdv.getEmailPatient().isEmpty()) {
                emailEnvoye = EmailUtil.envoyerEmailAnnulation(
                    rdv.getEmailPatient(),
                    rdv.getNomPatient(),
                    rdv.getNomMedecin(),
                    dateFormatee,
                    id
                );
            }
            
            if (emailEnvoye) {
                response.sendRedirect("RdvServlet?action=list&message=Rendez-vous annulé - Un email a été envoyé au patient");
            } else {
                response.sendRedirect("RdvServlet?action=list&message=Rendez-vous annulé - Attention: L'email n'a pas pu être envoyé");
            }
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
        int emailCount = 0;
        
        for (String id : ids) {
            RdvBean rdv = rdvDAO.getByIdWithDetails(id);
            
            if (rdv != null && rdvDAO.updateStatut(id, statut)) {
                count++;
                
                String dateFormatee = rdv.getDate_rdv().toString() + " à " + rdv.getHeure();
                
                boolean emailEnvoye = false;
                if ("confirmer".equals(action)) {
                    emailEnvoye = EmailUtil.envoyerEmailConfirmation(
                        rdv.getEmailPatient(),
                        rdv.getNomPatient(),
                        rdv.getNomMedecin(),
                        dateFormatee,
                        id
                    );
                } else {
                    emailEnvoye = EmailUtil.envoyerEmailAnnulation(
                        rdv.getEmailPatient(),
                        rdv.getNomPatient(),
                        rdv.getNomMedecin(),
                        dateFormatee,
                        id
                    );
                }
                
                if (emailEnvoye) emailCount++;
            }
        }
        
        String message = count + " rendez-vous " + ("confirmer".equals(action) ? "confirmés" : "annulés");
        if (emailCount > 0) {
            message += " - " + emailCount + " email(s) envoyé(s)";
        }
        
        response.sendRedirect("RdvServlet?action=list&message=" + message);
    }
}