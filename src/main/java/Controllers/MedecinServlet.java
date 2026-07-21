package Controllers;

import Models.MedecinBean;
import DAO.MedecinDAO;
import DAO.RdvDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.net.URLEncoder;
import java.time.LocalDate;
import java.util.List;

@WebServlet("/MedecinServlet")
public class MedecinServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private MedecinDAO medecinDAO;
    private RdvDAO rdvDAO;

    @Override
    public void init() throws ServletException {
        medecinDAO = new MedecinDAO();
        rdvDAO = new RdvDAO();
        System.out.println("=== MedecinServlet initialisé ===");
    }

    // ================= GET =================
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) action = "list";

        System.out.println("Action GET: " + action);

        switch (action) {
            case "list":
                list(request, response);
                break;

            case "top5":
                showTop5(request, response);
                break;

            case "search":
                search(request, response);
                break;
            
            case "searchAdvanced":
                searchAdvanced(request, response);
                break;

            case "filterBySpecialite":
                filterBySpecialite(request, response);
                break;

            case "view":
                view(request, response);
                break;

            case "update":
                showUpdateForm(request, response);
                break;

            case "delete":
                delete(request, response);
                break;

            case "create":
                showCreateForm(request, response);
                break;

            case "showHoraires":
                showHoraires(request, response);
                break;

            default:
                list(request, response);
        }
    }

    // ================= POST =================
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {

        String action = request.getParameter("action");
        System.out.println("Action POST: " + action);

        if ("create".equals(action)) {
            create(request, response);
        } else if ("update".equals(action)) {
            update(request, response);
        } else if ("searchAdvanced".equals(action)) {
            searchAdvanced(request, response);
        } else {
            response.sendRedirect("MedecinServlet?action=list");
        }
    }

    // ================= AFFICHER FORMULAIRE DE CREATION =================
    private void showCreateForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String nextId = medecinDAO.getNextId();
        request.setAttribute("nextId", nextId);
        request.getRequestDispatcher("/MedecinViews/createMedecin.jsp").forward(request, response);
    }

    // ================= LISTER TOUS LES MEDECINS =================
    private void list(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<MedecinBean> medecins = medecinDAO.getAll();
        List<String> specialites = medecinDAO.getSpecialites();
        
        System.out.println("Nombre de médecins dans la liste: " + (medecins != null ? medecins.size() : 0));
        
        request.setAttribute("medecins", medecins);
        request.setAttribute("specialites", specialites);
        request.setAttribute("totalMedecins", medecinDAO.count());

        request.getRequestDispatcher("/MedecinViews/listMedecin.jsp").forward(request, response);
    }

    // ================= TOP 5 MEDECINS LES PLUS CONSULTES =================
    private void showTop5(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<MedecinDAO.MedecinTop5> top5 = medecinDAO.getTop5Medecins();
        int totalConsultations = medecinDAO.getTotalConsultations();
        
        request.setAttribute("top5", top5);
        request.setAttribute("totalConsultations", totalConsultations);
        
        request.getRequestDispatcher("/MedecinViews/top5Medecins.jsp").forward(request, response);
    }

    // ================= RECHERCHE SIMPLE =================
    private void search(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        if (keyword == null) keyword = "";

        List<MedecinBean> medecins = medecinDAO.search(keyword);
        
        request.setAttribute("medecins", medecins);
        request.setAttribute("specialites", medecinDAO.getSpecialites());
        request.setAttribute("totalMedecins", medecins.size());
        request.setAttribute("searchKeyword", keyword);

        request.getRequestDispatcher("/MedecinViews/listMedecin.jsp").forward(request, response);
    }
    
    // ================= RECHERCHE AVANCEE =================
    private void searchAdvanced(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String nom = request.getParameter("searchNom");
        String specialite = request.getParameter("searchSpecialite");
        
        System.out.println("=== Recherche avancée ===");
        System.out.println("Nom: " + nom);
        System.out.println("Spécialité: " + specialite);
        
        List<MedecinBean> medecins;
        
        // Si les deux champs sont vides, afficher tous les médecins
        if ((nom == null || nom.trim().isEmpty()) && (specialite == null || specialite.trim().isEmpty() || "all".equals(specialite))) {
            medecins = medecinDAO.getAll();
            request.setAttribute("message", "Affichage de tous les médecins");
        } 
        // Recherche par les deux critères
        else if (nom != null && !nom.trim().isEmpty() && specialite != null && !specialite.trim().isEmpty() && !"all".equals(specialite)) {
            medecins = medecinDAO.searchByNomAndSpecialite(nom, specialite);
            request.setAttribute("message", "Résultats pour: Nom='" + nom + "' et Spécialité='" + specialite + "'");
        }
        // Recherche uniquement par nom
        else if (nom != null && !nom.trim().isEmpty()) {
            medecins = medecinDAO.searchByNom(nom);
            request.setAttribute("message", "Résultats pour: Nom='" + nom + "'");
        }
        // Recherche uniquement par spécialité
        else {
            medecins = medecinDAO.searchBySpecialite(specialite);
            request.setAttribute("message", "Résultats pour: Spécialité='" + specialite + "'");
        }
        
        List<String> specialites = medecinDAO.getSpecialites();
        
        request.setAttribute("medecins", medecins);
        request.setAttribute("specialites", specialites);
        request.setAttribute("totalMedecins", medecins.size());
        request.setAttribute("searchNom", nom);
        request.setAttribute("searchSpecialite", specialite);
        
        request.getRequestDispatcher("/MedecinViews/listMedecin.jsp").forward(request, response);
    }

    // ================= FILTRER PAR SPECIALITE =================
    private void filterBySpecialite(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String spec = request.getParameter("specialite");

        List<MedecinBean> medecins = (spec == null || spec.isEmpty())
                ? medecinDAO.getAll()
                : medecinDAO.getBySpecialite(spec);

        request.setAttribute("medecins", medecins);
        request.setAttribute("selectedSpecialite", spec);
        request.setAttribute("specialites", medecinDAO.getSpecialites());
        request.setAttribute("totalMedecins", medecins.size());

        request.getRequestDispatcher("/MedecinViews/listMedecin.jsp").forward(request, response);
    }

    // ================= VOIR UN MEDECIN =================
    private void view(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");

        if (id == null || id.isEmpty()) {
            response.sendRedirect("MedecinServlet?action=list&error=ID manquant");
            return;
        }

        MedecinBean medecin = medecinDAO.getById(id);
        if (medecin == null) {
            response.sendRedirect("MedecinServlet?action=list&error=Médecin non trouvé");
            return;
        }

        request.setAttribute("medecin", medecin);
        request.getRequestDispatcher("/MedecinViews/viewMedecin.jsp").forward(request, response);
    }

    // ================= AFFICHER FORMULAIRE DE MODIFICATION =================
    private void showUpdateForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");
        
        System.out.println("=== showUpdateForm ===");
        System.out.println("ID reçu: " + id);
        
        if (id == null || id.isEmpty()) {
            System.out.println("ID manquant, redirection vers liste");
            response.sendRedirect("MedecinServlet?action=list&error=ID manquant");
            return;
        }

        MedecinBean medecin = medecinDAO.getById(id);
        if (medecin == null) {
            System.out.println("Médecin non trouvé pour ID: " + id);
            response.sendRedirect("MedecinServlet?action=list&error=Médecin non trouvé");
            return;
        }

        System.out.println("Médecin trouvé: " + medecin.getNommed());
        request.setAttribute("medecin", medecin);
        
        // Récupérer l'erreur éventuelle
        String error = request.getParameter("error");
        if (error != null && !error.isEmpty()) {
            request.setAttribute("error", error);
        }
        
        request.getRequestDispatcher("/MedecinViews/updateMedecin.jsp").forward(request, response);
    }

    // ================= CREER UN MEDECIN =================
    private void create(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        try {
            String nommed = request.getParameter("nommed");
            String specialite = request.getParameter("specialite");
            String tauxStr = request.getParameter("taux_horaire");
            String lieu = request.getParameter("lieu");

            System.out.println("=== CREATE MEDECIN ===");
            System.out.println("Nom: " + nommed);
            System.out.println("Spécialité: " + specialite);
            System.out.println("Taux: " + tauxStr);
            System.out.println("Lieu: " + lieu);

            // Validation
            if (nommed == null || nommed.trim().isEmpty()) {
                response.sendRedirect("MedecinServlet?action=create&error=Nom requis");
                return;
            }
            if (nommed.trim().length() < 3) {
                response.sendRedirect("MedecinServlet?action=create&error=Le nom doit contenir au moins 3 caractères");
                return;
            }
            if (specialite == null || specialite.trim().isEmpty()) {
                response.sendRedirect("MedecinServlet?action=create&error=Spécialité requise");
                return;
            }
            if (tauxStr == null || tauxStr.trim().isEmpty()) {
                response.sendRedirect("MedecinServlet?action=create&error=Taux horaire requis");
                return;
            }
            if (lieu == null || lieu.trim().isEmpty()) {
                response.sendRedirect("MedecinServlet?action=create&error=Lieu requis");
                return;
            }

            int taux = 0;
            try {
                taux = Integer.parseInt(tauxStr);
                if (taux <= 0) {
                    response.sendRedirect("MedecinServlet?action=create&error=Le taux horaire doit être supérieur à 0");
                    return;
                }
            } catch (NumberFormatException e) {
                response.sendRedirect("MedecinServlet?action=create&error=Taux horaire invalide");
                return;
            }

            MedecinBean m = new MedecinBean();
            m.setNommed(nommed);
            m.setSpecialite(specialite);
            m.setTaux_horaire(taux);
            m.setLieu(lieu);

            if (medecinDAO.create(m)) {
                response.sendRedirect("MedecinServlet?action=list&message=Médecin ajouté avec succès");
            } else {
                response.sendRedirect("MedecinServlet?action=create&error=Erreur lors de l'ajout");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("MedecinServlet?action=create&error=" + URLEncoder.encode(e.getMessage(), "UTF-8"));
        }
    }

    // ================= MODIFIER UN MEDECIN =================
    private void update(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {

        try {
            String idmed = request.getParameter("idmed");
            String nommed = request.getParameter("nommed");
            String specialite = request.getParameter("specialite");
            String tauxStr = request.getParameter("taux_horaire");
            String lieu = request.getParameter("lieu");

            System.out.println("=== UPDATE MEDECIN ===");
            System.out.println("ID: " + idmed);
            System.out.println("Nom: " + nommed);
            System.out.println("Spécialité: " + specialite);
            System.out.println("Taux: " + tauxStr);
            System.out.println("Lieu: " + lieu);

            // Validation
            if (idmed == null || idmed.trim().isEmpty()) {
                response.sendRedirect("MedecinServlet?action=list&error=ID manquant");
                return;
            }
            if (nommed == null || nommed.trim().isEmpty()) {
                response.sendRedirect("MedecinServlet?action=update&id=" + idmed + "&error=Le nom est requis");
                return;
            }
            if (nommed.trim().length() < 3) {
                response.sendRedirect("MedecinServlet?action=update&id=" + idmed + "&error=Le nom doit contenir au moins 3 caractères");
                return;
            }
            if (specialite == null || specialite.trim().isEmpty()) {
                response.sendRedirect("MedecinServlet?action=update&id=" + idmed + "&error=La spécialité est requise");
                return;
            }
            if (tauxStr == null || tauxStr.trim().isEmpty()) {
                response.sendRedirect("MedecinServlet?action=update&id=" + idmed + "&error=Le taux horaire est requis");
                return;
            }
            if (lieu == null || lieu.trim().isEmpty()) {
                response.sendRedirect("MedecinServlet?action=update&id=" + idmed + "&error=Le lieu est requis");
                return;
            }

            int taux = 0;
            try {
                taux = Integer.parseInt(tauxStr);
                if (taux <= 0) {
                    response.sendRedirect("MedecinServlet?action=update&id=" + idmed + "&error=Le taux horaire doit être supérieur à 0");
                    return;
                }
            } catch (NumberFormatException e) {
                response.sendRedirect("MedecinServlet?action=update&id=" + idmed + "&error=Taux horaire invalide");
                return;
            }

            MedecinBean m = new MedecinBean();
            m.setIdmed(idmed);
            m.setNommed(nommed);
            m.setSpecialite(specialite);
            m.setTaux_horaire(taux);
            m.setLieu(lieu);

            if (medecinDAO.update(m)) {
                response.sendRedirect("MedecinServlet?action=list&message=Médecin modifié avec succès");
            } else {
                response.sendRedirect("MedecinServlet?action=update&id=" + idmed + "&error=Erreur lors de la modification");
            }

        } catch (Exception e) {
            e.printStackTrace();
            String idmed = request.getParameter("idmed");
            response.sendRedirect("MedecinServlet?action=update&id=" + idmed + "&error=" + URLEncoder.encode(e.getMessage(), "UTF-8"));
        }
    }

    // ================= SUPPRIMER UN MEDECIN =================
    private void delete(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String id = request.getParameter("id");

        System.out.println("=== DELETE MEDECIN ===");
        System.out.println("ID: " + id);

        if (id == null || id.isEmpty()) {
            response.sendRedirect("MedecinServlet?action=list&error=ID manquant");
            return;
        }

        if (medecinDAO.delete(id)) {
            response.sendRedirect("MedecinServlet?action=list&message=Médecin supprimé avec succès");
        } else {
            response.sendRedirect("MedecinServlet?action=list&error=Impossible de supprimer (le médecin a des rendez-vous)");
        }
    }

    // ================= HORAIRES DISPONIBLES D'UN MEDECIN =================
    private void showHoraires(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idmed = request.getParameter("idmed");
        String dateStr = request.getParameter("date");

        System.out.println("=== showHoraires ===");
        System.out.println("ID Médecin: " + idmed);
        System.out.println("Date reçue: " + dateStr);

        if (idmed == null || idmed.trim().isEmpty()) {
            response.sendRedirect("MedecinServlet?action=list&error=ID médecin manquant");
            return;
        }

        MedecinBean medecin = medecinDAO.getById(idmed);
        if (medecin == null) {
            response.sendRedirect("MedecinServlet?action=list&error=Médecin non trouvé");
            return;
        }

        LocalDate date;
        if (dateStr != null && !dateStr.isEmpty()) {
            date = LocalDate.parse(dateStr);
        } else {
            date = LocalDate.now();
        }

        List<String> horairesDisponibles = rdvDAO.getHorairesDisponibles(idmed, date);
        List<String> horairesIndisponibles = rdvDAO.getHorairesIndisponibles(idmed, date);

        System.out.println("Horaires disponibles: " + horairesDisponibles.size());
        System.out.println("Horaires indisponibles: " + horairesIndisponibles.size());

        request.setAttribute("medecin", medecin);
        request.setAttribute("horairesDisponibles", horairesDisponibles);
        request.setAttribute("horairesIndisponibles", horairesIndisponibles);
        request.setAttribute("dateSelectionnee", date.toString());
        request.setAttribute("totalDisponibles", horairesDisponibles.size());

        request.getRequestDispatcher("/MedecinViews/horairesDisponibles.jsp").forward(request, response);
    }
}