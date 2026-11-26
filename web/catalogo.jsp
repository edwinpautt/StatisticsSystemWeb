<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*,model.Programa"%>
<%
if(session.getAttribute("usuario")==null || !"ADMINISTRADOR".equalsIgnoreCase(String.valueOf(session.getAttribute("rol")))){response.sendRedirect("index.jsp");return;}
String m=(String)request.getAttribute("modulo");
Map<String,String> titulos=Map.of("asignaturas","Asignaturas","docentes","Docentes","areas","Áreas de laboratorio","horarios","Horarios");
String titulo=titulos.getOrDefault(m,"Catálogo");
List<Map<String,Object>> filas=(List<Map<String,Object>>)request.getAttribute("filas");
List<Programa> programas=(List<Programa>)request.getAttribute("programas");

%>
<!DOCTYPE html><html lang="es"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title><%=titulo%> | Statistics System</title><link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
<style>
.contenido-catalogo{max-width:1150px;margin:35px auto;padding:0 24px}.tarjeta-catalogo{background:#fff;border:1px solid #e1e8ef;border-radius:12px;padding:24px;margin-bottom:22px}.grid-catalogo{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:16px}.grid-catalogo label{display:block;font-weight:600;margin-bottom:7px}.grid-catalogo input,.grid-catalogo select{width:100%;padding:12px;border:1px solid #d8e1ea;border-radius:7px}.tabla-wrap{overflow:auto}table{width:100%;border-collapse:collapse}th,td{padding:12px;text-align:left;border-bottom:1px solid #e8edf2}th{background:#f4f7fa}.acciones{display:flex;gap:8px;align-items:center}.acciones button{border:0;border-radius:6px;padding:8px 11px;cursor:pointer}.estado-activo{color:#14845c;font-weight:bold}.estado-inactivo{color:#a15a22;font-weight:bold}@media(max-width:650px){.grid-catalogo{grid-template-columns:1fr}}
</style></head><body>
<main class="contenido-catalogo">
<header class="topbar"><div><h1><%=titulo%></h1><p>Administración de información académica y de laboratorios</p></div><a href="configuracion.jsp">← Configuración</a></header>
<%if("1".equals(request.getParameter("ok"))){%><div class="alerta alerta-exito">Información guardada correctamente.</div><%}%>
<%if(request.getParameter("error")!=null){%><div class="alerta alerta-error"><%=request.getParameter("error")%></div><%}%>
<section class="tarjeta-catalogo"><h2>Registrar <%=titulo.toLowerCase()%></h2>
<form method="post" action="${pageContext.request.contextPath}/CatalogoServlet?modulo=<%=m%>">
<input type="hidden" name="id" value="">
<div class="grid-catalogo">
<div><label>Nombre *</label><input name="nombre" maxlength="150" required></div>
<%if("asignaturas".equals(m)){%><div><label>Programa académico *</label><select name="programa_id" required><option value="">Selecciona un programa</option><%if(programas!=null)for(Programa p:programas){%><option value="<%=p.getId()%>"><%=p.getNombre()%></option><%}%></select></div><%}%>
<%if("areas".equals(m)||"asignaturas".equals(m)){%><div><label>Descripción</label><input name="descripcion" maxlength="255"></div><%}%>
<%if("horarios".equals(m)){%><div><label>Hora de inicio *</label><input type="time" name="hora_inicio" required></div><div><label>Hora de finalización *</label><input type="time" name="hora_fin" required></div><%}%>
</div><div style="margin-top:18px"><button class="boton-principal" type="submit">Guardar</button></div></form></section>
<section class="tarjeta-catalogo"><h2>Registros existentes</h2><div class="tabla-wrap"><table><thead><tr><th>ID</th><th>Nombre</th>
<%if("asignaturas".equals(m)){%><th>Programa ID</th><%}%><%if("horarios".equals(m)){%><th>Inicio</th><th>Fin</th><%}%><th>Estado</th><th>Acción</th></tr></thead><tbody>
<%if(filas!=null)for(Map<String,Object> f:filas){String estado=String.valueOf(f.get("estado"));%><tr><td><%=f.get("id")%></td><td><%=f.get("nombre")%></td>
<%if("asignaturas".equals(m)){%><td><%=f.get("programa_id")%></td><%}%><%if("horarios".equals(m)){%><td><%=f.get("hora_inicio")%></td><td><%=f.get("hora_fin")%></td><%}%><td class="<%="ACTIVO".equals(estado)?"estado-activo":"estado-inactivo"%>"><%=estado%></td><td><form method="post" action="${pageContext.request.contextPath}/CatalogoServlet?modulo=<%=m%>" class="acciones"><input type="hidden" name="accion" value="estado"><input type="hidden" name="id" value="<%=f.get("id")%>"><input type="hidden" name="estado" value="<%="ACTIVO".equals(estado)?"INACTIVO":"ACTIVO"%>"><button type="submit"><%="ACTIVO".equals(estado)?"Desactivar":"Activar"%></button></form>
<details><summary>Editar</summary><form method="post" action="${pageContext.request.contextPath}/CatalogoServlet?modulo=<%=m%>">
<input type="hidden" name="id" value="<%=f.get("id")%>">
<label>Nombre</label><input name="nombre" value="<%=f.get("nombre")%>" required>
<%if("asignaturas".equals(m)){%><label>Programa</label><select name="programa_id" required><%if(programas!=null)for(Programa pr:programas){%><option value="<%=pr.getId()%>" <%=String.valueOf(f.get("programa_id")).equals(String.valueOf(pr.getId()))?"selected":""%>><%=pr.getNombre()%></option><%}%></select><label>Descripción</label><input name="descripcion" value="<%=f.get("descripcion")%>"><%}%>
<%if("areas".equals(m)){%><label>Descripción</label><input name="descripcion" value="<%=f.get("descripcion")%>"><%}%>
<%if("horarios".equals(m)){%><label>Inicio</label><input type="time" name="hora_inicio" value="<%=String.valueOf(f.get("hora_inicio")).substring(0,5)%>" required><label>Fin</label><input type="time" name="hora_fin" value="<%=String.valueOf(f.get("hora_fin")).substring(0,5)%>" required><%}%>
<button type="submit">Actualizar</button></form></details></td></tr><%}%>
</tbody></table></div></section>
</main></body></html>
