

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="dao.ReporteDAO,java.util.Map"%>

<%
    // Recuperar información del usuario autenticado.
    String nombreUsuario = (String) session.getAttribute("nombre");
    String rolUsuario = (String) session.getAttribute("rol");

    // Si no existe una sesión, regresar al login.
    if (nombreUsuario == null || rolUsuario == null) {
        response.sendRedirect(
            request.getContextPath() + "/login.jsp"
        );
        return;
    }

    String inicial = nombreUsuario.substring(0, 1).toUpperCase();
    boolean esAdministrador = "ADMINISTRADOR".equals(rolUsuario);

    // Indicadores del panel principal consultados directamente desde MySQL.
    ReporteDAO dashboardDAO = new ReporteDAO();
    Map<String, Integer> indicadoresPanel =
            dashboardDAO.obtenerIndicadores(null, null, null, null);
    Map<String, Long> tiempoPanel =
            dashboardDAO.obtenerMetricasTiempo(null, null, null, null);

    int totalRegistros = indicadoresPanel.getOrDefault("total", 0);
    int areasUtilizadas = indicadoresPanel.getOrDefault("areas", 0);
    int participacionesEstudiantes = indicadoresPanel.getOrDefault("estudiantes", 0);
    long minutosUso = tiempoPanel.getOrDefault("minutosOcupados", 0L);
    long horasUso = minutosUso / 60;
    long minutosRestantes = minutosUso % 60;
%>

<!DOCTYPE html>
<html lang="es">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Statistics System | Panel principal</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/estilos.css">

</head>

<body>

    <!-- MENÚ LATERAL -->
    <aside class="sidebar">

        <div class="logo-icon">
            <img src="${pageContext.request.contextPath}/img/logo.png"
                 alt="Logo Statistics System">
        </div>

        <div class="menu-titulo">MENÚ PRINCIPAL</div>

        <nav class="navegacion">

            <a href="index.jsp" class="nav-link activo">
                <span>▦</span> Panel principal
            </a>

            <a href="RegistroServlet?vista=registro" class="nav-link">
                <span>＋</span> Registrar uso
            </a>

            <a href="RegistroServlet" class="nav-link">
                <span>▤</span> Consultar registros
            </a>

            <a href="ReporteServlet" class="nav-link">
                <span>▥</span> Reportes
            </a>

            <% if (esAdministrador) { %>

                <a href="configuracion.jsp" class="nav-link">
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


        <!-- BARRA SUPERIOR -->
        <header class="topbar">

            <div class="usuario-sesion">

                <div class="avatar">
                    <%= inicial %>
                </div>

                <div class="datos-usuario">

                    <strong>
                        <%= nombreUsuario %>
                    </strong>

                    <span>
                        <%= esAdministrador ? "Administrador" : "Usuario" %>
                    </span>

                </div>

                <form action="${pageContext.request.contextPath}/LogoutServlet"
                      method="POST"
                      id="formCerrarSesion">

                    <button type="submit" class="btn-cerrar">
                        ⏻ Cerrar sesión
                    </button>

                </form>

            </div>

        </header>


        <!-- BIENVENIDA -->
        <section class="bienvenida">

            <div>

                <span class="etiqueta">
                    PLATAFORMA DE GESTIÓN
                </span>

                <h2>Bienvenido a Statistics System</h2>

                <p>
                    Administra, consulta y analiza la información
                    relacionada con el uso de los laboratorios
                    de simulación clínica.
                </p>

            </div>

            <div class="bienvenida-icono">
                📊
            </div>

        </section>


        <!-- INDICADORES GENERALES -->
        <section class="seccion">

            <div class="seccion-encabezado">

                <div>
                    <h2>Resumen del sistema</h2>
                    <p>Indicadores generales de gestión</p>
                </div>

            </div>

            <div class="indicadores">

                <article class="indicador">

                    <div class="indicador-icono azul">▤</div>

                    <div>
                        <span>Registros</span>
                        <h3><%= totalRegistros %></h3>
                        <small>Total de actividades registradas</small>
                    </div>

                </article>


                <article class="indicador">

                    <div class="indicador-icono verde">⌂</div>

                    <div>
                        <span>Laboratorios</span>
                        <h3><%= areasUtilizadas %></h3>
                        <small>Áreas con actividades registradas</small>
                    </div>

                </article>


                <article class="indicador">

                    <div class="indicador-icono naranja">◷</div>

                    <div>
                        <span>Horas de uso</span>
                        <h3><%= horasUso %> h <%= String.format("%02d", minutosRestantes) %> min</h3>
                        <small>Tiempo total de actividades registradas</small>
                    </div>

                </article>


                <article class="indicador">

                    <div class="indicador-icono morado">▧</div>

                    <div>
                        <span>Participaciones</span>
                        <h3><%= participacionesEstudiantes %></h3>
                        <small>Estudiantes registrados en las actividades</small>
                    </div>

                </article>

            </div>

        </section>


        <!-- MÓDULOS DEL SISTEMA -->
        <section class="seccion">

            <div class="seccion-encabezado">

                <div>
                    <h2>Módulos del sistema</h2>
                    <p>Selecciona el módulo que deseas utilizar</p>
                </div>

            </div>


            <div class="modulos">


                <article class="modulo">

                    <div class="modulo-icono azul">＋</div>

                    <h3>Registrar uso</h3>

                    <p>
                        Registra las actividades realizadas en los
                        laboratorios, incluyendo programas,
                        asignaturas, docentes y horarios.
                    </p>

                    <a href="RegistroServlet?vista=registro">
                        Ingresar al módulo →
                    </a>

                </article>


                <article class="modulo">

                    <div class="modulo-icono verde">▤</div>

                    <h3>Consultar registros</h3>

                    <p>
                        Consulta y administra la información
                        almacenada en la base de datos.
                    </p>

                    <a href="RegistroServlet">
                        Ingresar al módulo →
                    </a>

                </article>


                <article class="modulo">

                    <div class="modulo-icono naranja">▥</div>

                    <h3>Reportes y estadísticas</h3>

                    <p>
                        Consulta información estadística sobre
                        la utilización de los laboratorios.
                    </p>

                    <a href="ReporteServlet">
                        Ingresar al módulo →
                    </a>

                </article>


                <% if (esAdministrador) { %>

                    <article class="modulo">

                        <div class="modulo-icono morado">⚙</div>

                        <h3>Configuración</h3>

                        <p>
                            Gestiona las opciones y parámetros
                            generales de la plataforma.
                        </p>

                        <a href="configuracion.jsp">
                            Ingresar al módulo →
                        </a>

                    </article>

                <% } %>


            </div>

        </section>


        <!-- PIE DE PÁGINA -->
        <footer class="footer">

            Statistics System © 2026 |
            Sistema de estadísticas de laboratorios clínicos

        </footer>

    </main>

    <!-- Confirmación de cierre de sesión con diseño integrado -->
    <div id="modalCerrarSesion" class="modal-confirmacion" aria-hidden="true">
        <div class="modal-confirmacion-contenido" role="dialog" aria-modal="true"
             aria-labelledby="tituloCerrarSesion">
            <h2 id="tituloCerrarSesion">Cerrar sesión</h2>
            <p>¿Deseas cerrar tu sesión?</p>
            <div class="modal-confirmacion-acciones">
                <button type="button" class="boton-secundario" id="cancelarCerrarSesion">Cancelar</button>
                <button type="button" class="boton-principal" id="confirmarCerrarSesion">Cerrar sesión</button>
            </div>
        </div>
    </div>
    <style>
        .modal-confirmacion { display:none; position:fixed; inset:0; z-index:9999;
            background:rgba(20,39,58,.48); align-items:center; justify-content:center; padding:20px; }
        .modal-confirmacion.visible { display:flex; }
        .modal-confirmacion-contenido { width:min(420px,100%); background:#fff; border-radius:14px;
            padding:26px; box-shadow:0 18px 55px rgba(0,0,0,.22); }
        .modal-confirmacion-contenido h2 { margin:0 0 10px; color:#245778; font-size:20px; }
        .modal-confirmacion-contenido p { color:#64748b; margin:0 0 24px; }
        .modal-confirmacion-acciones { display:flex; justify-content:flex-end; gap:10px; }
    </style>
    <script>
        (function () {
            const form = document.getElementById('formCerrarSesion');
            const modal = document.getElementById('modalCerrarSesion');
            const cancelar = document.getElementById('cancelarCerrarSesion');
            const confirmar = document.getElementById('confirmarCerrarSesion');
            if (!form || !modal) return;
            form.addEventListener('submit', function (e) {
                e.preventDefault();
                modal.classList.add('visible');
                modal.setAttribute('aria-hidden', 'false');
            });
            cancelar.addEventListener('click', function () {
                modal.classList.remove('visible');
                modal.setAttribute('aria-hidden', 'true');
            });
            confirmar.addEventListener('click', function () {
                form.submit();
            });
            modal.addEventListener('click', function (e) {
                if (e.target === modal) cancelar.click();
            });
        })();
    </script>

</body>
</html>
