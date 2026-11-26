
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="model.Programa"%>

<%!
    private String escapar(String texto) {
        if (texto == null) return "";
        return texto.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    String rol = (String) session.getAttribute("rol");

    if (session.getAttribute("usuario") == null ||
        !"ADMINISTRADOR".equalsIgnoreCase(rol)) {
        response.sendError(403, "Acceso exclusivo para administradores.");
        return;
    }

    List<Programa> programas =
        (List<Programa>) request.getAttribute("programas");

    Programa editar =
        (Programa) request.getAttribute("programaEditar");

    String mensaje = request.getParameter("mensaje");
    String cp = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Programas académicos | Statistics System</title>

    <style>
        * { box-sizing: border-box; }

        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background: #f4f7fa;
            color: #263445;
        }

        header {
            background: linear-gradient(110deg, #20547c, #18a5a5);
            color: white;
            padding: 26px 4%;
        }

        header h1 { margin: 0 0 7px; font-size: 25px; }
        header p { margin: 0; font-size: 14px; }

        main {
            width: 92%;
            max-width: 1200px;
            margin: 28px auto;
        }

        .top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
            margin-bottom: 20px;
        }

        a {
            color: #287dbb;
            text-decoration: none;
            font-weight: bold;
        }

        .panel {
            background: white;
            border: 1px solid #e1e8ef;
            border-radius: 10px;
            padding: 22px;
            margin-bottom: 22px;
        }

        h2 { font-size: 19px; margin: 0 0 16px; }

        .grid {
            display: grid;
            grid-template-columns: minmax(260px, .8fr) minmax(350px, 1.5fr);
            gap: 22px;
        }

        label {
            display: block;
            font-size: 13px;
            font-weight: bold;
            margin: 13px 0 6px;
        }

        input, textarea, select {
            width: 100%;
            padding: 11px;
            border: 1px solid #ccd6e0;
            border-radius: 6px;
            font: 14px Arial;
            background: white;
        }

        textarea { resize: vertical; min-height: 78px; }

        .btn {
            border: 0;
            border-radius: 6px;
            padding: 11px 15px;
            background: #3988dc;
            color: white;
            font-weight: bold;
            cursor: pointer;
            display: inline-block;
            margin-top: 14px;
        }

        .btn:hover { background: #246fae; }

        .btn-sec {
            background: #e9edf2;
            color: #435466;
        }

        .notice {
            background: #e8f7f7;
            border-left: 4px solid #45bdbe;
            padding: 12px 14px;
            border-radius: 5px;
            margin-bottom: 18px;
        }

        table { width: 100%; border-collapse: collapse; font-size: 13px; }

        th, td {
            text-align: left;
            padding: 12px 9px;
            border-bottom: 1px solid #e8edf2;
        }

        th { color: #526579; background: #f8fafc; }

        .estado { font-weight: bold; }
        .activo { color: #16865d; }
        .inactivo { color: #a45c25; }

        .acciones {
            display: flex;
            gap: 8px;
            align-items: center;
            flex-wrap: wrap;
        }

        .acciones form { margin: 0; }
        .empty { padding: 25px; text-align: center; color: #78899b; }

        @media(max-width: 800px) {
            .grid { grid-template-columns: 1fr; }
            .panel { padding: 16px; }
            table { min-width: 650px; }
            .tabla { overflow-x: auto; }
        }
    </style>
</head>

<body>

<header>
    <h1>Statistics System</h1>
    <p>Gestión de programas académicos</p>
</header>

<main>

    <div class="top">
        <a href="<%=cp%>/configuracion.jsp">← Volver a configuración</a>
        <a href="<%=cp%>/index.jsp">Panel principal</a>
    </div>

    <% if (mensaje != null && !mensaje.trim().isEmpty()) { %>
        <div class="notice"><%=escapar(mensaje)%></div>
    <% } %>

    <div class="grid">

        <section class="panel">

            <h2><%= editar == null ? "Registrar programa" : "Editar programa" %></h2>

            <form method="post" action="<%=cp%>/ProgramasServlet">

                <input type="hidden" name="accion"
                       value="<%= editar == null ? "crear" : "actualizar" %>">

                <% if (editar != null) { %>
                    <input type="hidden" name="id" value="<%=editar.getId()%>">
                <% } %>

                <label for="nombre">Nombre del programa *</label>

                <input
                    type="text"
                    id="nombre"
                    name="nombre"
                    maxlength="150"
                    required
                    value="<%= editar == null ? "" : escapar(editar.getNombre()) %>"
                    placeholder="Ej. Medicina"
                >

                <label for="descripcion">Descripción</label>

                <textarea
                    id="descripcion"
                    name="descripcion"
                    maxlength="255"
                    placeholder="Descripción breve del programa"
                ><%= editar == null ? "" : escapar(editar.getDescripcion()) %></textarea>

                <label for="estado">Estado</label>

                <select id="estado" name="estado">
                    <option value="ACTIVO"
                        <%= editar == null || "ACTIVO".equals(editar.getEstado()) ? "selected" : "" %>>
                        Activo
                    </option>

                    <option value="INACTIVO"
                        <%= editar != null && "INACTIVO".equals(editar.getEstado()) ? "selected" : "" %>>
                        Inactivo
                    </option>
                </select>

                <button class="btn" type="submit">
                    <%= editar == null ? "Guardar programa" : "Actualizar programa" %>
                </button>

                <% if (editar != null) { %>
                    <a class="btn btn-sec" href="<%=cp%>/ProgramasServlet">
                        Cancelar
                    </a>
                <% } %>

            </form>
        </section>

        <section class="panel">

            <h2>Programas registrados</h2>

            <% if (programas == null || programas.isEmpty()) { %>

                <div class="empty">
                    Todavía no hay programas académicos registrados.
                </div>

            <% } else { %>

                <div class="tabla">
                    <table>
                        <thead>
                            <tr>
                                <th>Nombre</th>
                                <th>Descripción</th>
                                <th>Estado</th>
                                <th>Acciones</th>
                            </tr>
                        </thead>

                        <tbody>

                            <% for (Programa p : programas) {
                                boolean activo = "ACTIVO".equals(p.getEstado());
                            %>

                                <tr>
                                    <td><strong><%=escapar(p.getNombre())%></strong></td>

                                    <td>
                                        <%= p.getDescripcion() == null ||
                                            p.getDescripcion().isEmpty()
                                            ? "—" : escapar(p.getDescripcion()) %>
                                    </td>

                                    <td class="estado <%=activo ? "activo" : "inactivo"%>">
                                        <%=escapar(p.getEstado())%>
                                    </td>

                                    <td>
                                        <div class="acciones">

                                            <a href="<%=cp%>/ProgramasServlet?accion=editar&id=<%=p.getId()%>">
                                                Editar
                                            </a>

                                            <form method="post" action="<%=cp%>/ProgramasServlet">

                                                <input type="hidden" name="accion" value="estado">
                                                <input type="hidden" name="id" value="<%=p.getId()%>">

                                                <input type="hidden" name="estado"
                                                       value="<%=activo ? "INACTIVO" : "ACTIVO"%>">

                                                <button class="btn btn-sec" type="submit">
                                                    <%=activo ? "Desactivar" : "Activar"%>
                                                </button>

                                            </form>

                                        </div>
                                    </td>
                                </tr>

                            <% } %>

                        </tbody>
                    </table>
                </div>

            <% } %>

        </section>

    </div>

</main>

</body>
</html>
