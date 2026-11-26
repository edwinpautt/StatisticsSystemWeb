
package dao;

import config.ConexionBD;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * DAO encargado de consultar las estadísticas
 * de uso de los laboratorios de simulación clínica.
 *
 * @author Edwin Pautt
 */
public class ReporteDAO {

    /**
     * Construye los filtros utilizados en los reportes.
     */
    private String construirFiltros(String programa, String area,
                                    String fechaInicial, String fechaFinal) {

        StringBuilder sql = new StringBuilder(" WHERE 1=1 ");

        if (programa != null && !programa.isEmpty()) {
            sql.append(" AND r.programa = ? ");
        }

        if (area != null && !area.isEmpty()) {
            sql.append(" AND r.area = ? ");
        }

        if (fechaInicial != null && !fechaInicial.isEmpty()) {
            sql.append(" AND r.fecha >= ? ");
        }

        if (fechaFinal != null && !fechaFinal.isEmpty()) {
            sql.append(" AND r.fecha <= ? ");
        }

        return sql.toString();
    }

    /**
     * Asigna los valores de los filtros a la consulta SQL.
     */
    private int asignarFiltros(PreparedStatement ps, String programa,
                               String area, String fechaInicial,
                               String fechaFinal) throws SQLException {

        int posicion = 1;

        if (programa != null && !programa.isEmpty()) {
            ps.setString(posicion++, programa);
        }

        if (area != null && !area.isEmpty()) {
            ps.setString(posicion++, area);
        }

        if (fechaInicial != null && !fechaInicial.isEmpty()) {
            ps.setDate(posicion++, java.sql.Date.valueOf(fechaInicial));
        }

        if (fechaFinal != null && !fechaFinal.isEmpty()) {
            ps.setDate(posicion++, java.sql.Date.valueOf(fechaFinal));
        }

        return posicion;
    }

    /**
     * Obtiene los indicadores generales del reporte.
     */
    public Map<String, Integer> obtenerIndicadores(
            String programa, String area,
            String fechaInicial, String fechaFinal) {

        Map<String, Integer> indicadores = new LinkedHashMap<>();

        String sql = "SELECT COUNT(*) AS total, "
                + "COUNT(DISTINCT r.area) AS areas, "
                + "COUNT(DISTINCT r.programa) AS programas, "
                + "COALESCE(SUM(r.cantidad_estudiantes),0) AS estudiantes, "
                + "COALESCE(SUM(a.capacidad_maxima),0) AS capacidad_acumulada "
                + "FROM registro_laboratorio r LEFT JOIN areas a ON UPPER(TRIM(a.nombre))=UPPER(TRIM(r.area)) "
                + construirFiltros(programa, area, fechaInicial, fechaFinal);

        try (Connection conexion = ConexionBD.conectar()) {

            if (conexion == null) {
                throw new SQLException("No se pudo conectar con MySQL.");
            }

            try (PreparedStatement ps = conexion.prepareStatement(sql)) {

                asignarFiltros(ps, programa, area, fechaInicial, fechaFinal);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {
                        indicadores.put("total", rs.getInt("total"));
                        indicadores.put("areas", rs.getInt("areas"));
                        indicadores.put("programas", rs.getInt("programas"));
                        indicadores.put("estudiantes", rs.getInt("estudiantes"));
                        indicadores.put("capacidadAcumulada", rs.getInt("capacidad_acumulada"));
                    }
                }
            }

        } catch (SQLException | IllegalArgumentException e) {
            e.printStackTrace();
            indicadores.put("total", 0);
            indicadores.put("areas", 0);
            indicadores.put("programas", 0);
            indicadores.put("estudiantes", 0);
            indicadores.put("capacidadAcumulada", 0);
        }

        return indicadores;
    }

    /**
     * Obtiene los registros agrupados por una categoría.
     * Las columnas se seleccionan únicamente desde el código interno.
     */
    public Map<String, Integer> obtenerAgrupacion(
            String columna, String programa, String area,
            String fechaInicial, String fechaFinal) {

        Map<String, Integer> resultados = new LinkedHashMap<>();

        // Solo se permiten las columnas definidas para los reportes.
        if (!"area".equals(columna)
                && !"programa".equals(columna)
                && !"asignatura".equals(columna)) {
            return resultados;
        }

        String sql = "SELECT " + columna + " AS categoria, "
                + "COUNT(*) AS cantidad "
                + "FROM registro_laboratorio r "
                + construirFiltros(programa, area, fechaInicial, fechaFinal)
                + " GROUP BY " + columna
                + " ORDER BY cantidad DESC";

        try (Connection conexion = ConexionBD.conectar()) {

            if (conexion == null) {
                throw new SQLException("No se pudo conectar con MySQL.");
            }

            try (PreparedStatement ps = conexion.prepareStatement(sql)) {

                asignarFiltros(ps, programa, area, fechaInicial, fechaFinal);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {
                        String categoria = rs.getString("categoria");

                        if (categoria == null || categoria.trim().isEmpty()) {
                            categoria = "Sin especificar";
                        }

                        resultados.put(
                                categoria,
                                rs.getInt("cantidad")
                        );
                    }
                }
            }

        } catch (SQLException | IllegalArgumentException e) {
            e.printStackTrace();
        }

        return resultados;
    }
    /** Detalle de registros filtrados para exportar resultados. */
    public java.util.List<String[]> obtenerDetalle(String programa, String area,
            String fechaInicial, String fechaFinal) {
        java.util.List<String[]> filas = new java.util.ArrayList<>();
        String sql = "SELECT r.id, r.programa, r.asignatura, r.docente, r.area, r.fecha, r.horario, r.elementos, r.cantidad_estudiantes "
                + "FROM registro_laboratorio r "
                + construirFiltros(programa, area, fechaInicial, fechaFinal)
                + " ORDER BY r.fecha DESC, r.id DESC";
        try (Connection conexion = ConexionBD.conectar();
             PreparedStatement ps = conexion.prepareStatement(sql)) {
            asignarFiltros(ps, programa, area, fechaInicial, fechaFinal);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    filas.add(new String[]{
                        rs.getString("id"), rs.getString("programa"),
                        rs.getString("asignatura"), rs.getString("docente"),
                        rs.getString("area"), String.valueOf(rs.getDate("fecha")),
                        rs.getString("horario"), rs.getString("elementos"), rs.getString("cantidad_estudiantes")
                    });
                }
            }
        } catch (SQLException | IllegalArgumentException e) {
            e.printStackTrace();
        }
        return filas;
    }


    /** Calcula minutos ocupados desde los rangos horarios registrados y minutos
     * disponibles según el calendario semanal institucional. No descuenta
     * festivos porque la base recibida no contiene calendario de festivos. */
    public Map<String, Long> obtenerMetricasTiempo(String programa, String area,
            String fechaInicial, String fechaFinal) {
        Map<String, Long> m = new LinkedHashMap<>();
        long ocupados = 0L;
        java.time.LocalDate desde = null;
        java.time.LocalDate hasta = null;
        String sql = "SELECT r.fecha, r.horario FROM registro_laboratorio r "
                + construirFiltros(programa, area, fechaInicial, fechaFinal)
                + " ORDER BY r.fecha";
        try (Connection c = ConexionBD.conectar();
             PreparedStatement ps = c.prepareStatement(sql)) {
            asignarFiltros(ps, programa, area, fechaInicial, fechaFinal);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    java.sql.Date f = rs.getDate("fecha");
                    if (f != null) {
                        java.time.LocalDate d = f.toLocalDate();
                        if (desde == null || d.isBefore(desde)) desde = d;
                        if (hasta == null || d.isAfter(hasta)) hasta = d;
                    }
                    ocupados += minutosHorario(rs.getString("horario"));
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        if (fechaInicial != null && !fechaInicial.isBlank()) desde = java.time.LocalDate.parse(fechaInicial);
        if (fechaFinal != null && !fechaFinal.isBlank()) hasta = java.time.LocalDate.parse(fechaFinal);
        long disponibles = 0L;
        if (desde != null && hasta != null && !hasta.isBefore(desde)) {
            for (java.time.LocalDate d = desde; !d.isAfter(hasta); d = d.plusDays(1)) {
                switch (d.getDayOfWeek()) {
                    case MONDAY: case TUESDAY: case WEDNESDAY: case THURSDAY: case FRIDAY:
                        disponibles += 720; break;
                    case SATURDAY: disponibles += 300; break;
                    default: break;
                }
            }
        }
        m.put("minutosOcupados", ocupados);
        m.put("minutosDisponibles", disponibles);
        m.put("horasCatedraOcupadas", ocupados / 45);
        m.put("minutosOcupadosResiduo", ocupados % 45);
        m.put("horasCatedraDisponibles", disponibles / 45);
        m.put("minutosDisponiblesResiduo", disponibles % 45);
        m.put("porcentajeTiempo", disponibles > 0 ? Math.round(ocupados * 10000.0 / disponibles) : 0L);
        return m;
    }

    private long minutosHorario(String horario) {
        if (horario == null || horario.trim().isEmpty()) return 0L;

        // Algunos registros históricos expresan directamente la duración: "3 HORAS".
        java.util.regex.Matcher horasDirectas = java.util.regex.Pattern
                .compile("(?i)(\\d+(?:[.,]\\d+)?)\\s*HORAS?").matcher(horario);
        if (horasDirectas.find()) {
            double horas = Double.parseDouble(horasDirectas.group(1).replace(',', '.'));
            return Math.round(horas * 45.0);
        }

        // Para rangos horarios, la diferencia se conserva en minutos reloj.
        java.util.regex.Matcher matcher = java.util.regex.Pattern
                .compile("(\\d{1,2})[:.](\\d{2})").matcher(horario);
        java.util.List<Integer> mins = new java.util.ArrayList<>();
        while (matcher.find()) {
            int h = Integer.parseInt(matcher.group(1));
            int min = Integer.parseInt(matcher.group(2));
            if (h >= 0 && h <= 23 && min >= 0 && min <= 59) mins.add(h * 60 + min);
        }
        if (mins.size() < 2) return 0L;
        int diff = mins.get(1) - mins.get(0);
        return diff > 0 ? diff : 0L;
    }

    /** Totaliza horas cátedra (45 minutos) por área para construir gráficas. */
    public Map<String, Double> obtenerHorasCatedraPorArea(String programa, String area,
            String fechaInicial, String fechaFinal) {
        Map<String, Double> resultados = new LinkedHashMap<>();
        String sql = "SELECT r.area, r.horario FROM registro_laboratorio r "
                + construirFiltros(programa, area, fechaInicial, fechaFinal)
                + " ORDER BY r.area";
        try (Connection c = ConexionBD.conectar();
             PreparedStatement ps = c.prepareStatement(sql)) {
            asignarFiltros(ps, programa, area, fechaInicial, fechaFinal);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String nombre = rs.getString("area");
                    if (nombre == null || nombre.trim().isEmpty()) nombre = "Sin especificar";
                    double horas = minutosHorario(rs.getString("horario")) / 45.0;
                    resultados.put(nombre, resultados.getOrDefault(nombre, 0.0) + horas);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return resultados;
    }

}

