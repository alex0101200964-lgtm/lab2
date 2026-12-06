SELECT DISTINCT дата_отгрузки
FROM размещение
WHERE количество_упаковок > 100
  AND вес < 20
ORDER BY дата_отгрузки;