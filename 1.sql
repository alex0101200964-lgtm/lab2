-- 1. Выбрать даты, в которые за один раз было отгружено более 100 упаковок весом менее 20 кг.
SELECT DISTINCT shipment_date
FROM placement
WHERE package_count > 100 AND weight < 20;

-- 2. Выбрать товар, произведенный за рубежом, у которого в названии производителя нет буквы «Р».
SELECT *
FROM product
WHERE country_of_origin <> 'Россия' AND manufacturer NOT LIKE '%Р%';

-- 3. Создать таблицу, содержащую данные 1 запроса с указанием названия товара.
DROP TABLE IF EXISTS shipments_over_100;

SELECT placement.warehouse_no, placement.product_code, product.name, placement.package_count, placement.shipment_date, placement.weight, placement.receipt_confirmed
INTO shipments_over_100
FROM placement, product
WHERE placement.product_code = product.product_code
  AND placement.package_count > 100
  AND placement.weight < 20;

-- 4. Добавить в созданную таблицу даты приема зарубежного товара.
INSERT INTO shipments_over_100
SELECT placement.warehouse_no, placement.product_code, product.name, placement.package_count, placement.shipment_date + 2, placement.weight, placement.receipt_confirmed
FROM placement, product
WHERE placement.product_code = product.product_code
  AND product.country_of_origin <> 'Россия';

-- 5. В созданной таблице для всех товаров, отгруженных в 2007 году изменить дату на месяц вперед.
UPDATE shipments_over_100
SET shipment_date = shipment_date + 30
WHERE EXTRACT(YEAR FROM shipment_date) = 2007;

-- 6. Удалить из созданной таблицы весь товар весом больше 10 кг.
DELETE FROM shipments_over_100
WHERE weight > 10;

-- 7. Посчитать средний вес отгрузок на склад для каждого наименования товара.
SELECT product.name, ROUND(AVG(placement.weight), 2)
FROM placement, product
WHERE placement.product_code = product.product_code
GROUP BY product.name;
