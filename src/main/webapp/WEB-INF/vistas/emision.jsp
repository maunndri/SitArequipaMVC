<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIT Arequipa - Venta y emisión</title>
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
                <span class="sit-brand-subtitle">Módulo de Emisión de Tarjetas</span>
            </span>
        </a>
        <nav class="sit-nav">
            <a href="${pageContext.request.contextPath}/app/dashboard">Inicio</a>
            <a href="${pageContext.request.contextPath}/app/emision" class="activo">Emisión</a>
            <a href="${pageContext.request.contextPath}/app/recargas">Recargas</a>
            <a href="${pageContext.request.contextPath}/app/lector">Lector</a>
            <a href="${pageContext.request.contextPath}/app/tarjetas">Tarjetas</a>
        </nav>
    </div>
</header>

<div class="container">
    <div class="page-header">
        <div class="page-title-group">
            <h1><span class="title-accent"></span>Venta y Emisión de Tarjeta</h1>
            <p class="sub">Registre al pasajero titular y configure la tarjeta inteligente SIT.</p>
        </div>
        <a href="${pageContext.request.contextPath}/app/dashboard" class="link-volver">&larr; Volver al panel</a>
    </div>

    <c:if test="${not empty error}"><div class="alerta error"><c:out value="${error}"/></div></c:if>
    <c:if test="${not empty exito}"><div class="alerta ok"><c:out value="${exito}"/></div></c:if>

    <form action="${pageContext.request.contextPath}/app/emision" method="post" autocomplete="off">
        <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">

        <div class="form-section-title">1. Datos del Pasajero Titular</div>
        <div class="form-grid">
            <div>
                <label for="tipoDocumento">Tipo de documento</label>
                <select id="tipoDocumento" name="tipoDocumento">
                    <option value="DNI" ${param.tipoDocumento == 'DNI' ? 'selected' : ''}>DNI</option>
                    <option value="CE" ${param.tipoDocumento == 'CE' ? 'selected' : ''}>Carné de extranjería</option>
                </select>
            </div>
            <div>
                <label for="documento">Número de documento</label>
                <input id="documento" type="text" name="documento" value="<c:out value='${param.documento}'/>" placeholder="Ej. 72345678" maxlength="12" required>
            </div>
            <div class="form-col-full">
                <label for="nombres">Nombres</label>
                <input id="nombres" type="text" name="nombres" value="<c:out value='${param.nombres}'/>" placeholder="Ej. Juan Carlos" maxlength="100" required>
            </div>
            <div>
                <label for="apellidoPaterno">Apellido paterno</label>
                <input id="apellidoPaterno" type="text" name="apellidoPaterno" value="<c:out value='${param.apellidoPaterno}'/>" placeholder="Ej. Pérez" maxlength="50" required>
            </div>
            <div>
                <label for="apellidoMaterno">Apellido materno</label>
                <input id="apellidoMaterno" type="text" name="apellidoMaterno" value="<c:out value='${param.apellidoMaterno}'/>" placeholder="Ej. Quispe (opcional)" maxlength="50">
            </div>
            <div>
                <label for="email">Correo electrónico</label>
                <input id="email" type="email" name="email" value="<c:out value='${param.email}'/>" placeholder="Ej. usuario@correo.com (opcional)" maxlength="150">
            </div>
            <div>
                <label for="telefono">Teléfono</label>
                <input id="telefono" type="text" name="telefono" value="<c:out value='${param.telefono}'/>" placeholder="Ej. 987654321 (opcional)" maxlength="15">
            </div>
        </div>

        <div class="form-section-title">2. Configuración de la Tarjeta SIT</div>
        <div class="form-grid">
            <div class="form-col-full">
                <label for="numeroTarjeta">Código UID de la tarjeta</label>
                <div style="display: flex; gap: 10px; align-items: stretch;">
                    <input id="numeroTarjeta" type="text" name="numeroTarjeta" value="<c:out value='${not empty param.numeroTarjeta ? param.numeroTarjeta : uidSugerido}'/>" placeholder="Ej. SIT-100001" maxlength="30" style="flex: 1; font-family: Consolas, monospace; font-weight: 700; color: var(--sit-blue);" required>
                    <button type="button" id="btnGenerarUid" class="secundario" style="margin-top: 0; white-space: nowrap; padding: 0 16px;">🎲 Generar otro</button>
                </div>
                <small style="color: var(--text-muted); display: block; margin-top: 5px; font-size: 12px;">Código autogenerado por el sistema. Puedes cambiarlo o generar uno nuevo con el botón.</small>
            </div>
            <div>
                <label for="perfil">Perfil de tarifa</label>
                <select id="perfil" name="perfil">
                    <option value="GENERAL" ${empty param.perfil || param.perfil == 'GENERAL' ? 'selected' : ''}>General (S/ 1.30)</option>
                    <option value="UNIVERSITARIO" ${param.perfil == 'UNIVERSITARIO' ? 'selected' : ''}>Universitario (S/ 0.70)</option>
                    <option value="ESCOLAR" ${param.perfil == 'ESCOLAR' ? 'selected' : ''}>Escolar (S/ 0.50)</option>
                </select>
            </div>
            <div>
                <label for="montoInicial">Monto de carga inicial (S/)</label>
                <input id="montoInicial" type="text" name="montoInicial" value="<c:out value='${empty param.montoInicial ? "10.00" : param.montoInicial}'/>" maxlength="7" required>
            </div>
        </div>

        <div style="display: flex; justify-content: flex-end; margin-top: 8px;">
            <button type="submit" class="btn-naranja" style="padding: 12px 24px;">🪪 Registrar y emitir tarjeta</button>
        </div>
    </form>
</div>
<script src="${pageContext.request.contextPath}/js/emision.js"></script>
</body>
</html>
