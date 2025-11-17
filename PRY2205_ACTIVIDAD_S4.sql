/* ============================================================
   CASO 1 – LISTADO DE TRABAJADORES
   ============================================================ */

SELECT
    /* Nombre completo  */
    UPPER(t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno) AS "Nombre Completo Trabajador",

    /* RUT formateado */
    TO_CHAR(t.numrut, '99G999G999') || '-' || t.dvrut AS "RUT Trabajador",

    /* Tipo de trabajador  */
    UPPER(tt.desc_categoria) AS "Tipo Trabajador",

    /* Ciudad  */
    UPPER(NVL(c.nombre_ciudad, 'SIN CIUDAD')) AS "Ciudad Trabajador",

    /* Sueldo formateado */
    TO_CHAR(t.sueldo_base, 'L9G999G999') AS "Sueldo Base"

FROM trabajador t
JOIN tipo_trabajador tt
    ON t.id_categoria_t = tt.id_categoria
LEFT JOIN comuna_ciudad c
    ON t.id_ciudad = c.id_ciudad

WHERE t.sueldo_base BETWEEN 650000 AND 3000000

ORDER BY
    c.nombre_ciudad DESC,
    t.sueldo_base ASC;


/* ============================================================
   CASO 2 – LISTADO DE CAJEROS
   ============================================================ */

SELECT
    /* Rut formateado */
    TO_CHAR(t.numrut, '99G999G999') || '-' || t.dvrut AS "Rut trabajador",

    /* Nombre */
    INITCAP(t.nombre) || ' ' || UPPER(t.appaterno) AS "Nombre trabajador",

    /* Total tickets */
    COUNT(tc.nro_ticket) AS "Total tickets",

    /* Total vendido */
    TO_CHAR(SUM(tc.monto_ticket), 'L9G999G999') AS "Total vendido",

    /* Comisión total */
    TO_CHAR(SUM(ct.valor_comision), 'L9G999G999') AS "Comision total",

    /* Tipo trabajador */
    UPPER(tt.desc_categoria) AS "Tipo trabajador",

    /* Ciudad */
    UPPER(c.nombre_ciudad) AS "Ciudad trabajador"

FROM trabajador t
JOIN tipo_trabajador tt
    ON t.id_categoria_t = tt.id_categoria
JOIN comuna_ciudad c
    ON t.id_ciudad = c.id_ciudad
JOIN tickets_concierto tc
    ON t.numrut = tc.numrut_t
JOIN comisiones_ticket ct
    ON tc.nro_ticket = ct.nro_ticket

WHERE UPPER(tt.desc_categoria) = 'CAJERO'

GROUP BY
    t.numrut, t.dvrut,
    t.nombre, t.appaterno,
    tt.desc_categoria,
    c.nombre_ciudad

HAVING SUM(tc.monto_ticket) > 50000

ORDER BY SUM(tc.monto_ticket) DESC;


/* ============================================================
   CASO 3 – LISTADO DE BONIFICACIONES
   ============================================================ */

SELECT
    /* Rut  */
    TO_CHAR(t.numrut,'99G999G999') || '-' || t.dvrut AS "Rut trabajador",

    /* Nombre */
    INITCAP(t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno) AS "Trabajador nombre",

    /* Año de ingreso */
    TO_CHAR(EXTRACT(YEAR FROM t.fecing)) AS "Año ingreso",

    /* Años de antigüedad calculados desde el año actual */
    EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing) AS "Años antigüedad",

    /* Número de cargas familiares */
    COUNT(af.numrut_carga) AS "Num. cargas familiares",

    /* Nombre isapre */
    INITCAP(i.nombre_isapre) AS "Nombre isapre",

    /* Sueldo base formateado */
    TO_CHAR(t.sueldo_base, 'L9G999G999') AS "Sueldo base",

    
    CASE 
        WHEN UPPER(i.nombre_isapre) = 'FONASA' 
            THEN TO_CHAR(t.sueldo_base * 0.01, 'L9G999G999')
        ELSE 
            TO_CHAR(0, 'L9G999G999')
    END AS "Bono fonasa",

    /* Bono antigüedad: 10% si antig ? 10, 15% si antig ? 11 */
    CASE 
        WHEN (EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing)) <= 10
            THEN TO_CHAR(t.sueldo_base * 0.10, 'L9G999G999')
        ELSE
            TO_CHAR(t.sueldo_base * 0.15, 'L9G999G999')
    END AS "Bono antigüedad",

    /* Nombre AFP*/
    INITCAP(a.nombre_afp) AS "Nombre afp",

    /* Estado civil */
    UPPER(ec.desc_estcivil) AS "Estado civil"

FROM trabajador t
LEFT JOIN asignacion_familiar af
    ON af.numrut_t = t.numrut
JOIN isapre i
    ON t.cod_isapre = i.cod_isapre
JOIN afp a
    ON t.cod_afp = a.cod_afp
JOIN est_civil e
    ON e.numrut_t = t.numrut
JOIN estado_civil ec
    ON ec.id_estcivil = e.id_estcivil_est

/* Solo estado civil vigente */
WHERE e.fecter_estcivil IS NULL
   OR e.fecter_estcivil > SYSDATE

GROUP BY
    t.numrut, t.dvrut,
    t.nombre, t.appaterno, t.apmaterno,
    t.fecing,
    t.sueldo_base,
    i.nombre_isapre,
    a.nombre_afp,
    ec.desc_estcivil


ORDER BY t.numrut ASC;
