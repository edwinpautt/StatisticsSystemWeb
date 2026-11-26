
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="model.Registro"%>
<%@page import="model.Programa"%>
<%@page import="java.util.Map"%>

<%!
    private String escaparHtml(Object valor) {
        if (valor == null) return "";

        return String.valueOf(valor)
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    // ==========================================
    // CONTROL DE SESIÓN Y ROLES
    // ==========================================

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
%>

<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Statistics System | Registro</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/estilos.css">
</head>

<body>

    <!-- ======================================
         MENÚ LATERAL
    ======================================= -->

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
               class="nav-link activo">
                <span>＋</span> Registrar uso
            </a>

            <a href="${pageContext.request.contextPath}/RegistroServlet"
               class="nav-link">
                <span>▤</span> Consultar registros
            </a>

            <a href="${pageContext.request.contextPath}/ReporteServlet"
               class="nav-link">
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

    <!-- ======================================
         CONTENIDO PRINCIPAL
    ======================================= -->

    <main class="contenido">

        <!-- ENCABEZADO -->

        <header class="topbar">

            <div>
                <h1>Registro de laboratorio</h1>
                <p>Administración de actividades académicas</p>
            </div>

            <div class="usuario">

                <div class="avatar">
                    <%= escaparHtml(inicial) %>
                </div>

                <div>
                    <strong><%= escaparHtml(nombreSesion) %></strong>

                    <small>
                        <%= esAdmin ? "Administrador" : "Usuario" %>
                    </small>
                </div>

            </div>

        </header>

        <!-- PRESENTACIÓN -->

        <section class="bienvenida">

            <div>

                <span class="etiqueta">GESTIÓN ACADÉMICA</span>

                <h2>Registro de uso de laboratorios</h2>

                <p>
                    Registra la información de las actividades
                    desarrolladas en los laboratorios de
                    simulación clínica.
                </p>

            </div>

            <div class="bienvenida-icono">📋</div>

        </section>

        <!-- MENSAJES -->

        <%
            String mensaje = request.getParameter("mensaje");
            String error = (String) request.getAttribute("error");
        %>

        <% if (mensaje != null && !mensaje.trim().isEmpty()) { %>

            <div class="alerta alerta-exito">
                <strong>✓</strong>
                <span><%= escaparHtml(mensaje) %></span>
            </div>

        <% } %>

        <% if (error != null && !error.trim().isEmpty()) { %>

            <div class="alerta alerta-error">
                <strong>!</strong>
                <span><%= escaparHtml(error) %></span>
            </div>

        <% } %>

        <!-- ======================================
             FORMULARIO DE REGISTRO
        ======================================= -->

        <section class="panel-registro">

            <div class="panel-titulo">

                <div>
                    <h2>Nuevo registro</h2>
                    <p>Completa los campos para registrar una actividad.</p>
                </div>

                <span class="etiqueta-panel">FORMULARIO</span>

            </div>

            <form action="${pageContext.request.contextPath}/RegistroServlet"
                  method="POST"
                  class="formulario">

                <input type="hidden" name="accion" value="insertar">

                <!-- INFORMACIÓN ACADÉMICA -->

                <div class="grupo-formulario">

                    <h3>01. Información académica</h3>

                    <div class="campos-grid">

                        <div class="campo">
                            <label for="programa">Programa académico *</label>

                            <select id="programa" name="programa" required>
                                <option value="">Selecciona un programa académico</option>
                                <%
                                    List<Programa> programas = (List<Programa>) request.getAttribute("programas");
                                    if (programas != null) {
                                        for (Programa programa : programas) {
                                            if ("ACTIVO".equalsIgnoreCase(programa.getEstado())) {
                                %>
                                    <option value="<%= escaparHtml(programa.getNombre()) %>" data-programa-id="<%= programa.getId() %>"><%= escaparHtml(programa.getNombre()) %></option>
                                <%
                                            }
                                        }
                                    }
                                %>
                            </select>
                        </div>

                        <div class="campo">
                            <label for="asignatura">Asignatura *</label>

                            <select id="asignatura" name="asignatura" required>
                                <option value="">Selecciona primero un programa académico</option>
                                <%
                                    List<Map<String,Object>> asignaturas = (List<Map<String,Object>>) request.getAttribute("asignaturas");
                                    if (asignaturas != null) {
                                        for (Map<String,Object> asignatura : asignaturas) {
                                %>
                                    <option value="<%= escaparHtml(asignatura.get("nombre")) %>"
                                            data-programa-id="<%= escaparHtml(asignatura.get("programa_id")) %>">
                                        <%= escaparHtml(asignatura.get("nombre")) %>
                                    </option>
                                <%
                                        }
                                    }
                                %>
                            </select>
                        </div>

                        <div class="campo">
                            <label for="docente">Docente responsable *</label>

                            <select id="docente" name="docente" required>
                                <option value="">Selecciona un docente</option>
                                <%
                                    List<Map<String,Object>> docentes = (List<Map<String,Object>>) request.getAttribute("docentes");
                                    if (docentes != null) for (Map<String,Object> docente : docentes) {
                                %>
                                    <option value="<%= escaparHtml(docente.get("nombre")) %>"><%= escaparHtml(docente.get("nombre")) %></option>
                                <% } %>
                            </select>
                        </div>

                        <div class="campo">
                            <label for="area">Área o laboratorio *</label>

                            <select id="area" name="area" required>
                                <option value="">Selecciona un área o laboratorio</option>
                                <%
                                    List<Map<String,Object>> areas = (List<Map<String,Object>>) request.getAttribute("areas");
                                    if (areas != null) for (Map<String,Object> area : areas) {
                                %>
                                    <option value="<%= escaparHtml(area.get("nombre")) %>"><%= escaparHtml(area.get("nombre")) %></option>
                                <% } %>
                            </select>
                        </div>

                    </div>

                </div>

                <!-- INFORMACIÓN DE LA ACTIVIDAD -->

                <div class="grupo-formulario">

                    <h3>02. Información de la actividad</h3>

                    <div class="campos-grid">

                        <div class="campo">
                            <label for="fecha">Fecha de actividad *</label>

                            <input type="date"
                                   id="fecha"
                                   name="fecha"
                                   required>
                        </div>

                        <div class="campo">
                            <label for="cantidadEstudiantes">Cantidad de estudiantes *</label>
                            <input type="number" id="cantidadEstudiantes" name="cantidadEstudiantes" min="1" max="500" step="1" placeholder="Ej. 25" required>
                            <small>Registra el total de estudiantes que participaron en esta actividad.</small>
                        </div>

                        <div class="campo">
                            <label for="horario">Horario *</label>

                            <select id="horario" name="horario" required>
                                <option value="">Selecciona un horario</option>
                                <%
                                    List<Map<String,Object>> horarios = (List<Map<String,Object>>) request.getAttribute("horarios");
                                    if (horarios != null) for (Map<String,Object> horario : horarios) {
                                        String nombreHorario = String.valueOf(horario.get("nombre"));
                                        String horaInicio = String.valueOf(horario.get("hora_inicio"));
                                        String horaFin = String.valueOf(horario.get("hora_fin"));
                                %>
                                    <option value="<%= escaparHtml(horaInicio.substring(0,5) + " - " + horaFin.substring(0,5)) %>">
                                        <%= escaparHtml(nombreHorario) %> (<%= escaparHtml(horaInicio) %> - <%= escaparHtml(horaFin) %>)
                                    </option>
                                <% } %>
                            </select>
                        </div>

                    </div>

                </div>

                <!-- RECURSOS UTILIZADOS -->

                <div class="grupo-formulario">

                    <h3>03. Recursos utilizados</h3>

                    <div class="campo">

                        <label for="elementos">Elementos utilizados *</label>

                        <textarea id="elementos"
                                  name="elementos"
                                  rows="4"
                                  maxlength="2000"
                                  placeholder="Describe los simuladores, equipos, materiales e instrumentos utilizados durante la actividad..."
                                  required></textarea>

                    </div>

                </div>

                <!-- BOTONES -->

                <div class="acciones-formulario">

                    <button type="reset" class="boton-secundario">
                        Limpiar formulario
                    </button>

                    <button type="submit" class="boton-principal">
                        Registrar actividad →
                    </button>

                </div>

            </form>

        </section>

        <!-- ======================================
             TABLA DE REGISTROS
        ======================================= -->

        <section class="panel-registro">

            <div class="panel-titulo">

                <div>
                    <h2>Registros del laboratorio</h2>
                    <p>Consulta las actividades registradas.</p>
                </div>

                <a href="${pageContext.request.contextPath}/RegistroServlet"
                   class="boton-consultar">
                    ↻ Actualizar registros
                </a>

            </div>

            <%
                List<Registro> registros =
                    (List<Registro>) request.getAttribute("registros");
            %>

            <% if (registros != null && !registros.isEmpty()) { %>

                <div class="tabla-contenedor">

                    <table class="tabla-registros">

                        <thead>

                            <tr>
                                <th>ID</th>
                                <th>Programa</th>
                                <th>Asignatura</th>
                                <th>Docente</th>
                                <th>Área</th>
                                <th>Fecha</th>
                                <th>Horario</th>
                                <th>Estudiantes</th>
                                <th>Elementos</th>

                                <% if (esAdmin) { %>
                                    <th>Acciones</th>
                                <% } %>

                            </tr>

                        </thead>

                        <tbody>

                            <% for (Registro registro : registros) { %>

                                <tr>

                                    <td><%= registro.getId() %></td>

                                    <td>
                                        <%= escaparHtml(registro.getPrograma()) %>
                                    </td>

                                    <td>
                                        <%= escaparHtml(registro.getAsignatura()) %>
                                    </td>

                                    <td>
                                        <%= escaparHtml(registro.getDocente()) %>
                                    </td>

                                    <td>
                                        <%= escaparHtml(registro.getArea()) %>
                                    </td>

                                    <td>
                                        <%= escaparHtml(registro.getFecha()) %>
                                    </td>

                                    <td>
                                        <%= escaparHtml(registro.getHorario()) %>
                                    </td>

                                    <td><%= registro.getCantidadEstudiantes() %></td>

                                    <td>
                                        <%= escaparHtml(registro.getElementos()) %>
                                    </td>

                                    <% if (esAdmin) { %>

                                        <td class="acciones-tabla">

                                            <a class="accion-editar"
                                               href="${pageContext.request.contextPath}/editar.jsp?id=<%= registro.getId() %>">
                                                Editar
                                            </a>

                                            <form action="${pageContext.request.contextPath}/RegistroServlet"
                                                  method="POST"
                                                  class="form-eliminar"
                                                  onsubmit="return confirm('¿Está seguro de eliminar este registro?');">

                                                <input type="hidden"
                                                       name="accion"
                                                       value="eliminar">

                                                <input type="hidden"
                                                       name="id"
                                                       value="<%= registro.getId() %>">

                                                <button type="submit"
                                                        class="accion-eliminar">
                                                    Eliminar
                                                </button>

                                            </form>

                                        </td>

                                    <% } %>

                                </tr>

                            <% } %>

                        </tbody>

                    </table>

                </div>

            <% } else { %>

                <div class="sin-registros">

                    <div>📂</div>

                    <h3>No hay registros disponibles</h3>

                    <p>
                        Cuando registres una actividad aparecerá en esta tabla.
                    </p>

                </div>

            <% } %>

        </section>

        <!-- PIE DE PÁGINA -->

        <footer class="footer">

            Statistics System © 2026 |
            Sistema de estadísticas de laboratorios clínicos

        </footer>

    </main>


<script>
document.addEventListener("DOMContentLoaded", function () {
    const programa = document.getElementById("programa");
    const asignatura = document.getElementById("asignatura");
    if (!programa || !asignatura) return;

    const opciones = Array.from(asignatura.querySelectorAll("option[data-programa-id]"));
    function actualizarAsignaturas() {
        const idPrograma = programa.selectedOptions[0]?.dataset.programaId || "";
        opciones.forEach(opcion => {
            opcion.hidden = !idPrograma || opcion.dataset.programaId !== idPrograma;
        });
        asignatura.value = "";
        asignatura.disabled = !idPrograma;
        const disponibles = opciones.some(op => op.dataset.programaId === idPrograma);
        asignatura.options[0].textContent = !idPrograma
            ? "Selecciona primero un programa académico"
            : (disponibles ? "Selecciona una asignatura" : "No hay asignaturas activas para este programa");
    }
    actualizarAsignaturas();
    programa.addEventListener("change", actualizarAsignaturas);
});
</script>

</body>
</html>
