SELECT
    т.название,
    ROUND(AVG(р.вес), 2) AS средний_вес
FROM размещение AS р
JOIN товар AS т
    ON р.код_товара = т.код_товара
GROUP BY т.название
ORDER BY т.название;