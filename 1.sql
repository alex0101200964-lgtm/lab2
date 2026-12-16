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
  AND country_of_origin NOT ILIKE 'россия'
  AND manufacturer IS NOT NULL
  AND manufacturer NOT ILIKE '%р%';

-- =====================================================
-- 3 Выбрать данные 1 запроса с указанием названия товара (без создания таблицы).
-- =====================================================
SELECT
    p.warehouse_no,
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
-- 4 Вывести те же данные с добавлением даты приема зарубежного товара.
-- =====================================================
SELECT
    p.warehouse_no,
    p.product_code,
    pr.name,
    p.package_count,
    p.shipment_date,
    p.weight,
    p.receipt_confirmed,
    CASE
        WHEN pr.country_of_origin IS NOT NULL AND pr.country_of_origin NOT ILIKE 'россия'
            THEN (p.shipment_date + INTERVAL '2 days')::DATE
        ELSE NULL
    END AS receipt_date
FROM placement AS p
JOIN product AS pr ON p.product_code = pr.product_code
WHERE p.package_count > 100
  AND p.weight < 20;

-- =====================================================
-- 5 Для всех товаров из выборки, отгруженных в 2007 году, вывести дату на месяц вперед.
-- =====================================================
SELECT
    p.warehouse_no,
    p.product_code,
    pr.name,
    p.package_count,
    CASE
        WHEN p.shipment_date >= DATE '2007-01-01' AND p.shipment_date < DATE '2008-01-01'
            THEN (p.shipment_date + INTERVAL '1 month')::DATE
        ELSE p.shipment_date
    END AS shipment_date,
    p.weight,
    p.receipt_confirmed,
    CASE
        WHEN pr.country_of_origin IS NOT NULL AND pr.country_of_origin NOT ILIKE 'россия'
            THEN (p.shipment_date + INTERVAL '2 days')::DATE
        ELSE NULL
    END AS receipt_date
FROM placement AS p
JOIN product AS pr ON p.product_code = pr.product_code
WHERE p.package_count > 100
  AND p.weight < 20;

-- =====================================================
-- 6 Исключить из выборки весь товар весом больше 10 кг.
-- =====================================================
SELECT
    p.warehouse_no,
    p.product_code,
    pr.name,
    p.package_count,
    CASE
        WHEN p.shipment_date >= DATE '2007-01-01' AND p.shipment_date < DATE '2008-01-01'
            THEN (p.shipment_date + INTERVAL '1 month')::DATE
        ELSE p.shipment_date
    END AS shipment_date,
    p.weight,
    p.receipt_confirmed,
    CASE
        WHEN pr.country_of_origin IS NOT NULL AND pr.country_of_origin NOT ILIKE 'россия'
            THEN (p.shipment_date + INTERVAL '2 days')::DATE
        ELSE NULL
    END AS receipt_date
FROM placement AS p
JOIN product AS pr ON p.product_code = pr.product_code
WHERE p.package_count > 100
  AND p.weight <= 10;

-- =====================================================
-- 7 Посчитать средний вес отгрузок на склад для каждого наименования товара.
-- =====================================================
SELECT
    pr.name,
    ROUND(AVG(p.weight), 2) AS average_weight
FROM placement AS p
JOIN product AS pr ON p.product_code = pr.product_code
GROUP BY pr.name
ORDER BY pr.name;
