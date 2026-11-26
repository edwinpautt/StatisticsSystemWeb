
package dao;

import config.ConexionBD;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import model.Programa;

public class ProgramaDAO {

    // ==========================================
    // LISTAR TODOS LOS PROGRAMAS
    // ==========================================
    public List<Programa> listar() {

        List<Programa> lista = new ArrayList<>();

        String sql = "SELECT id, nombre, descripcion, estado "
                   + "FROM programas ORDER BY nombre";

        try (Connection cn = ConexionBD.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Programa p = new Programa();

                p.setId(rs.getInt("id"));
                p.setNombre(rs.getString("nombre"));
                p.setDescripcion(rs.getString("descripcion"));
                p.setEstado(rs.getString("estado"));

                lista.add(p);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return lista;
    }

    // ==========================================
    // LISTAR SOLAMENTE PROGRAMAS ACTIVOS
    // ==========================================
    public List<Programa> listarActivos() {

        List<Programa> lista = new ArrayList<>();

        String sql = "SELECT id, nombre, descripcion, estado "
                   + "FROM programas "
                   + "WHERE estado = 'ACTIVO' "
                   + "ORDER BY nombre";

        try (Connection cn = ConexionBD.conectar();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Programa p = new Programa();

                p.setId(rs.getInt("id"));
                p.setNombre(rs.getString("nombre"));
                p.setDescripcion(rs.getString("descripcion"));
                p.setEstado(rs.getString("estado"));

                lista.add(p);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return lista;
    }

    // ==========================================
    // BUSCAR PROGRAMA POR ID
    // ==========================================
    public Programa buscarPorId(int id) {

        String sql = "SELECT id, nombre, descripcion, estado "
                   + "FROM programas WHERE id = ?";

        try (Connection cn = ConexionBD.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    Programa p = new Programa();

                    p.setId(rs.getInt("id"));
                    p.setNombre(rs.getString("nombre"));
                    p.setDescripcion(rs.getString("descripcion"));
                    p.setEstado(rs.getString("estado"));

                    return p;
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return null;
    }

    // ==========================================
    // INSERTAR PROGRAMA
    // ==========================================
    public boolean insertar(Programa p) throws SQLException {

        String sql = "INSERT INTO programas "
                   + "(nombre, descripcion, estado) "
                   + "VALUES (?, ?, ?)";

        try (Connection cn = ConexionBD.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setString(1, p.getNombre());
            ps.setString(2, p.getDescripcion());
            ps.setString(3, p.getEstado());

            return ps.executeUpdate() == 1;
        }
    }

    // ==========================================
    // ACTUALIZAR PROGRAMA
    // ==========================================
    public boolean actualizar(Programa p) throws SQLException {

        String sql = "UPDATE programas "
                   + "SET nombre = ?, descripcion = ?, estado = ? "
                   + "WHERE id = ?";

        try (Connection cn = ConexionBD.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setString(1, p.getNombre());
            ps.setString(2, p.getDescripcion());
            ps.setString(3, p.getEstado());
            ps.setInt(4, p.getId());

            return ps.executeUpdate() == 1;
        }
    }

    // ==========================================
    // CAMBIAR ESTADO DEL PROGRAMA
    // ==========================================
    public boolean cambiarEstado(int id, String estado)
            throws SQLException {

        String sql = "UPDATE programas SET estado = ? WHERE id = ?";

        try (Connection cn = ConexionBD.conectar();
             PreparedStatement ps = cn.prepareStatement(sql)) {

            ps.setString(1, estado);
            ps.setInt(2, id);

            return ps.executeUpdate() == 1;
        }
    }
}
