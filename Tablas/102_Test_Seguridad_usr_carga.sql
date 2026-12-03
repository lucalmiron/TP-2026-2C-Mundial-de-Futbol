--/Universidad Nacional de La Matanza
--/Bases de Datos Aplicadas - Comision 02

--/Grupo 7 - Integrantes:
--Almiron, Luca
--Figueroa, Santiago
--Ruarte, Fidel
--Villalba, Leandro

--/Fecha: 20/11/2026

--Entrega 8: Seguridad y Respaldo - Test de permisos del usuario usr_carga (rol_CargadorResultados)
--Ejecutar como sa/dbo. Usa EXECUTE AS USER para probar permisos efectivos.

USE MUNDIAL;
GO

EXECUTE AS USER = 'usr_carga';
GO

PRINT '--- usr_carga: PRUEBAS QUE DEBEN PERMITIRSE ---';
GO

BEGIN TRY
    SELECT TOP 1 IdPais FROM equipos.Pais;
    PRINT 'PERMITIDO OK: SELECT en equipos.Pais';
END TRY
BEGIN CATCH
    PRINT 'DENEGADO (inesperado): SELECT en equipos.Pais -> ' + ERROR_MESSAGE();
END CATCH;
GO

BEGIN TRY
    EXEC SP.uspSeguridad_InformePermisos @rol = 'rol_Consulta';
    PRINT 'PERMITIDO OK: EXECUTE en SP.uspSeguridad_InformePermisos';
END TRY
BEGIN CATCH
    PRINT 'DENEGADO (inesperado): EXECUTE en SP.uspSeguridad_InformePermisos -> ' + ERROR_MESSAGE();
END CATCH;
GO

-- Puede ejecutar Partido (ABM de su dominio)
BEGIN TRY
    EXEC SP.uspPartido_Registrar @IdFase = 1, @IdSede = 1, @IdMundial = 1, @Eq1 = 1, @Eq2 = 2, @Fecha = '2026-01-01', @HoraUTC = '15:00', @HoraLocal = '12:00', @Asistencia = 0;
    PRINT 'PERMITIDO OK: EXECUTE en SP.uspPartido_Registrar';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO (inesperado): EXECUTE en SP.uspPartido_Registrar -> ' + ERROR_MESSAGE();
    ELSE
        PRINT 'PERMITIDO OK: EXECUTE en SP.uspPartido_Registrar (error de negocio ' + CAST(ERROR_NUMBER() AS VARCHAR) + '): ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT '--- usr_carga: PRUEBAS QUE DEBEN DENEGARSE ---';
GO

BEGIN TRY
    EXEC SP.uspReporte_Goleadores @categoria = 'Mundial', @mundial = 1;
    PRINT 'PERMITIDO (inesperado): EXECUTE en SP.uspReporte_Goleadores';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO OK: reporte no permitido -> ' + ERROR_MESSAGE();
    ELSE
        PRINT 'DENEGADO OK (error ' + CAST(ERROR_NUMBER() AS VARCHAR) + '): ' + ERROR_MESSAGE();
END CATCH;
GO

BEGIN TRY
    INSERT INTO equipos.Pais (NOMBRE) VALUES ('Pais No Permitido');
    PRINT 'PERMITIDO (inesperado): INSERT directo en equipos.Pais';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO OK: INSERT directo no permitido -> ' + ERROR_MESSAGE();
    ELSE
        PRINT 'DENEGADO OK (error ' + CAST(ERROR_NUMBER() AS VARCHAR) + '): ' + ERROR_MESSAGE();
END CATCH;
GO

-- No puede ejecutar cambio de convocatoria (es del cuerpo técnico)
BEGIN TRY
    EXEC SPTRANS.uspCambioConvocatoria_Registrar @seleccion = 1, @egreso = 1, @ingreso = 2, @fecha = '2026-01-01', @motivo = 'Prueba';
    PRINT 'PERMITIDO (inesperado): EXECUTE en SPTRANS.uspCambioConvocatoria_Registrar';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO OK: CambioConvocatoria no permitido para Cargador -> ' + ERROR_MESSAGE();
    ELSE
        PRINT 'DENEGADO OK (error ' + CAST(ERROR_NUMBER() AS VARCHAR) + '): ' + ERROR_MESSAGE();
END CATCH;
GO

-- No puede ejecutar alineación (es del cuerpo técnico/DT)
BEGIN TRY
    EXEC SP.uspAlineacion_Registrar @IdPartido = 1, @IdJugador = 1, @Rol = 'Titular', @PosicionCancha = 'DEL', @Esquema = '4-3-3';
    PRINT 'PERMITIDO (inesperado): EXECUTE en SP.uspAlineacion_Registrar';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (229, 230, 15151, 916, 262)
        PRINT 'DENEGADO OK: Alineacion no permitido para Cargador -> ' + ERROR_MESSAGE();
    ELSE
        PRINT 'DENEGADO OK (error ' + CAST(ERROR_NUMBER() AS VARCHAR) + '): ' + ERROR_MESSAGE();
END CATCH;
GO

REVERT;
GO