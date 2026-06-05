-- =============================================================================
-- ASIGNATURA: Bases de Datos Avanzadas
-- ACTIVIDAD: Trabajo: Índices y restricciones en Oracle
-- ESTUDIANTE: agus_BDA
-- SEMESTRE: Octavo
-- ENTORNO: Oracle Database 21c / SQL Developer
-- =============================================================================

-- PARTE 1: GESTIÓN DE ÍNDICES Y RESTRICCIONES (ESQUEMA HR)
-- =============================================================================

-- 1.1. Iniciar sesión con el usuario hr (Se asume conexión establecida en SQL Developer)

-- 1.2. Consultar los índices disponibles en las tablas employees y departments
SELECT 
    table_name, 
    index_name, 
    index_type, 
    uniqueness 
FROM 
    all_indexes 
WHERE 
    table_name IN ('EMPLOYEES', 'DEPARTMENTS') 
    AND owner = 'HR'
ORDER BY 
    table_name;

-- 1.3. Desactivar las restricciones de estas tablas del esquema hr
-- Nota: Desactivamos las FK primero para evitar errores de integridad referencial.
ALTER TABLE EMPLOYEES DISABLE CONSTRAINT EMP_DEPT_FK;
ALTER TABLE EMPLOYEES DISABLE CONSTRAINT EMP_JOB_FK;
ALTER TABLE DEPARTMENTS DISABLE CONSTRAINT DEPT_LOC_FK;

-- 1.4. Insertar tuplas en ambas tablas que no cumplan las restricciones establecidas
-- Inserción en EMPLOYEES con un Department_ID inexistente (viola FK)
INSERT INTO EMPLOYEES (EMPLOYEE_ID, LAST_NAME, EMAIL, HIRE_DATE, JOB_ID, DEPARTMENT_ID)
VALUES (999, 'Test_Error', 'TEST_ERR', SYSDATE, 'IT_PROG', 9999);

-- Inserción en DEPARTMENTS con un Location_ID inexistente (viola FK)
INSERT INTO DEPARTMENTS (DEPARTMENT_ID, DEPARTMENT_NAME, LOCATION_ID)
VALUES (999, 'Test_Dept_Error', 8888);

-- 1.5. Volver a establecer las restricciones
-- Nota: Esto fallará si las tuplas inválidas no se eliminan o corrigen primero.
-- Para fines de la actividad, documentamos el error y luego limpiamos.
DELETE FROM EMPLOYEES WHERE EMPLOYEE_ID = 999;
DELETE FROM DEPARTMENTS WHERE DEPARTMENT_ID = 999;

ALTER TABLE EMPLOYEES ENABLE CONSTRAINT EMP_DEPT_FK;
ALTER TABLE EMPLOYEES ENABLE CONSTRAINT EMP_JOB_FK;
ALTER TABLE DEPARTMENTS ENABLE CONSTRAINT DEPT_LOC_FK;


-- PARTE 2: TRANSACCIONALIDAD Y BLOQUES ANÓNIMOS
-- =============================================================================

-- 2.1. Crear un duplicado de la tabla departments, llamada departments2
CREATE TABLE departments2 AS SELECT * FROM departments;

-- 2.2. Insertar tres tuplas en dicha tabla
INSERT INTO departments2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID) VALUES (300, 'Investigación', 200, 1700);
INSERT INTO departments2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID) VALUES (310, 'Desarrollo IA', 201, 1700);
INSERT INTO departments2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID) VALUES (320, 'Ciberseguridad', 202, 1700);

-- 2.3. Cerrar sesión (Simulado: en SQL Developer sería cerrar la conexión o salir)
-- Nota: En Oracle, DDL (CREATE TABLE) hace un COMMIT implícito, pero el DML (INSERT) no.

-- 2.4. Consultar la tabla departments2
SELECT * FROM departments2 WHERE DEPARTMENT_ID >= 300;

-- 2.5. Crear un bloque anónimo en Oracle que indique el comienzo y finalización de una transacción
SET SERVEROUTPUT ON;
DECLARE
    v_count NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Iniciando transacción sobre la tabla departments2...');
    
    INSERT INTO departments2 (DEPARTMENT_ID, DEPARTMENT_NAME, MANAGER_ID, LOCATION_ID) 
    VALUES (330, 'Soporte Técnico', 203, 1700);
    
    UPDATE departments2 SET DEPARTMENT_NAME = 'Investigación Avanzada' WHERE DEPARTMENT_ID = 300;
    
    COMMIT; -- Finalización exitosa de la transacción
    
    SELECT COUNT(*) INTO v_count FROM departments2 WHERE DEPARTMENT_ID >= 300;
    DBMS_OUTPUT.PUT_LINE('Transacción finalizada correctamente. Total departamentos nuevos: ' || v_count);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK; -- Deshacer cambios en caso de error
        DBMS_OUTPUT.PUT_LINE('Error en la transacción. Se ha realizado un ROLLBACK.');
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/


-- PARTE 3: PREGUNTAS TEÓRICAS
-- =============================================================================

-- 3.1. ¿Cómo se puede deshacer una transacción en Oracle?
-- Respuesta: Mediante el comando ROLLBACK. Esto revierte todos los cambios DML realizados 
-- desde el último COMMIT o el inicio de la sesión.
-- Ejemplo:
-- UPDATE employees SET salary = salary * 2; -- Error accidental
-- ROLLBACK; -- Se restauran los salarios originales.

-- 3.2. ¿Qué son los archivos de Redo en Oracle?
-- Respuesta: Son archivos que registran todos los cambios realizados en la base de datos.
-- Permiten la recuperación en caso de fallo del sistema.
-- Modos:
-- 1. NOARCHIVELOG: Los archivos se sobrescriben cuando se llenan (solo recuperación ante fallos de instancia).
-- 2. ARCHIVELOG: Los archivos se copian antes de sobrescribirse (permite recuperación total y backups en caliente).
