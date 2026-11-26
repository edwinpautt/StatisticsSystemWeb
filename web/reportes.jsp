
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.Collections"%>
<%@page import="java.util.List"%>
<%@page import="model.Programa"%>

<%!
    private String escaparReporte(Object valor) {
        if (valor == null) return "";

        return String.valueOf(valor)
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private int porcentaje(int cantidad, int maximo) {
        if (maximo <= 0) return 0;
        return (int) Math.round((cantidad * 100.0) / maximo);
    }
%>

<%
    // CONTROL DE SESIÓN
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String nombreSesion = (String) session.getAttribute("nombre");
    String rolSesion = (String) session.getAttribute("rol");

    if (nombreSesion == null || nombreSesion.trim().isEmpty()) {
        nombreSesion = "Usuario";
    }

    if (rolSesion == null) {
        rolSesion = "USUARIO";
    }

    boolean esAdmin = "ADMINISTRADOR".equalsIgnoreCase(rolSesion);

    String inicial = nombreSesion.trim().substring(0, 1).toUpperCase();

    // INFORMACIÓN DE LOS REPORTES
    Map<String, Integer> indicadores =
            (Map<String, Integer>) request.getAttribute("indicadores");

    Map<String, Integer> porArea =
            (Map<String, Integer>) request.getAttribute("porArea");

    Map<String, Integer> porPrograma =
            (Map<String, Integer>) request.getAttribute("porPrograma");

    Map<String, Integer> porAsignatura =
            (Map<String, Integer>) request.getAttribute("porAsignatura");

    if (indicadores == null) indicadores = Collections.emptyMap();
    if (porArea == null) porArea = Collections.emptyMap();
    if (porPrograma == null) porPrograma = Collections.emptyMap();
    if (porAsignatura == null) porAsignatura = Collections.emptyMap();

    int total = indicadores.getOrDefault("total", 0);
    int areas = indicadores.getOrDefault("areas", 0);
    int programas = indicadores.getOrDefault("programas", 0);
    int estudiantes = indicadores.getOrDefault("estudiantes", 0);
    int capacidadAcumulada = indicadores.getOrDefault("capacidadAcumulada", 0);
    double porcentajeOcupacion = request.getAttribute("porcentajeOcupacion") == null ? 0.0 : (Double) request.getAttribute("porcentajeOcupacion");
    Map<String, Long> metricasTiempo = (Map<String, Long>) request.getAttribute("metricasTiempo");
    if (metricasTiempo == null) metricasTiempo = Collections.emptyMap();
    Map<String, Double> horasCatedraPorArea =
            (Map<String, Double>) request.getAttribute("horasCatedraPorArea");
    if (horasCatedraPorArea == null) horasCatedraPorArea = Collections.emptyMap();
    double maxHorasArea = horasCatedraPorArea.values().stream()
            .mapToDouble(Double::doubleValue).max().orElse(0.0);
    long minutosOcupados = metricasTiempo.getOrDefault("minutosOcupados", 0L);
    long minutosDisponibles = metricasTiempo.getOrDefault("minutosDisponibles", 0L);
    long horasCatedraOcupadas = minutosOcupados / 45;
    long residuoOcupados = minutosOcupados % 45;
    long horasCatedraDisponibles = minutosDisponibles / 45;
    long residuoDisponibles = minutosDisponibles % 45;
    double porcentajeTiempo = minutosDisponibles > 0 ? (minutosOcupados * 100.0 / minutosDisponibles) : 0.0;

    int maxArea = porArea.values().stream()
            .mapToInt(Integer::intValue).max().orElse(0);

    int maxPrograma = porPrograma.values().stream()
            .mapToInt(Integer::intValue).max().orElse(0);

    int maxAsignatura = porAsignatura.values().stream()
            .mapToInt(Integer::intValue).max().orElse(0);

    String filtroPrograma = (String) request.getAttribute("filtroPrograma");
    String filtroArea = (String) request.getAttribute("filtroArea");
    String fechaInicial = (String) request.getAttribute("filtroFechaInicial");
    String fechaFinal = (String) request.getAttribute("filtroFechaFinal");

    String error = (String) request.getAttribute("error");

    boolean generado = request.getAttribute("porArea") != null;
%>

<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Statistics System | Reportes</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/estilos.css">
</head>

<body>

    <!-- MENÚ LATERAL -->
    <aside class="sidebar">

        <div class="logo">
            <div class="logo-icon">
                <img src="${pageContext.request.contextPath}/img/logo.png"
                     alt="Statistics System">
            </div>

            <div>
                <h2>Statistics</h2>
                <span>SYSTEM</span>
            </div>
        </div>

        <div class="menu-titulo">MENÚ PRINCIPAL</div>

        <nav class="navegacion">

            <a href="${pageContext.request.contextPath}/index.jsp"
               class="nav-link">
                <span>▦</span> Panel principal
            </a>

            <a href="${pageContext.request.contextPath}/RegistroServlet?vista=registro"
               class="nav-link">
                <span>＋</span> Registrar uso
            </a>

            <a href="${pageContext.request.contextPath}/RegistroServlet"
               class="nav-link">
                <span>▤</span> Consultar registros
            </a>

            <a href="${pageContext.request.contextPath}/ReporteServlet"
               class="nav-link activo">
                <span>▥</span> Reportes
            </a>

            <% if (esAdmin) { %>
                <a href="${pageContext.request.contextPath}/configuracion.jsp"
                   class="nav-link">
                    <span>⚙</span> Configuración
                </a>
            <% } %>

        </nav>

        <div class="sidebar-footer">
            <span class="estado"></span>
            Sistema de gestión
            <small>Versión 1.0</small>
        </div>

    </aside>

    <!-- CONTENIDO PRINCIPAL -->
    <main class="contenido">

        <header class="topbar">

            <div>
                <h1>Reportes y estadísticas</h1>
                <p>Análisis de utilización de laboratorios clínicos</p>
            </div>

            <div class="usuario">
                <div class="avatar">
                    <%= escaparReporte(inicial) %>
                </div>

                <div>
                    <strong><%= escaparReporte(nombreSesion) %></strong>
                    <small><%= esAdmin ? "Administrador" : "Usuario" %></small>
                </div>
            </div>

        </header>

        <!-- PRESENTACIÓN -->
        <section class="bienvenida">

            <div>
                <span class="etiqueta">ANÁLISIS DE INFORMACIÓN</span>

                <h2>Estadísticas de los laboratorios</h2>

                <p>
                    Consulta y analiza las actividades registradas
                    mediante filtros académicos y períodos de tiempo.
                </p>
            </div>

            <div class="bienvenida-icono">📊</div>

        </section>

        <!-- FILTROS -->
        <section class="panel-registro">

            <div class="panel-titulo">
                <div>
                    <h2>Generación de reportes</h2>
                    <p>Selecciona los criterios de búsqueda.</p>
                </div>

                <span class="etiqueta-panel">FILTROS</span>
            </div>

            <form action="${pageContext.request.contextPath}/ReporteServlet"
                  method="GET"
                  class="formulario">

                <div class="campos-grid">

                    <div class="campo">
                        <label for="programa">Programa académico</label>

                        <select id="programa" name="programa">
                            <option value="">Todos los programas</option>
                            <%
                                List<Programa> programasDisponibles = (List<Programa>) request.getAttribute("programasDisponibles");
                                if (programasDisponibles != null) for (Programa p : programasDisponibles) {
                            %>
                                <option value="<%= escaparReporte(p.getNombre()) %>" <%= p.getNombre().equals(filtroPrograma) ? "selected" : "" %>>
                                    <%= escaparReporte(p.getNombre()) %>
                                </option>
                            <% } %>
                        </select>
                    </div>

                    <div class="campo">
                        <label for="area">Área o laboratorio</label>

                        <select id="area" name="area">
                            <option value="">Todas las áreas</option>
                            <%
                                List<Map<String,Object>> areasDisponibles = (List<Map<String,Object>>) request.getAttribute("areasDisponibles");
                                if (areasDisponibles != null) for (Map<String,Object> a : areasDisponibles) {
                                    String nombreArea = String.valueOf(a.get("nombre"));
                            %>
                                <option value="<%= escaparReporte(nombreArea) %>" <%= nombreArea.equals(filtroArea) ? "selected" : "" %>>
                                    <%= escaparReporte(nombreArea) %>
                                </option>
                            <% } %>
                        </select>
                    </div>

                    <div class="campo">
                        <label for="fechaInicial">Fecha inicial</label>

                        <input type="date"
                               id="fechaInicial"
                               name="fechaInicial"
                               value="<%= escaparReporte(fechaInicial) %>">
                    </div>

                    <div class="campo">
                        <label for="fechaFinal">Fecha final</label>

                        <input type="date"
                               id="fechaFinal"
                               name="fechaFinal"
                               value="<%= escaparReporte(fechaFinal) %>">
                    </div>

                </div>

                <div class="acciones-formulario">

                    <a href="${pageContext.request.contextPath}/ReporteServlet"
                       class="boton-secundario">
                        Limpiar filtros
                    </a>

                    <button type="submit" class="boton-principal">
                        Generar reporte →
                    </button>

                </div>

            </form>

        </section>

        <% if (error != null) { %>

            <div class="alerta alerta-error">
                <strong>!</strong>
                <span><%= escaparReporte(error) %></span>
            </div>

        <% } %>

        <% if (generado) { %>

            <section class="panel-registro">
                <div class="panel-titulo">
                    <div><h2>Exportar resultados</h2><p>Descarga los registros que corresponden a los filtros aplicados.</p></div>
                </div>
                <div class="acciones-formulario">
                    <a class="boton-principal" href="${pageContext.request.contextPath}/ReporteServlet?exportar=excel&programa=<%= java.net.URLEncoder.encode(filtroPrograma==null?"":filtroPrograma,"UTF-8") %>&area=<%= java.net.URLEncoder.encode(filtroArea==null?"":filtroArea,"UTF-8") %>&fechaInicial=<%= fechaInicial==null?"":fechaInicial %>&fechaFinal=<%= fechaFinal==null?"":fechaFinal %>">Exportar para Excel (.csv)</a>
                    <a class="boton-secundario" href="${pageContext.request.contextPath}/ReporteServlet?exportar=pdf&programa=<%= java.net.URLEncoder.encode(filtroPrograma==null?"":filtroPrograma,"UTF-8") %>&area=<%= java.net.URLEncoder.encode(filtroArea==null?"":filtroArea,"UTF-8") %>&fechaInicial=<%= fechaInicial==null?"":fechaInicial %>&fechaFinal=<%= fechaFinal==null?"":fechaFinal %>">Descargar PDF</a>
                </div>
                <small>El archivo CSV es compatible con Microsoft Excel y conserva los filtros seleccionados.</small>
            </section>

            <!-- INDICADORES -->
            <section class="seccion">

                <div class="seccion-encabezado">
                    <h2>Resumen estadístico</h2>
                    <p>Resultados obtenidos de la base de datos.</p>
                </div>

                <div class="indicadores">

                    <article class="indicador">
                        <div class="indicador-icono azul">▤</div>

                        <div>
                            <span>Total de registros</span>
                            <h3><%= total %></h3>
                            <small>Actividades registradas</small>
                        </div>
                    </article>

                    <article class="indicador">
                        <div class="indicador-icono verde">⌂</div>

                        <div>
                            <span>Áreas utilizadas</span>
                            <h3><%= areas %></h3>
                            <small>Áreas diferentes</small>
                        </div>
                    </article>

                    <article class="indicador">
                        <div class="indicador-icono naranja">▧</div>

                        <div>
                            <span>Programas académicos</span>
                            <h3><%= programas %></h3>
                            <small>Programas registrados</small>
                        </div>
                    </article>

                    <article class="indicador">
                        <div class="indicador-icono morado">◷</div>

                        <div>
                            <span>Asignaturas</span>
                            <h3><%= porAsignatura.size() %></h3>
                            <small>Asignaturas registradas</small>
                        </div>
                    </article>

                    <article class="indicador">
                        <div class="indicador-icono azul">👥</div>
                        <div>
                            <span>Participaciones de estudiantes</span>
                            <h3><%= estudiantes %></h3>
                            <small>Suma por actividad; no son personas únicas</small>
                        </div>
                    </article>

                    <article class="indicador">
                        <div class="indicador-icono verde">%</div>
                        <div>
                            <span>Ocupación acumulada</span>
                            <h3><%= String.format(java.util.Locale.ROOT, "%.1f", porcentajeOcupacion) %>%</h3>
                            <small><%= estudiantes %> participaciones de <%= capacidadAcumulada %> cupos acumulados</small>
                        </div>
                    </article>

                </div>
                <div class="indicadores" style="margin-top:18px">
                    <article class="indicador">
                        <div class="indicador-icono azul">◷</div>
                        <div><span>Tiempo ocupado</span>
                            <h3><%= String.format(java.util.Locale.ROOT, "%.2f", minutosOcupados / 45.0) %> h cátedra</h3>
                            <small><%= minutosOcupados %> minutos reloj equivalentes</small>
                        </div>
                    </article>
                    <article class="indicador">
                        <div class="indicador-icono verde">◴</div>
                        <div><span>Tiempo disponible</span>
                            <h3><%= String.format(java.util.Locale.ROOT, "%.2f", minutosDisponibles / 45.0) %> h cátedra</h3>
                            <small><%= minutosDisponibles %> minutos reloj disponibles</small>
                        </div>
                    </article>
                    <article class="indicador">
                        <div class="indicador-icono naranja">%</div>
                        <div><span>Uso del tiempo disponible</span>
                            <h3><%= String.format(java.util.Locale.ROOT, "%.1f", porcentajeTiempo) %>%</h3>
                            <small>Minutos ocupados frente a minutos disponibles</small>
                        </div>
                    </article>
                </div>
                <p class="nota-informativa">La disponibilidad se calcula de lunes a viernes (12 h) y sábados (5 h), sin domingos. No se descuentan festivos porque aún no hay un calendario institucional configurado.</p>

            </section>

            <!-- GRÁFICA POR ÁREA -->
            <section class="panel-registro">

                <div class="panel-titulo">
                    <div>
                        <h2>Uso por laboratorio o área</h2>
                        <p>Distribución de las actividades registradas.</p>
                    </div>
                </div>

                <% if (porArea.isEmpty()) { %>

                    <p>No hay datos disponibles para este filtro.</p>

                <% } else { %>

                    <% for (Map.Entry<String, Integer> dato : porArea.entrySet()) { %>

                        <div class="barra-item">

                            <div class="barra-info">
                                <strong><%= escaparReporte(dato.getKey()) %></strong>
                                <span><%= dato.getValue() %> actividades</span>
                            </div>

                            <div class="barra-fondo">
                                <div class="barra-progreso"
                                     style="width:<%= porcentaje(dato.getValue(), maxArea) %>%">
                                </div>
                            </div>

                        </div>

                    <% } %>

                <% } %>

            </section>

            <!-- GRÁFICA DE HORAS CÁTEDRA POR ÁREA -->
            <section class="panel-registro">
                <div class="panel-titulo">
                    <div>
                        <h2>Horas cátedra utilizadas por laboratorio</h2>
                        <p>Cada hora cátedra equivale a 45 minutos. El cálculo se realiza a partir del horario registrado.</p>
                    </div>
                </div>
                <% if (horasCatedraPorArea.isEmpty()) { %>
                    <p>No hay datos de horarios para los filtros seleccionados.</p>
                <% } else { %>
                    <% for (Map.Entry<String, Double> dato : horasCatedraPorArea.entrySet()) {
                        int anchoHoras = maxHorasArea <= 0 ? 0 : (int)Math.round(dato.getValue() * 100.0 / maxHorasArea);
                    %>
                        <div class="barra-item">
                            <div class="barra-info">
                                <strong><%= escaparReporte(dato.getKey()) %></strong>
                                <span><%= String.format(java.util.Locale.ROOT, "%.2f", dato.getValue()) %> horas cátedra</span>
                            </div>
                            <div class="barra-fondo">
                                <div class="barra-progreso barra-turquesa" style="width:<%= anchoHoras %>%"></div>
                            </div>
                        </div>
                    <% } %>
                <% } %>
            </section>

            <!-- GRÁFICA POR PROGRAMA -->
            <section class="panel-registro">

                <div class="panel-titulo">
                    <div>
                        <h2>Actividades por programa académico</h2>
                        <p>Frecuencia de utilización según programa.</p>
                    </div>
                </div>

                <% if (porPrograma.isEmpty()) { %>

                    <p>No hay datos disponibles para este filtro.</p>

                <% } else { %>

                    <% for (Map.Entry<String, Integer> dato : porPrograma.entrySet()) { %>

                        <div class="barra-item">

                            <div class="barra-info">
                                <strong><%= escaparReporte(dato.getKey()) %></strong>
                                <span><%= dato.getValue() %> actividades</span>
                            </div>

                            <div class="barra-fondo">
                                <div class="barra-progreso barra-turquesa"
                                     style="width:<%= porcentaje(dato.getValue(), maxPrograma) %>%">
                                </div>
                            </div>

                        </div>

                    <% } %>

                <% } %>

            </section>

            <!-- GRÁFICA POR ASIGNATURA -->
            <section class="panel-registro">

                <div class="panel-titulo">
                    <div>
                        <h2>Actividades por asignatura</h2>
                        <p>Frecuencia de uso según asignatura.</p>
                    </div>
                </div>

                <% if (porAsignatura.isEmpty()) { %>

                    <p>No hay datos disponibles para este filtro.</p>

                <% } else { %>

                    <% for (Map.Entry<String, Integer> dato : porAsignatura.entrySet()) { %>

                        <div class="barra-item">

                            <div class="barra-info">
                                <strong><%= escaparReporte(dato.getKey()) %></strong>
                                <span><%= dato.getValue() %> actividades</span>
                            </div>

                            <div class="barra-fondo">
                                <div class="barra-progreso"
                                     style="width:<%= porcentaje(dato.getValue(), maxAsignatura) %>%">
                                </div>
                            </div>

                        </div>

                    <% } %>

                <% } %>

            </section>

        <% } else { %>

            <section class="panel-registro sin-registros">
                <div>📊</div>

                <h3>Genera tu primer reporte</h3>

                <p>
                    Selecciona los filtros o presiona el botón
                    Generar reporte para consultar las estadísticas.
                </p>
            </section>

        <% } %>

        <footer class="footer">
            Statistics System © 2026 |
            Sistema de estadísticas de laboratorios clínicos
        </footer>

    </main>

</body>
</html>
