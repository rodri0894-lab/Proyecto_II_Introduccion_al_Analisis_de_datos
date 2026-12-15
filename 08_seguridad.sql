/* =====================================================================
    TEC - BA1002 Introducción a la Administración de Datos
    Proyecto II: Tienda de tecnologia
    Estudiantes: Yara Pérez Gutiérrez
                Santiago Mora Zúñiga
                Rodrigo Arroyo Acuña

  SCRIPT 08: SEGURIDAD DE LA BASE DE DATOS
  - ROL_REPORTES permite ejecutar el reporte R4 que consume Power BI.
  - USR_REPORTES es un usuario sin login para comprobar los permisos desde SSMS.
  - Ejecutar el script completo y revisar los resultados de S1 y S2 en Messages.
*/

USE TIENDA_TECNOLOGIA;
GO


/* ====================================================================
   CONFIGURACIÓN DEL ROL Y DEL USUARIO DE REPORTES
   ==================================================================== */
IF DATABASE_PRINCIPAL_ID(N'ROL_REPORTES') IS NULL
    CREATE ROLE ROL_REPORTES;

IF DATABASE_PRINCIPAL_ID(N'USR_REPORTES') IS NULL
    CREATE USER USR_REPORTES WITHOUT LOGIN;

GRANT EXECUTE ON OBJECT::dbo.SP_R4_EVOLUCION_MENSUAL TO ROL_REPORTES;

IF NOT EXISTS (
    SELECT 1
    FROM sys.database_role_members
    WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'ROL_REPORTES')
      AND member_principal_id = DATABASE_PRINCIPAL_ID(N'USR_REPORTES')
)
    ALTER ROLE ROL_REPORTES ADD MEMBER USR_REPORTES;
GO


/* ====================================================================
   PRUEBAS DE PERMISOS S1 Y S2
   S1 devuelve los 12 meses en Results. S2 debe obtener el error 229.
   ==================================================================== */
IF @@TRANCOUNT <> 0
    THROW 51008, 'Cierre la transacción activa antes de ejecutar las pruebas de permisos.', 1;

DECLARE @UsuarioInicial SYSNAME = USER_NAME();
DECLARE @ContextoCambiado BIT = 0;
DECLARE @IdMarca INT, @ErrorS2 INT, @MensajeS2 NVARCHAR(4000);

BEGIN TRY
    EXECUTE AS USER = 'USR_REPORTES';
    SET @ContextoCambiado = 1;

    -- S1. Ejecutar el reporte autorizado.
    BEGIN TRY
        EXEC dbo.SP_R4_EVOLUCION_MENSUAL @Anio = 2026;
        PRINT 'S1 OK: USR_REPORTES ejecutó SP_R4_EVOLUCION_MENSUAL';
    END TRY
    BEGIN CATCH
        PRINT 'S1 ERROR: ' + ERROR_MESSAGE();
    END CATCH;

    -- S2. Intentar una inserción y revertirla si se permite por error.
    BEGIN TRANSACTION;
    BEGIN TRY
        EXEC dbo.SP_MARCA_INSERTAR @Nombre = 'Marca prueba S2', @IdMarca = @IdMarca OUTPUT;
    END TRY
    BEGIN CATCH
        SELECT @ErrorS2 = ERROR_NUMBER(), @MensajeS2 = ERROR_MESSAGE();
    END CATCH;

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    IF @ErrorS2 = 229
        PRINT 'S2 OK (229): permiso EXECUTE denegado.';
    ELSE IF @ErrorS2 IS NULL
        PRINT 'S2 ERROR: la inserción se permitió y fue revertida.';
    ELSE
        PRINT CONCAT('S2 ERROR (', @ErrorS2, '): ', @MensajeS2);

    REVERT;
    SET @ContextoCambiado = 0;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    IF @ContextoCambiado = 1
        REVERT;
    THROW;
END CATCH;

-- Verificar que se restauró el usuario de la base de datos.
SELECT @UsuarioInicial AS [Usuario inicial], USER_NAME() AS [Usuario actual],
       CASE WHEN USER_NAME() = @UsuarioInicial THEN 'OK' ELSE 'ERROR' END AS Resultado;
GO
