<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIT Arequipa - Tarjetas activas</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
</head>
<body>
<header class="sit-header">
    <div class="sit-header-inner">
        <a href="${pageContext.request.contextPath}/app/dashboard" class="sit-brand">
            <img src="${pageContext.request.contextPath}/img/logo-sit.png" alt="SIT Arequipa" class="logo-dashboard" height="54" width="96">
            <span class="sit-brand-divider"></span>
            <span class="sit-brand-text">
                <span class="sit-brand-title">Sistema Integrado de Transporte</span>
                <span class="sit-brand-subtitle">Padrón de Tarjetas y Pasajeros</span>
            </span>
        </a>
        <nav class="sit-nav">
            <a href="${pageContext.request.contextPath}/app/dashboard">Inicio</a>
            <a href="${pageContext.request.contextPath}/app/emision">Emisión</a>
            <a href="${pageContext.request.contextPath}/app/recargas">Recargas</a>
            <a href="${pageContext.request.contextPath}/app/lector">Lector</a>
            <a href="${pageContext.request.contextPath}/app/tarjetas" class="activo">Tarjetas</a>
        </nav>
    </div>
</header>

<div class="container wide">
    <div class="page-header">
        <div class="page-title-group">
            <h1><span class="title-accent"></span>Tarjetas Activas y Pasajeros</h1>
            <p class="sub">Consulta de tarjetas emitidas vinculadas a sus respectivos usuarios titulares.</p>
        </div>
        <div style="display: flex; gap: 8px; flex-wrap: wrap; align-items: center;">
            <a href="${pageContext.request.contextPath}/app/dashboard" class="link-volver">&larr; Inicio</a>
            <a href="${pageContext.request.contextPath}/app/reporte" class="btn-accion primario-azul">📊 Exportar Excel (POI)</a>
            <a href="${pageContext.request.contextPath}/app/emision" class="btn-accion primario-naranja">+ Emitir nueva</a>
        </div>
    </div>

    <div class="buscador-wrap">
        <span style="font-size: 13.5px; font-weight: 600; color: var(--text-secondary);">Filtrado rápido del padrón SIT</span>
        <input type="text" id="filtroTarjetas" placeholder="🔍 Buscar por UID, nombre o DNI...">
    </div>

    <c:choose>
        <c:when test="${empty tarjetas}">
            <div class="alerta" style="background: var(--bg-subtle); border: 1.5px dashed var(--border-color); text-align: center; color: var(--text-muted); padding: 28px;">
                No hay tarjetas registradas aún.<br><br>
                <a href="${pageContext.request.contextPath}/app/emision" class="btn-accion primario-naranja">Emitir la primera tarjeta</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="table-wrap">
                <table id="tablaTarjetas">
                    <thead>
                        <tr>
                            <th>Código UID</th>
                            <th>Pasajero (Titular)</th>
                            <th>Documento</th>
                            <th>Perfil</th>
                            <th>Saldo Actual</th>
                            <th>Estado</th>
                            <th>Fecha Emisión</th>
                            <th style="text-align: right;">Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="t" items="${tarjetas}">
                            <tr>
                                <td>
                                    <span class="uid-chip"><c:out value="${t.numero()}"/></span>
                                </td>
                                <td>
                                    <strong style="color: var(--text-main);"><c:out value="${t.nombrePasajero()}"/></strong>
                                    <c:if test="${t.email() ne '-'}">
                                        <br><small style="color: var(--text-muted);"><c:out value="${t.email()}"/></small>
                                    </c:if>
                                </td>
                                <td style="font-weight: 500; color: var(--text-secondary);">
                                    <c:out value="${t.tipoDocumento()}"/>: <c:out value="${t.documento()}"/>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${t.perfil() eq 'UNIVERSITARIO'}">
                                            <span class="badge universitario">Universitario</span>
                                        </c:when>
                                        <c:when test="${t.perfil() eq 'ESCOLAR'}">
                                            <span class="badge escolar">Escolar</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge general">General</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <span class="saldo-positivo">S/ <c:out value="${t.saldo()}"/></span>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${t.estado() eq 'ACTIVA'}">
                                            <span class="badge activa">ACTIVA</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bloqueada"><c:out value="${t.estado()}"/></span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td style="color: var(--text-muted); font-size: 12.5px;">
                                    <c:out value="${t.fechaEmision()}"/>
                                </td>
                                <td style="text-align: right; white-space: nowrap;">
                                    <a href="${pageContext.request.contextPath}/app/recargas" class="btn-accion">💳 Recargar</a>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script src="${pageContext.request.contextPath}/js/tarjetas.js"></script>
</body>
</html>
