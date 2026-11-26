package servlets;

import dao.ProgramaDAO;
import model.Programa;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/ProgramasServlet")
public class ProgramasServlet extends HttpServlet {

    private ProgramaDAO dao;

    @Override
    public void init() { dao = new ProgramaDAO(); }

    private boolean esAdministrador(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return s != null && "ADMINISTRADOR".equalsIgnoreCase((String) s.getAttribute("rol"));
    }

    private void mensaje(HttpServletRequest req, HttpServletResponse resp, String texto)
            throws IOException {
        resp.sendRedirect(req.getContextPath() + "/ProgramasServlet?mensaje="
                + URLEncoder.encode(texto, StandardCharsets.UTF_8));
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!esAdministrador(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Acceso exclusivo para administradores.");
            return;
        }

        String accion = req.getParameter("accion");
        if ("editar".equals(accion)) {
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                Programa p = dao.buscarPorId(id);
                if (p == null) {
                    mensaje(req, resp, "No se encontró el programa académico.");
                    return;
                }
                req.setAttribute("programaEditar", p);
            } catch (NumberFormatException e) {
                mensaje(req, resp, "Identificador no válido.");
                return;
            }
        }

        List<Programa> programas = dao.listar();
        req.setAttribute("programas", programas);
        req.getRequestDispatcher("/programas.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!esAdministrador(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Acceso exclusivo para administradores.");
            return;
        }

        String accion = req.getParameter("accion");
        try {
            if ("crear".equals(accion) || "actualizar".equals(accion)) {
                String nombre = req.getParameter("nombre");
                String descripcion = req.getParameter("descripcion");
                String estado = req.getParameter("estado");

                if (nombre == null || nombre.trim().isEmpty() || nombre.trim().length() > 150) {
                    mensaje(req, resp, "El nombre es obligatorio y debe tener máximo 150 caracteres.");
                    return;
                }
                if (descripcion != null && descripcion.length() > 255) {
                    mensaje(req, resp, "La descripción no puede superar 255 caracteres.");
                    return;
                }
                if (!"ACTIVO".equals(estado) && !"INACTIVO".equals(estado)) estado = "ACTIVO";

                Programa p = new Programa();
                p.setNombre(nombre.trim());
                p.setDescripcion(descripcion == null || descripcion.trim().isEmpty() ? null : descripcion.trim());
                p.setEstado(estado);

                boolean ok;
                if ("crear".equals(accion)) {
                    ok = dao.insertar(p);
                } else {
                    p.setId(Integer.parseInt(req.getParameter("id")));
                    ok = dao.actualizar(p);
                }
                mensaje(req, resp, ok
                        ? ("crear".equals(accion) ? "Programa académico registrado." : "Programa académico actualizado.")
                        : "No se realizaron cambios.");
                return;
            }

            if ("estado".equals(accion)) {
                int id = Integer.parseInt(req.getParameter("id"));
                String estado = req.getParameter("estado");
                if (!"ACTIVO".equals(estado) && !"INACTIVO".equals(estado)) {
                    mensaje(req, resp, "Estado no válido.");
                    return;
                }
                mensaje(req, resp, dao.cambiarEstado(id, estado)
                        ? "Estado actualizado correctamente." : "No fue posible actualizar el estado.");
                return;
            }
            mensaje(req, resp, "Acción no reconocida.");
        } catch (NumberFormatException e) {
            mensaje(req, resp, "Identificador no válido.");
        } catch (SQLException e) {
            if ("23000".equals(e.getSQLState())) {
                mensaje(req, resp, "Ya existe un programa con ese nombre.");
            } else {
                e.printStackTrace();
                mensaje(req, resp, "Error de base de datos al guardar el programa.");
            }
        }
    }
}
