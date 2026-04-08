package com.library.controller.admin;

import com.library.dao.AcquisitionRequestDAO;
import com.library.model.AcquisitionRequest;
import com.library.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/acquisition-requests")
public class AdminAcquisitionRequestsServlet extends HttpServlet {

    private AcquisitionRequestDAO dao;

    @Override
    public void init() {
        dao = new AcquisitionRequestDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedInUser") : null;
        if (user == null || (user.getRole() != User.Role.ADMIN && user.getRole() != User.Role.SUPER_ADMIN)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        List<AcquisitionRequest> requests = dao.getAllRequests();
        req.setAttribute("acquisitionRequests", requests);
        req.getRequestDispatcher("/WEB-INF/views/admin/acquisition-requests.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedInUser") : null;
        if (user == null || (user.getRole() != User.Role.ADMIN && user.getRole() != User.Role.SUPER_ADMIN)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");
        String idParam = req.getParameter("id");

        if (idParam != null && !idParam.isEmpty()) {
            int id = Integer.parseInt(idParam);
            boolean success = false;
            if ("approve".equals(action)) {
                success = dao.updateStatus(id, "APPROVED");
                if (success) session.setAttribute("toastSuccess", "Acquisition request approved.");
            } else if ("reject".equals(action)) {
                success = dao.updateStatus(id, "REJECTED");
                if (success) session.setAttribute("toastSuccess", "Acquisition request rejected.");
            } else if ("delete".equals(action)) {
                success = dao.delete(id);
                if (success) session.setAttribute("toastSuccess", "Acquisition request deleted.");
            }
            
            if (!success) {
                session.setAttribute("toastError", "Failed to update request status.");
            }
        }
        
        resp.sendRedirect(req.getContextPath() + "/admin/acquisition-requests");
    }
}
