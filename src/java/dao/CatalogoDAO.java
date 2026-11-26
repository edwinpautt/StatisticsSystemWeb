package dao;

import config.ConexionBD;
import java.sql.*;
import java.util.*;

/** DAO común para catálogos administrativos. Solo usa tablas y columnas permitidas. */
public class CatalogoDAO {
    private static final Map<String,String> TABLAS = Map.of(
        "asignaturas", "asignaturas",
        "docentes", "docentes",
        "areas", "areas",
        "horarios", "horarios"
    );

    private String tabla(String modulo) {
        String t = TABLAS.get(modulo);
        if (t == null) throw new IllegalArgumentException("Módulo no válido");
        return t;
    }

    public List<Map<String,Object>> listar(String modulo) throws SQLException {
        String t = tabla(modulo);
        String sql = "SELECT * FROM " + t + " ORDER BY id DESC";
        List<Map<String,Object>> filas = new ArrayList<>();
        try (Connection c=ConexionBD.conectar(); PreparedStatement p=c.prepareStatement(sql);
             ResultSet r=p.executeQuery()) {
            ResultSetMetaData md=r.getMetaData();
            while(r.next()) {
                Map<String,Object> m=new LinkedHashMap<>();
                for(int i=1;i<=md.getColumnCount();i++) m.put(md.getColumnLabel(i),r.getObject(i));
                filas.add(m);
            }
        }
        return filas;
    }


    /** Lista únicamente los elementos activos de un catálogo. */
    public List<Map<String,Object>> listarActivos(String modulo) throws SQLException {
        String t = tabla(modulo);
        String sql = "SELECT * FROM " + t + " WHERE estado='ACTIVO' ORDER BY nombre";
        List<Map<String,Object>> filas = new ArrayList<>();
        try (Connection c = ConexionBD.conectar()) {
            if (c == null) throw new SQLException("No hay conexión con la base de datos.");
            try (PreparedStatement p = c.prepareStatement(sql);
                 ResultSet r = p.executeQuery()) {
                ResultSetMetaData md = r.getMetaData();
                while (r.next()) {
                    Map<String,Object> m = new LinkedHashMap<>();
                    for (int i=1; i<=md.getColumnCount(); i++) {
                        m.put(md.getColumnLabel(i), r.getObject(i));
                    }
                    filas.add(m);
                }
            }
        }
        return filas;
    }

    public void guardar(String modulo, int id, Map<String,String> v) throws SQLException {
        String t=tabla(modulo);
        String nombre=v.getOrDefault("nombre","").trim();
        if(nombre.isEmpty()) throw new IllegalArgumentException("El nombre es obligatorio.");
        if ("docentes".equals(modulo)) {
            if(id==0) exec("INSERT INTO docentes(nombre) VALUES(?)", nombre);
            else exec("UPDATE docentes SET nombre=? WHERE id=?", nombre, id);
        } else if ("areas".equals(modulo)) {
            String desc=v.getOrDefault("descripcion","");
            if(id==0) exec("INSERT INTO areas(nombre,descripcion) VALUES(?,?)",nombre,desc);
            else exec("UPDATE areas SET nombre=?,descripcion=? WHERE id=?",nombre,desc,id);
        } else if ("asignaturas".equals(modulo)) {
            int programa=Integer.parseInt(v.getOrDefault("programa_id","0"));
            if(id==0) exec("INSERT INTO asignaturas(nombre,programa_id,descripcion) VALUES(?,?,?)",nombre,programa,v.getOrDefault("descripcion",""));
            else exec("UPDATE asignaturas SET nombre=?,programa_id=?,descripcion=? WHERE id=?",nombre,programa,v.getOrDefault("descripcion",""),id);
        } else {
            String ini=v.getOrDefault("hora_inicio","").trim(), fin=v.getOrDefault("hora_fin","").trim();
            if(ini.isEmpty()||fin.isEmpty()) throw new IllegalArgumentException("Debes indicar la hora inicial y final.");
            if(id==0) exec("INSERT INTO horarios(nombre,hora_inicio,hora_fin) VALUES(?,?,?)",nombre,ini,fin);
            else exec("UPDATE horarios SET nombre=?,hora_inicio=?,hora_fin=? WHERE id=?",nombre,ini,fin,id);
        }
    }

    public void cambiarEstado(String modulo,int id,String estado) throws SQLException {
        if(!"ACTIVO".equals(estado)&&!"INACTIVO".equals(estado)) throw new IllegalArgumentException("Estado no válido");
        exec("UPDATE "+tabla(modulo)+" SET estado=? WHERE id=?",estado,id);
    }

    private void exec(String sql,Object...args) throws SQLException {
        try(Connection c=ConexionBD.conectar(); PreparedStatement p=c.prepareStatement(sql)) {
            for(int i=0;i<args.length;i++) p.setObject(i+1,args[i]);
            p.executeUpdate();
        }
    }
}
