-- =====================================================
-- 1 Выбрать даты, в которые за один раз было отгружено более 100 упаковок весом менее 20 кг.
-- =====================================================
SELECT DISTINCT shipment_date
FROM placement
WHERE package_count > 100
  AND weight < 20
ORDER BY shipment_date;

-- =====================================================
-- 2 Выбрать товар, произведенный за рубежом, у которого в названии производителя нет буквы «Р».
-- =====================================================
SELECT *
FROM product
WHERE country_of_origin IS NOT NULL
  AND country_of_origin NOT ILIKE 'Россия'
  AND manufacturer IS NOT NULL
  AND manufacturer NOT ILIKE '%Р%';

-- =====================================================
-- 3 Создать таблицу, содержащую данные 1 запроса с указанием названия товара (через SELECT INTO).
-- =====================================================
DROP TABLE IF EXISTS shipments_over_100;

SELECT p.warehouse_no,
       p.product_code,
       pr.name,
       p.package_count,
       p.shipment_date,
       p.weight,
       p.receipt_confirmed,
       NULL::DATE AS receipt_date
INTO shipments_over_100
FROM placement AS p
JOIN product AS pr ON p.product_code = pr.product_code
WHERE p.package_count > 100
  AND p.weight < 20;

-- =====================================================
-- 4 Добавить в созданную таблицу даты приема зарубежного товара (через INSERT SELECT).
-- =====================================================
INSERT INTO shipments_over_100 (
    warehouse_no,
    product_code,
    name,
    package_count,
    shipment_date,
    weight,
    receipt_confirmed,
    receipt_date
)
SELECT p.warehouse_no,
       p.product_code,
       pr.name,
       p.package_count,
       p.shipment_date,
       p.weight,
       p.receipt_confirmed,
       (p.shipment_date + INTERVAL '2 days')::DATE
FROM placement AS p
JOIN product AS pr ON p.product_code = pr.product_code
WHERE pr.country_of_origin IS NOT NULL
  AND pr.country_of_origin NOT ILIKE 'Россия';

-- =====================================================
-- 5 В созданной таблице для всех товаров, отгруженных в 2007 году изменить дату на месяц вперед.
-- =====================================================
UPDATE shipments_over_100
SET shipment_date = (shipment_date + INTERVAL '1 month')::DATE
WHERE shipment_date >= DATE '2007-01-01'
  AND shipment_date < DATE '2008-01-01';

-- =====================================================
-- 6 Удалить из созданной таблицы весь товар весом больше 10 кг.
-- =====================================================
DELETE FROM shipments_over_100
WHERE weight > 10;

-- =====================================================
-- 7 Посчитать средний вес отгрузок на склад для каждого наименования товара.
-- =====================================================
SELECT pr.name,
       ROUND(AVG(p.weight), 2) AS average_weight
FROM placement AS p
JOIN product AS pr ON p.product_code = pr.product_code
GROUP BY pr.name
ORDER BY pr.name;
