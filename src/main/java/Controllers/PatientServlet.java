package Controllers;

import Models.PatientBean;
import DAO.PatientDAO;
import java.io.IOException;
import java.text.SimpleDateFormat;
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
        
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            Date date = sdf.parse(dateStr);
            
            PatientBean patient = new PatientBean();
            patient.setNom_pat(nom);
            patient.setDatenais(date);
            patient.setEmail(email);
            
            if (patientDAO.create(patient)) {
                response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list&message=Patient ajouté avec succès");
            } else {
                response.sendRedirect(request.getContextPath() + "/PatientServlet?action=create&error=Erreur lors de l'ajout");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/PatientServlet?action=create&error=" + e.getMessage());
        }
    }
    
    private void updatePatient(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String id = request.getParameter("idpat");
        String nom = request.getParameter("nom_pat");
        String dateStr = request.getParameter("datenais");
        String email = request.getParameter("email");
        
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            Date date = sdf.parse(dateStr);
            
            PatientBean patient = new PatientBean();
            patient.setIdpat(id);
            patient.setNom_pat(nom);
            patient.setDatenais(date);
            patient.setEmail(email);
            
            if (patientDAO.update(patient)) {
                response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list&message=Patient modifié avec succès");
            } else {
                response.sendRedirect(request.getContextPath() + "/PatientViews/updatePatient.jsp?id=" + id + "&error=Erreur lors de la modification");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/PatientViews/updatePatient.jsp?id=" + id + "&error=" + e.getMessage());
        }
    }
    
    private void deletePatient(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String id = request.getParameter("id");
        if (patientDAO.delete(id)) {
            response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list&message=Patient supprimé avec succès");
        } else {
            response.sendRedirect(request.getContextPath() + "/PatientServlet?action=list&error=Erreur lors de la suppression");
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