
package servlets;

import dao.ReporteDAO;
import dao.ProgramaDAO;
import dao.CatalogoDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.time.LocalDate;
import java.util.Map;

/**
 * Controlador encargado de generar los reportes
 * estadísticos de Statistics System.
 *
 * @author Edwin Pautt
 */
@WebServlet("/ReporteServlet")
public class ReporteServlet extends HttpServlet {

    private ReporteDAO reporteDAO;
    private ProgramaDAO programaDAO;
    private CatalogoDAO catalogoDAO;

    @Override
    public void init() throws ServletException {
        reporteDAO = new ReporteDAO();
        programaDAO = new ProgramaDAO();
        catalogoDAO = new CatalogoDAO();
    }

    /**
     * Recibe los filtros y genera las estadísticas.
     */
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String formato = request.getParameter("exportar");
        String programa = request.getParameter("programa");
        String area = request.getParameter("area");
        String fechaInicial = request.getParameter("fechaInicial");
        String fechaFinal = request.getParameter("fechaFinal");

        if ("excel".equalsIgnoreCase(formato)) {
            exportarExcel(response, programa, area, fechaInicial, fechaFinal);
            return;
        }
        if ("pdf".equalsIgnoreCase(formato)) {
            exportarPdf(response, programa, area, fechaInicial, fechaFinal);
            return;
        }

        // Validación de fechas.
        try {

            if (fechaInicial != null && !fechaInicial.isEmpty()) {
                LocalDate.parse(fechaInicial);
            }

            if (fechaFinal != null && !fechaFinal.isEmpty()) {
                LocalDate.parse(fechaFinal);
            }

            if (fechaInicial != null && !fechaInicial.isEmpty()
                    && fechaFinal != null && !fechaFinal.isEmpty()
                    && fechaInicial.compareTo(fechaFinal) > 0) {

                request.setAttribute(
                        "error",
                        "La fecha inicial no puede ser posterior a la fecha final."
                );

            } else {

                Map<String, Integer> indicadores =
                        reporteDAO.obtenerIndicadores(
                                programa, area, fechaInicial, fechaFinal
                        );

                Map<String, Integer> porArea =
                        reporteDAO.obtenerAgrupacion(
                                "area", programa, area, fechaInicial, fechaFinal
                        );

                Map<String, Integer> porPrograma =
                        reporteDAO.obtenerAgrupacion(
                                "programa", programa, area,
                                fechaInicial, fechaFinal
                        );

                Map<String, Integer> porAsignatura =
                        reporteDAO.obtenerAgrupacion(
                                "asignatura", programa, area,
                                fechaInicial, fechaFinal
                        );

                request.setAttribute("indicadores", indicadores);
                int estudiantes = indicadores.getOrDefault("estudiantes", 0);
                int capacidadAcumulada = indicadores.getOrDefault("capacidadAcumulada", 0);
                request.setAttribute("porcentajeOcupacion", capacidadAcumulada > 0 ? (estudiantes * 100.0 / capacidadAcumulada) : 0.0);
                Map<String, Long> tiempo = reporteDAO.obtenerMetricasTiempo(programa, area, fechaInicial, fechaFinal);
                request.setAttribute("metricasTiempo", tiempo);
                request.setAttribute("porArea", porArea);
                request.setAttribute("porPrograma", porPrograma);
                request.setAttribute("porAsignatura", porAsignatura);
                request.setAttribute("horasCatedraPorArea",
                        reporteDAO.obtenerHorasCatedraPorArea(programa, area, fechaInicial, fechaFinal));

            }

        } catch (java.time.format.DateTimeParseException e) {

            request.setAttribute(
                    "error",
                    "El formato de las fechas no es válido."
            );
        }

        // Conserva los filtros para mostrarlos nuevamente.
        request.setAttribute("filtroPrograma", programa);
        request.setAttribute("filtroArea", area);
        request.setAttribute("filtroFechaInicial", fechaInicial);
        request.setAttribute("filtroFechaFinal", fechaFinal);

        try {
            request.setAttribute("programasDisponibles", programaDAO.listarActivos());
            request.setAttribute("areasDisponibles", catalogoDAO.listarActivos("areas"));
        } catch (java.sql.SQLException e) {
            throw new ServletException("No fue posible cargar los filtros de reportes.", e);
        }

        request.getRequestDispatcher("/reportes.jsp")
                .forward(request, response);
    }

    private void exportarExcel(HttpServletResponse response, String programa,
            String area, String inicio, String fin) throws IOException {
        java.util.List<String[]> filas = reporteDAO.obtenerDetalle(programa, area, inicio, fin);
        Map<String, Long> tiempo = reporteDAO.obtenerMetricasTiempo(programa, area, inicio, fin);
        long minutosTotales = tiempo.getOrDefault("minutosOcupados", 0L);
        double horasCatedraTotales = minutosTotales / 45.0;
        int participaciones = 0;

        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=estadisticas_statistics_system.csv");
        java.io.PrintWriter out = new java.io.PrintWriter(
                new java.io.OutputStreamWriter(response.getOutputStream(), java.nio.charset.StandardCharsets.UTF_8));
        out.write(0xFEFF);
        out.println("ID;Programa académico;Asignatura;Docente;Área;Fecha;Horario;Duración (horas cátedra);Elementos utilizados;Cantidad de estudiantes");
        for (String[] fila : filas) {
            long minutos = minutosDeHorario(fila[6]);
            double horasCatedra = minutos / 45.0;
            try { participaciones += Integer.parseInt(fila[8]); } catch (Exception ignored) {}
            String[] valores = {fila[0], fila[1], fila[2], fila[3], fila[4], fila[5],
                fila[6], String.format(java.util.Locale.ROOT, "%.2f", horasCatedra),
                fila[7], fila[8]};
            for (int i=0;i<valores.length;i++) {
                if(i>0) out.print(';');
                String v=valores[i]==null?"":valores[i].replace("\"","\"\"");
                out.print("\""+v+"\"");
            }
            out.println();
        }
        out.println();
        out.println("RESUMEN;Valor");
        out.println("Total de actividades;"+filas.size());
        out.println("Participaciones de estudiantes;"+participaciones);
        out.println("Total de horas cátedra;"+String.format(java.util.Locale.ROOT, "%.2f", horasCatedraTotales));
        out.println();
        out.println("HORAS CÁTEDRA POR ÁREA;Horas cátedra");
        Map<String, Double> horasPorArea = reporteDAO.obtenerHorasCatedraPorArea(programa, area, inicio, fin);
        for (Map.Entry<String, Double> e : horasPorArea.entrySet()) {
            out.println(e.getKey().replace(";", ",") + ";"
                    + String.format(java.util.Locale.ROOT, "%.2f", e.getValue()));
        }
        out.flush();
    }

    private long minutosDeHorario(String horario) {
        if (horario == null) return 0L;
        java.util.regex.Matcher directas = java.util.regex.Pattern
                .compile("(?i)(\\d+(?:[.,]\\d+)?)\\s*HORAS?").matcher(horario);
        if (directas.find()) {
            return Math.round(Double.parseDouble(directas.group(1).replace(',', '.')) * 45.0);
        }
        java.util.regex.Matcher matcher = java.util.regex.Pattern
                .compile("(\\d{1,2})[:.](\\d{2})").matcher(horario);
        java.util.List<Integer> mins = new java.util.ArrayList<>();
        while (matcher.find()) mins.add(Integer.parseInt(matcher.group(1))*60 + Integer.parseInt(matcher.group(2)));
        return mins.size() >= 2 && mins.get(1) > mins.get(0) ? mins.get(1)-mins.get(0) : 0L;
    }

    private void exportarPdf(HttpServletResponse response, String programa,
            String area, String inicio, String fin) throws IOException {
        java.util.List<String[]> filas = reporteDAO.obtenerDetalle(programa, area, inicio, fin);
        java.util.List<String> lineas = new java.util.ArrayList<>();
        lineas.add("STATISTICS SYSTEM - REPORTE ESTADISTICO");
        lineas.add("Actividades encontradas: " + filas.size());
        int participaciones = 0;
        for (String[] f : filas) { try { participaciones += Integer.parseInt(f[8]); } catch (Exception ignored) {} }
        lineas.add("Participaciones de estudiantes: " + participaciones);
        Map<String, Long> tiempo = reporteDAO.obtenerMetricasTiempo(programa, area, inicio, fin);
        long minOcupados = tiempo.getOrDefault("minutosOcupados", 0L);
        long minDisponibles = tiempo.getOrDefault("minutosDisponibles", 0L);
        lineas.add("TOTAL DE HORAS CATEDRA: " + String.format(java.util.Locale.ROOT, "%.2f", minOcupados / 45.0));
        lineas.add("Tiempo disponible: " + String.format(java.util.Locale.ROOT, "%.2f", minDisponibles / 45.0) + " horas catedra");
        lineas.add("Utilizacion del tiempo: " + (minDisponibles > 0 ? String.format(java.util.Locale.ROOT, "%.1f", minOcupados * 100.0 / minDisponibles) : "0.0") + "%");
        lineas.add("Programa: " + (programa==null||programa.isBlank()?"Todos":programa));
        lineas.add("Area: " + (area==null||area.isBlank()?"Todas":area));
        lineas.add("Periodo: " + (inicio==null||inicio.isBlank()?"Inicio":inicio)
                + " a " + (fin==null||fin.isBlank()?"Actualidad":fin));
        lineas.add(" ");
        lineas.add("HORAS CATEDRA POR AREA");
        Map<String, Double> horasPorArea = reporteDAO.obtenerHorasCatedraPorArea(programa, area, inicio, fin);
        double maxHorasGrafica = horasPorArea.values().stream().mapToDouble(Double::doubleValue).max().orElse(0.0);
        for (Map.Entry<String, Double> e : horasPorArea.entrySet()) {
            int barras = maxHorasGrafica > 0 ? (int)Math.round(e.getValue() * 24.0 / maxHorasGrafica) : 0;
            lineas.add(e.getKey() + ": " + String.format(java.util.Locale.ROOT, "%.2f", e.getValue())
                    + " h catedra " + "#".repeat(Math.max(0, barras)));
        }
        lineas.add(" ");
        for(String[] f:filas) {
            lineas.add("#"+f[0]+" | "+f[1]+" | "+f[2]+" | "+f[4]+" | "+f[5]);
            lineas.add("Docente: "+f[3]+" | Horario: "+f[6]);
            lineas.add("Estudiantes participantes: "+f[8]);
            lineas.add("Elementos: "+f[7]);
            lineas.add(" ");
        }
        byte[] pdf=crearPdf(lineas);
        response.setContentType("application/pdf");
        response.setHeader("Content-Disposition","attachment; filename=estadisticas_statistics_system.pdf");
        response.setContentLength(pdf.length);
        response.getOutputStream().write(pdf);
    }

    // PDF básico sin dependencias externas; divide el texto en páginas.
    private byte[] crearPdf(java.util.List<String> lineas) throws IOException {
        java.util.List<String> paginas=new java.util.ArrayList<>();
        for(int i=0;i<lineas.size();i+=48) paginas.add(String.join("\n",lineas.subList(i,Math.min(i+48,lineas.size()))));
        int n=paginas.size();
        java.util.List<byte[]> objetos=new java.util.ArrayList<>();
        StringBuilder kids=new StringBuilder();
        int fontId=3+2*n;
        objetos.add(null); objetos.add(null);
        for(int i=0;i<n;i++) {
            int pageId=3+2*i, contentId=pageId+1;
            kids.append(pageId).append(" 0 R ");
            String stream=pdfStream(paginas.get(i));
            objetos.add(("<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 "+fontId+" 0 R >> >> /Contents "+contentId+" 0 R >>").getBytes(java.nio.charset.StandardCharsets.US_ASCII));
            objetos.add(("<< /Length "+stream.getBytes(java.nio.charset.StandardCharsets.US_ASCII).length+" >>\nstream\n"+stream+"\nendstream").getBytes(java.nio.charset.StandardCharsets.US_ASCII));
        }
        objetos.add(("<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>").getBytes(java.nio.charset.StandardCharsets.US_ASCII));
        objetos.set(0,"<< /Type /Catalog /Pages 2 0 R >>".getBytes(java.nio.charset.StandardCharsets.US_ASCII));
        objetos.set(1,("<< /Type /Pages /Kids ["+kids+"] /Count "+n+" >>").getBytes(java.nio.charset.StandardCharsets.US_ASCII));
        java.io.ByteArrayOutputStream b=new java.io.ByteArrayOutputStream();
        java.io.OutputStreamWriter w=new java.io.OutputStreamWriter(b,java.nio.charset.StandardCharsets.US_ASCII);
        w.write("%PDF-1.4\n"); w.flush();
        java.util.List<Integer> offsets=new java.util.ArrayList<>();
        for(int i=0;i<objetos.size();i++){offsets.add(b.size());b.write((i+1+" 0 obj\n").getBytes(java.nio.charset.StandardCharsets.US_ASCII));b.write(objetos.get(i));b.write("\nendobj\n".getBytes(java.nio.charset.StandardCharsets.US_ASCII));}
        int xref=b.size(); b.write(("xref\n0 "+(objetos.size()+1)+"\n0000000000 65535 f \n").getBytes(java.nio.charset.StandardCharsets.US_ASCII));
        for(int o:offsets)b.write(String.format(java.util.Locale.ROOT,"%010d 00000 n \n",o).getBytes(java.nio.charset.StandardCharsets.US_ASCII));
        b.write(("trailer\n<< /Size "+(objetos.size()+1)+" /Root 1 0 R >>\nstartxref\n"+xref+"\n%%EOF").getBytes(java.nio.charset.StandardCharsets.US_ASCII));
        return b.toByteArray();
    }

    private String pdfStream(String texto) {
        StringBuilder s=new StringBuilder("BT /F1 9 Tf 42 755 Td 12 TL\n");
        for(String linea:texto.split("\n")) {
            String safe=linea.replaceAll("[^\\x20-\\x7E]","?")
                    .replace("\\","\\\\").replace("(","\\(").replace(")","\\)");
            s.append("(").append(safe).append(") Tj T*\n");
        }
        return s.append("ET").toString();
    }

}
