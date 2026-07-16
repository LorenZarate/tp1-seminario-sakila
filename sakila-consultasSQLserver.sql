--ACTIVIDAD 3: CONSULTAS COMPLEJAS
--con la base de datos creada y cargada en SQL Server, resolver las siguientes consultas utilizando la sintaxis de TSQL. Se evaluará el uso eficiente de JOINs, subconsultas, funciones de agregación y agrupamientos.

--1. Ranking de Clientes: Listar los 10 clientes que más dinero han gastado en alquileres. La salida debe mostrar: I
SELECT TOP 10 
    c.id_cliente AS 'ID Cliente', 
    c.nombre + ' ' + c.apellido AS 'Nombre Completo', 
    COUNT(DISTINCT a.id_alquiler) AS 'Cantidad de Alquileres', 
    SUM(p.monto) AS 'Total Pagado'
FROM [cliente] c
JOIN [alquiler] a ON c.id_cliente = a.id_cliente
JOIN [pago] p ON a.id_alquiler = p.id_alquiler
GROUP BY 
    c.id_cliente, 
    c.nombre, 
    c.apellido
ORDER BY 
    [Total Pagado] DESC;

--2. Rendimiento de Categorías por Tienda: Mostrar el total de ingresos generados por cada categoría de película, desglosado por cada una de las tiendas del negocio
SELECT 
    t.id_tienda AS 'ID Tienda', 
    cat.nombre AS 'Categoria', 
    SUM(p.monto) AS 'Ingresos Totales'
FROM [pago] p
JOIN [alquiler] a ON p.id_alquiler = a.id_alquiler
JOIN [inventario] i ON a.id_inventario = i.id_inventario
JOIN [tienda] t ON i.id_tienda = t.id_tienda
JOIN [pelicula] peli ON i.id_pelicula = peli.id_pelicula
JOIN [pelicula_categoria] pc ON peli.id_pelicula = pc.id_pelicula
JOIN [categoria] cat ON pc.id_categoria = cat.id_categoria
GROUP BY 
    t.id_tienda, 
    cat.nombre
ORDER BY 
    t.id_tienda ASC, 
    [Ingresos Totales] DESC;

--3. Análisis de Inventario No Retornado: Listar todas las películas (título y nombre de la tienda) que fueron alquiladas hace más de 15 días y que aún no han sido devueltas (la columna return_date está vacía). Incluir los datos del cliente que la tiene en su poder.
SELECT 
    peli.titulo AS 'Titulo Pelicula', 
    t.id_tienda AS 'ID Tienda', 
    c.nombre + ' ' + c.apellido AS 'Datos Cliente',
    a.fecha_alquiler AS 'Fecha de Alquiler'
FROM [alquiler] a
JOIN [inventario] i ON a.id_inventario = i.id_inventario
JOIN [pelicula] peli ON i.id_pelicula = peli.id_pelicula
JOIN [tienda] t ON i.id_tienda = t.id_tienda
JOIN [cliente] c ON a.id_cliente = c.id_cliente
WHERE 
    a.fecha_devolucion IS NULL 
    AND DATEDIFF(day, a.fecha_alquiler, GETDATE()) > 15;

--4. Actores Versátiles: Encontrar aquellos actores que han participado en películas de al menos 5 categorías diferentes. Mostrar el nombre del actor y la cantidad de categorías distintas en las que ha actuado.
SELECT 
    act.nombre + ' ' + act.apellido AS 'Nombre Actor', 
    COUNT(DISTINCT pc.id_categoria) AS 'Cantidad Categorias'
FROM [actor] act
JOIN [pelicula_actor] pa ON act.id_actor = pa.id_actor
JOIN [pelicula_categoria] pc ON pa.id_pelicula = pc.id_pelicula
GROUP BY 
    act.id_actor, 
    act.nombre, 
    act.apellido
HAVING 
    COUNT(DISTINCT pc.id_categoria) >= 5
ORDER BY 
    [Cantidad Categorias] DESC;

--5. Películas Populares vs. No Alquiladas: Generar un reporte que clasifique las películas en tres categorías según su cantidad de alquileres: "Alta Demanda" (más de 30 alquileres), "Demanda Media" (entre 10 y 30
--alquileres) y "Baja Demanda / Sin Alquileres" (menos de 10 alquileres). Ordenar el resultado de mayor a menor popularidad.
SELECT 
    peli.titulo AS 'Titulo Pelicula',
    COUNT(a.id_alquiler) AS 'Total Alquileres',
    CASE 
        WHEN COUNT(a.id_alquiler) > 30 THEN 'Alta Demanda'
        WHEN COUNT(a.id_alquiler) BETWEEN 10 AND 30 THEN 'Demanda Media'
        ELSE 'Baja Demanda / Sin Alquileres'
    END AS 'Clasificacion'
FROM [pelicula] peli
LEFT JOIN [inventario] i ON peli.id_pelicula = i.id_pelicula
LEFT JOIN [alquiler] a ON i.id_inventario = a.id_inventario
GROUP BY 
    peli.id_pelicula, 
    peli.titulo
ORDER BY 
    [Total Alquileres] DESC;