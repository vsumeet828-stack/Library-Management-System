<%@ page import="java.sql.*" %>
<%@ page import="com.library.utils.DBConnection" %>
<%
    try {
        Connection conn = DBConnection.getConnection();
        Statement stmt = conn.createStatement();
        try {
            stmt.executeUpdate("ALTER TABLE users ADD COLUMN face_data TEXT");
            out.println("<h3>Successfully added 'face_data' column to users table!</h3>");
        } catch (Exception e) {
            out.println("<h3>Column might already exist or error occurred: " + e.getMessage() + "</h3>");
        }
        stmt.close();
        conn.close();
    } catch (Exception ex) {
        out.println("<h3>Connection Error: " + ex.getMessage() + "</h3>");
    }
%>
