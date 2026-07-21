package Controllers;

import Models.PatientBean;
import DAO.PatientDAO;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/PatientServlet")
public class PatientServlet extends HttpServlet {
    
    private static final long serialVersionUID = 1L;
    private PatientDAO patientDAO;
    
    @Override
    public void init() throws ServletException {
        patientDAO = new PatientDAO();
        System.out.println("PatientServlet initialisé");
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        if (action == null) action = "list";
        
        switch (action) {
            case "list":
                listPatients(request, response);
                break;
            case "create":
                showCreateForm(request, response);
                break;
            case "update":
                showUpdateForm(request, response);
                break;
            case "delete":
                deletePatient(request, response);
                break;
            case "view":
                viewPatient(request, response);
                break;
            case "search":
                searchPatients(request, response);
                break;
            default:
                listPatients(request, response);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        if (action == null) action = "create";
        
        switch (action) {
            case "create":
                createPatient(request, response);
                break;
            case "update":
                updatePatient(request, response);
                break;
            default:
                listPatients(request, response);
        }
    }
    
    /**
     * Calcule l'âge à partir de la date de naissance
     */
    private int calculerAge(Date dateNaissance) {
        if (dateNaissance == null) return 0;
        
        Calendar today = Calendar.getInstance();
        Calendar birth = Calendar.getInstance();
        birth.setTime(dateNaissance);
        
        int age = today.get(Calendar.YEAR) - birth.get(Calendar.YEAR);
        
        // Vérifier si l'anniversaire est déjà passé cette année
        if (today.get(Calendar.MONTH) < birth.get(Calendar.MONTH) ||
            (today.get(Calendar.MONTH) == birth.get(Calendar.MONTH) &&
             today.get(Calendar.DAY_OF_MONTH) < birth.get(Calendar.DAY_OF_MONTH))) {
            age--;
        }
        
        return age;
    }
    
    private void showCreateForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String nextId = patientDAO.getNextId();
        request.setAttribute("nextId", nextId);
        request.getRequestDispatcher("/PatientViews/createPatient.jsp").forward(request, response);
    }
    
    private void listPatients(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        List<PatientBean> patients = patientDAO.getAll();
        request.setAttribute("patients", patients);
        request.setAttribute("totalPatients", patientDAO.count());
        request.getRequestDispatcher("/PatientViews/listPatient.jsp").forward(request, response);
    }
    
    private void viewPatient(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String id = request.getParameter("id");
        PatientBean patient = patientDAO.getById(id);
        request.setAttribute("patient", patient);
        request.getRequestDispatcher("/PatientViews/viewPatient.jsp").forward(request, response);
    }
    
    private void showUpdateForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String id = request.getParameter("id");
        PatientBean patient = patientDAO.getById(id);
        request.setAttribute("patient", patient);
        request.getRequestDispatcher("/PatientViews/updatePatient.jsp").forward(request, response);
    }
    
    private void createPatient(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String nom = request.getParameter("nom_pat");
        String dateStr = request.getParameter("datenais");
        String email = request.getParameter("email");
        
        // Validation des champs
        if (nom == null || nom.trim().length() < 3) {
            response.sendRedirect(request.getContextPath() + "/PatientServlet?action=create&error=Le nom doit contenir au moins 3 caractères");
            return;
        }
        
        if (email == null || !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            response.sendRedirect(request.getContextPath() + "/PatientServlet?action=create&error=Email invalide");
            return;
        }
        
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            Date date = sdf.parse(dateStr);
            
            // Vérifier que la date est valide
            if (date.after(new Date())) {
                response.sendRedirect(request.getContextPath() + "/PatientServlet?action=create&error=La date de naissance ne peut pas être dans le futur");
                return;
            }
            
            // Calculer l'âge
            int age = calculerAge(date);
            
            if (age < 0 || age > 120) {
                response.sendRedirect(request.getContextPath() + "/PatientServlet?action=create&error=Âge invalide (0-120 ans)");
                return;
            }
            
            PatientBean patient = new PatientBean();
            patient.setNom_pat(nom);
            patient.setDatenais(date);
            patient.setEmail(email);
            patient.setAge(age);  // Ajout de l'âge
            
            if (patientDAO.create(patient)) {
                response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list&success=1&message=Patient ajouté avec succès");
            } else {
                response.sendRedirect(request.getContextPath() + "/PatientServlet?action=create&error=Erreur lors de l'ajout du patient");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/PatientServlet?action=create&error=" + java.net.URLEncoder.encode(e.getMessage(), "UTF-8"));
        }
    }
    
    private void updatePatient(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String id = request.getParameter("idpat");
        String nom = request.getParameter("nom_pat");
        String dateStr = request.getParameter("datenais");
        String email = request.getParameter("email");
        
        // Validation des champs
        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list&error=ID patient invalide");
            return;
        }
        
        if (nom == null || nom.trim().length() < 3) {
            response.sendRedirect(request.getContextPath() + "/PatientViews/updatePatient.jsp?id=" + id + "&error=Le nom doit contenir au moins 3 caractères");
            return;
        }
        
        if (email == null || !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            response.sendRedirect(request.getContextPath() + "/PatientViews/updatePatient.jsp?id=" + id + "&error=Email invalide");
            return;
        }
        
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            Date date = sdf.parse(dateStr);
            
            // Vérifier que la date est valide
            if (date.after(new Date())) {
                response.sendRedirect(request.getContextPath() + "/PatientViews/updatePatient.jsp?id=" + id + "&error=La date de naissance ne peut pas être dans le futur");
                return;
            }
            
            // Calculer l'âge à partir de la nouvelle date
            int age = calculerAge(date);
            
            if (age < 0 || age > 120) {
                response.sendRedirect(request.getContextPath() + "/PatientViews/updatePatient.jsp?id=" + id + "&error=Âge invalide (0-120 ans)");
                return;
            }
            
            // Vérifier si le patient existe
            PatientBean existingPatient = patientDAO.getById(id);
            if (existingPatient == null) {
                response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list&error=Patient non trouvé");
                return;
            }
            
            PatientBean patient = new PatientBean();
            patient.setIdpat(id);
            patient.setNom_pat(nom);
            patient.setDatenais(date);
            patient.setEmail(email);
            patient.setAge(age);  // IMPORTANT: Mettre à jour l'âge
            
            System.out.println("Mise à jour patient - ID: " + id + ", Nom: " + nom + ", Email: " + email + ", Age: " + age);
            
            if (patientDAO.update(patient)) {
                response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list&success=1&message=Patient modifié avec succès");
            } else {
                response.sendRedirect(request.getContextPath() + "/PatientViews/updatePatient.jsp?id=" + id + "&error=Erreur lors de la modification du patient");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/PatientViews/updatePatient.jsp?id=" + id + "&error=" + java.net.URLEncoder.encode(e.getMessage(), "UTF-8"));
        }
    }
    
    private void deletePatient(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String id = request.getParameter("id");
        
        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list&error=ID patient invalide");
            return;
        }
        
        if (patientDAO.delete(id)) {
            response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list&success=1&message=Patient supprimé avec succès");
        } else {
            response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list&error=Erreur lors de la suppression du patient");
        }
    }
    
    private void searchPatients(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String searchTerm = request.getParameter("searchTerm");
        if (searchTerm == null || searchTerm.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list");
            return;
        }
        
        List<PatientBean> patients = patientDAO.searchByNom(searchTerm);
        request.setAttribute("patients", patients);
        request.setAttribute("searchTerm", searchTerm);
        request.setAttribute("totalPatients", patients.size());
        request.getRequestDispatcher("/PatientViews/listPatient.jsp").forward(request, response);
    }
}