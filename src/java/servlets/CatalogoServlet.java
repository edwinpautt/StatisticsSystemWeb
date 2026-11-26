package servlets;

import dao.CatalogoDAO;
import dao.ProgramaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.*;

@WebServlet("/CatalogoServlet")
public class CatalogoServlet extends HttpServlet {
    private CatalogoDAO dao;
    private static final Set<String> MODULOS=Set.of("asignaturas","docentes","areas","horarios");
    @Override public void init(){ dao=new CatalogoDAO(); }

    private boolean admin(HttpServletRequest q){
        HttpSession s=q.getSession(false);
        return s!=null && "ADMINISTRADOR".equalsIgnoreCase(String.valueOf(s.getAttribute("rol")));
    }
    private String modulo(HttpServletRequest q){
        String m=q.getParameter("modulo");
        return MODULOS.contains(m)?m:"asignaturas";
    }
    @Override protected void doGet(HttpServletRequest q,HttpServletResponse r)throws ServletException,IOException{
        if(!admin(q)){r.sendError(403,"Acceso exclusivo de administrador.");return;}
        String m=modulo(q);
        try{
            q.setAttribute("modulo",m);
            q.setAttribute("filas",dao.listar(m));
            q.setAttribute("programas",new ProgramaDAO().listarActivos());
            q.getRequestDispatcher("/catalogo.jsp").forward(q,r);
        }catch(SQLException e){throw new ServletException("No fue posible consultar el catálogo.",e);}
    }
    @Override protected void doPost(HttpServletRequest q,HttpServletResponse r)throws ServletException,IOException{
        q.setCharacterEncoding("UTF-8");
        if(!admin(q)){r.sendError(403);return;}
        String m=modulo(q), accion=q.getParameter("accion");
        try{
            if("estado".equals(accion)){
                dao.cambiarEstado(m,Integer.parseInt(q.getParameter("id")),q.getParameter("estado"));
            }else{
                int id=q.getParameter("id")==null||q.getParameter("id").isBlank()?0:Integer.parseInt(q.getParameter("id"));
                Map<String,String> v=new HashMap<>();
                for(String k:List.of("nombre","descripcion","programa_id","hora_inicio","hora_fin")) v.put(k,Optional.ofNullable(q.getParameter(k)).orElse(""));
                dao.guardar(m,id,v);
            }
            r.sendRedirect(q.getContextPath()+"/CatalogoServlet?modulo="+m+"&ok=1");
        }catch(IllegalArgumentException e){
            r.sendRedirect(q.getContextPath()+"/CatalogoServlet?modulo="+m+"&error="+java.net.URLEncoder.encode(e.getMessage(),java.nio.charset.StandardCharsets.UTF_8));
        }catch(SQLException e){throw new ServletException("No fue posible guardar la información. Verifica que no exista un registro duplicado.",e);}
    }
}
