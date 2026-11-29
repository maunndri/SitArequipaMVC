<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIT Arequipa - Monitoreo y Mantenimiento</title>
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
                <span class="sit-brand-subtitle">Observabilidad, Monitoreo APM y Mantenimiento 3-2-1</span>
            </span>
        </a>
        <div style="display: flex; align-items: center; gap: 12px;">
            <span class="user-pill">
                <span>👤 <c:out value="${nombreUsuario}"/></span>
                <span class="rol-tag"><c:out value="${rolUsuario}"/></span>
            </span>
            <a href="${pageContext.request.contextPath}/app/dashboard" class="volver" style="margin-bottom: 0;">← Centro de Control</a>
        </div>
    </div>
</header>

<div class="container">
    <div class="page-header">
        <div class="page-title-group">
            <h1><span class="title-accent"></span>Monitoreo APM, Salud del SO y Mantenimiento</h1>
            <p class="sub">Supervisión en tiempo real de JVM Heap, OS Health, bitácora MDC (logs/auditoria.log), Cron Jobs y respaldos SHA-256.</p>
        </div>
        <a href="${pageContext.request.contextPath}/app/monitoreo?formato=prometheus" class="btn-accion" target="_blank" rel="noopener">
            📈 Métricas Prometheus / Micrometer
        </a>
    </div>

    <c:if test="${not empty mensajeExito}">
        <div class="ok"><strong>Operación Exitosa:</strong> <c:out value="${mensajeExito}"/></div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="error"><c:out value="${error}"/></div>
    </c:if>

    <!-- 1. TARJETAS DE SALUD JVM, SO Y HEARTBEAT -->
    <div class="tarifas-strip">
        <div class="tarifa-pill">
            <small>Memoria Heap JVM (<c:out value="${metricasJvm.parametrosRecomendadosJvm()}"/>)</small>
            <strong><c:out value="${metricasJvm.heapUsadoMB()}"/> MB / <c:out value="${metricasJvm.heapMaximoMB()}"/> MB (<c:out value="${metricasJvm.porcentajeUsoHeap()}"/>%)</strong>
        </div>
        <div class="tarifa-pill">
            <small>Hilos Activos &amp; Garbage Collector</small>
            <strong><c:out value="${metricasJvm.hilosActivos()}"/> hilos | GC: <c:out value="${metricasJvm.recoleccionesGc()}"/> (<c:out value="${metricasJvm.tiempoPausaGcMs()}"/> ms)</strong>
        </div>
        <div class="tarifa-pill">
            <small>Salud SO (<c:out value="${saludSo.nombreSo()}"/> - <c:out value="${saludSo.nucleosCpu()}"/> núcleos)</small>
            <strong>CPU: <c:out value="${saludSo.cargaCpuSistemaPorcentaje()}"/>% | Disco Libre: <c:out value="${saludSo.discoLibreGB()}"/> GB</strong>
        </div>
        <div class="tarifa-pill">
            <small>Heartbeat BD &amp; Latencia HTTP</small>
            <strong style="color: var(--sit-green-dark);">ACTIVO (<c:out value="${heartbeat.latenciaMs()}"/> ms) | Err: <c:out value="${tasaErroresPct}"/>%</strong>
        </div>
    </div>

    <!-- 2. ACCIONES DE MANTENIMIENTO PREVENTIVO Y RESPALDO 3-2-1 CON SHA-256 -->
    <div class="card" style="margin-bottom: 22px;">
        <h2 style="margin-top: 0; font-size: 18px;">Acciones de Mantenimiento Preventivo y Respaldo (Regla 3-2-1)</h2>
        <p class="sub">Ejecución manual o programada vía Cron Job de respaldos verificados con SHA-256, limpieza de temporales (/tmp) y Heartbeat.</p>
        <div style="display: flex; gap: 12px; flex-wrap: wrap; margin-top: 12px;">
            <form action="${pageContext.request.contextPath}/app/monitoreo" method="post" style="margin: 0;">
                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="tarea" value="respaldo">
                <button type="submit" style="margin-top: 0;">💾 Generar Respaldo SQL + Código SHA-256</button>
            </form>
            <form action="${pageContext.request.contextPath}/app/monitoreo" method="post" style="margin: 0;">
                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="tarea" value="limpiar_tmp">
                <button type="submit" class="secundario" style="margin-top: 0;">🧹 Depurar Archivos Temporales (/tmp)</button>
            </form>
            <form action="${pageContext.request.contextPath}/app/monitoreo" method="post" style="margin: 0;">
                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="tarea" value="heartbeat">
                <button type="submit" class="secundario" style="margin-top: 0;">💓 Verificar Estado (Heartbeat BD)</button>
            </form>
        </div>
    </div>

    <!-- 3. AUDITORÍA DE SCRIPTS DE MANTENIMIENTO Y SU INTEGRIDAD SHA-256 -->
    <div class="table-card" style="margin-bottom: 22px;">
        <div style="padding: 16px 18px 8px 18px;">
            <h2 style="margin: 0; font-size: 17px;">Scripts de Automatización, Cron Jobs y Verificación de Integridad SHA-256</h2>
        </div>
        <div class="table-wrapper">
            <table>
                <thead>
                <tr>
                    <th>Script / Archivo</th>
                    <th>Entorno</th>
                    <th>Función en el Plan de Mantenimiento</th>
                    <th>Estado</th>
                    <th>Código de Verificación SHA-256</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="sc" items="${scriptsMantenimiento}">
                    <tr>
                        <td class="uid"><c:out value="${sc.nombre()}"/></td>
                        <td><c:out value="${sc.tipo()}"/></td>
                        <td><c:out value="${sc.proposito()}"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${sc.presente()}">
                                    <span class="badge badge-activa">VERIFICADO</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge badge-bloqueada">PENDIENTE</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td style="font-family: Consolas, monospace; font-size: 11px;"><c:out value="${sc.sha256()}"/></td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>

    <!-- 4. BITÁCORA DE AUDITORÍA EN PRODUCCIÓN (logs/auditoria.log) CON CONTEXTO MDC -->
    <div class="table-card">
        <div style="padding: 16px 18px 8px 18px;">
            <h2 style="margin: 0; font-size: 17px;">Bitácora Estructurada con Contexto MDC (logs/auditoria.log - OWASP Zero-Leak)</h2>
        </div>
        <div class="table-wrapper">
            <table>
                <thead>
                <tr>
                    <th>Fecha y Hora</th>
                    <th>ID Transacción (MDC txId)</th>
                    <th>Nivel</th>
                    <th>Usuario / Rol</th>
                    <th>IP Origen</th>
                    <th>Acción</th>
                    <th>Detalle Auditado</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="ev" items="${eventosAuditoria}">
                    <tr>
                        <td><c:out value="${ev.fechaHora()}"/></td>
                        <td class="uid"><c:out value="${ev.txId()}"/></td>
                        <td><span class="badge badge-activa"><c:out value="${ev.nivel()}"/></span></td>
                        <td><c:out value="${ev.usuario()}"/> (<c:out value="${ev.rol()}"/>)</td>
                        <td><c:out value="${ev.ip()}"/></td>
                        <td><strong><c:out value="${ev.accion()}"/></strong></td>
                        <td><c:out value="${ev.detalle()}"/></td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>
