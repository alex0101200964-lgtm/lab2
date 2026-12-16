-- =====================================================
-- 1 Выбрать даты, в которые за один раз было отгружено более 100 упаковок весом менее 
20 кг.
-- =====================================================
SELECT DISTINCT shipment_date
FROM placement
WHERE package_count > 100
  AND weight < 20
ORDER BY shipment_date;

-- =====================================================
-- 2  Выбрать товар, произведенный за рубежом, у которого в названии производителя нет 
буквы «Р». 
-- =====================================================
SELECT *
FROM product
WHERE country_of_origin IS NOT NULL
  AND country_of_origin NOT ILIKE 'россия'
  AND manufacturer IS NOT NULL
  AND manufacturer NOT ILIKE '%р%';

-- =====================================================
-- 3  Создать таблицу, содержащую данные 1 запроса с указанием названия товара.
-- =====================================================
DROP TABLE IF EXISTS shipments_over_100;

CREATE TABLE shipments_over_100 AS
SELECT p.warehouse_no,
       p.product_code,
       pr.name,
       p.package_count,
       p.shipment_date,
       p.weight,
       p.receipt_confirmed
FROM placement AS p
JOIN product AS pr ON p.product_code = pr.product_code
WHERE p.package_count > 100
  AND p.weight < 20;

-- =====================================================
-- 4  Добавить в созданную таблицу даты приема зарубежного товара. 
-- =====================================================
ALTER TABLE shipments_over_100
ADD COLUMN receipt_date DATE;

UPDATE shipments_over_100 AS s
SET receipt_date = (p.shipment_date + INTERVAL '2 days')::DATE
FROM placement AS p
JOIN product AS pr ON p.product_code = pr.product_code
WHERE s.warehouse_no = p.warehouse_no
  AND s.product_code = p.product_code
  AND s.shipment_date = p.shipment_date
  AND pr.country_of_origin IS NOT NULL
  AND pr.country_of_origin NOT ILIKE 'россия';

-- =====================================================
-- 5  В созданной таблице для всех товаров, отгруженных в 2007 году изменить дату на 
месяц вперед. 
-- =====================================================
UPDATE shipments_over_100
SET shipment_date = (shipment_date + INTERVAL '1 month')::DATE
WHERE shipment_date >= DATE '2007-01-01'
  AND shipment_date < DATE '2008-01-01';

-- =====================================================
-- 6  Удалить из созданной таблицы весь товар весом больше 10 кг.
-- =====================================================
DELETE FROM shipments_over_100
WHERE weight > 10;

-- =====================================================
-- 7  Посчитать средний вес отгрузок на склад для каждого наименования товара.
-- =====================================================
SELECT
    pr.name,
    ROUND(AVG(p.weight), 2) AS average_weight
FROM placement AS p
JOIN product AS pr
    ON p.product_code = pr.product_code
GROUP BY pr.name
ORDER BY pr.name;
