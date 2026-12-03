--/Universidad Nacional de La Matanza
--/Bases de Datos Aplicadas - Comision 02

--/Grupo 7 - Integrantes:
--Almiron, Luca
--Figueroa, Santiago
--Ruarte, Fidel
--Villalba, Leandro

--/Fecha: 29/11/2026

--Entrega 8: Seguridad y Respaldo - Test de permisos del usuario usr_cuerpotecnico (rol_CuerpoTecnico)
--Ejecutar como sa/dbo. Usa EXECUTE AS USER para probar permisos efectivos.

USE MUNDIAL;
GO

EXECUTE AS USER = 'usr_cuerpotecnico';
GO

PRINT '--- usr_cuerpotecnico: PRUEBAS QUE DEBEN PERMITIRSE ---';
GO

BEGIN TRY
    SELECT TOP 1 IdSeleccion FROM equipos.Seleccion;
    PRINT 'PERMITIDO OK: SELECT en equipos.Seleccion';
END TRY
BEGIN CATCH
    PRINT 'DENEGADO (inesperado): SELECT en equipos.Seleccion -> ' + ERROR_MESSAGE();
END CATCH;
GO

BEGIN TRY
    SELECT TOP 1 IdPartido FROM partidos.Partido;
    PRINT 'PERMITIDO OK: SELECT en partidos.Partido';
END TRY
BEGIN CATCH
    PRINT 'DENEGADO (inesperado): SELECT en partidos.Partido -> ' + ERROR_MESSAGE();
END CATCH;
GO

-- Cambio de convocatoria (médico/DT gestiona lesiones)
BEGIN TRY
    EXEC SPTRANS.uspCambioConvocatoria_Registrar @seleccion = -1, @egreso = -1, @ingreso = -1, @fecha = '2026-01-01', @motivo = 'Prueba';
    PRINT 'PERMITIDO OK: EXECUTE en SPTRANS.uspCambioConvocatoria_Registrar';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO (inesperado): EXECUTE en SPTRANS.uspCambioConvocatoria_Registrar -> ' + ERROR_MESSAGE();
    ELSE
        PRINT 'PERMITIDO OK: EXECUTE en SPTRANS.uspCambioConvocatoria_Registrar';
END CATCH;
GO

-- Alineación (DT arma la formación)
BEGIN TRY
    EXEC SP.uspAlineacion_Registrar @IdPartido = -1, @IdJugador = -1, @Rol = 'Titular', @PosicionCancha = 'DEL', @Esquema = '4-3-3';
    PRINT 'PERMITIDO OK: EXECUTE en SP.uspAlineacion_Registrar';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO (inesperado): EXECUTE en SP.uspAlineacion_Registrar -> ' + ERROR_MESSAGE();
    ELSE
        PRINT 'PERMITIDO OK: EXECUTE en SP.uspAlineacion_Registrar';
END CATCH;
GO

PRINT '--- usr_cuerpotecnico: PRUEBAS QUE DEBEN DENEGARSE ---';
GO

-- No eventos de partido (goles, tarjetas, sustituciones = árbitro/oficial)
BEGIN TRY
    EXEC SPTRANS.uspGol_Registrar @IdPartido = 1, @IdJugador = 1, @Minuto = 10, @TipoGol = 'Normal';
    PRINT 'PERMITIDO (inesperado): EXECUTE en SPTRANS.uspGol_Registrar';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO OK: SPTRANS.uspGol_Registrar no permitido';
    ELSE
        PRINT 'DENEGADO OK (error ' + CAST(ERROR_NUMBER() AS VARCHAR) + '): ' + ERROR_MESSAGE();
END CATCH;
GO

BEGIN TRY
    EXEC SPTRANS.uspAmonestacion_Registrar @IdPartido = 1, @IdJugador = 1, @Minuto = 10, @TipoAmonestacion = 'Amarilla';
    PRINT 'PERMITIDO (inesperado): EXECUTE en SPTRANS.uspAmonestacion_Registrar';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO OK: SPTRANS.uspAmonestacion_Registrar no permitido';
    ELSE
        PRINT 'DENEGADO OK (error ' + CAST(ERROR_NUMBER() AS VARCHAR) + '): ' + ERROR_MESSAGE();
END CATCH;
GO

BEGIN TRY
    EXEC SPTRANS.uspSustitucion_Registrar @IdPartido = 1, @IdJugadorSale = 1, @IdJugadorEntra = 2, @Minuto = 60;
    PRINT 'PERMITIDO (inesperado): EXECUTE en SPTRANS.uspSustitucion_Registrar';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO OK: SPTRANS.uspSustitucion_Registrar no permitido';
    ELSE
        PRINT 'DENEGADO OK (error ' + CAST(ERROR_NUMBER() AS VARCHAR) + '): ' + ERROR_MESSAGE();
END CATCH;
GO

-- No reportes
BEGIN TRY
    EXEC SP.uspReporte_Goleadores @categoria = 'Mundial', @mundial = 1;
    PRINT 'PERMITIDO (inesperado): EXECUTE en SP.uspReporte_Goleadores';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO OK: reporte no permitido';
    ELSE
        PRINT 'DENEGADO OK (error ' + CAST(ERROR_NUMBER() AS VARCHAR) + '): ' + ERROR_MESSAGE();
END CATCH;
GO

-- No escritura directa
BEGIN TRY
    INSERT INTO equipos.Pais (NOMBRE) VALUES ('Pais No Permitido');
    PRINT 'PERMITIDO (inesperado): INSERT directo en equipos.Pais';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO OK: INSERT directo no permitido';
    ELSE
        PRINT 'DENEGADO OK (error ' + CAST(ERROR_NUMBER() AS VARCHAR) + '): ' + ERROR_MESSAGE();
END CATCH;
GO

REVERT;
GO