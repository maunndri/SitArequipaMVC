<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIT Arequipa - Ingresar</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
</head>
<body>
<div class="login-shell">
    <div class="container narrow">
        <div class="logo-login-wrap">
            <img src="${pageContext.request.contextPath}/img/logo-sit.png" alt="SIT Arequipa" class="logo-login" width="240" height="135">
            <span class="login-tag">Portal de Gestión y Recaudo</span>
        </div>
        <h1 style="text-align: center; font-size: 20px;">Acceso al Sistema</h1>
        <p class="sub" style="text-align: center; margin-bottom: 18px;">Ingrese sus credenciales operativas del SIT Arequipa</p>
        <c:if test="${not empty error}"><div class="alerta error"><c:out value="${error}"/></div></c:if>
        <form action="${pageContext.request.contextPath}/login" method="post" autocomplete="off">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
            <label for="username">Usuario</label>
            <input id="username" type="text" name="username" placeholder="Ej. admin u operador1" maxlength="50" required autofocus>
            <label for="password">Contraseña</label>
            <input id="password" type="password" name="password" placeholder="••••••••" maxlength="100" required>
            <button type="submit" style="width: 100%; margin-top: 22px; padding: 12px;">Ingresar al Centro de Control</button>
        </form>
    </div>
</div>
</body>
</html>
