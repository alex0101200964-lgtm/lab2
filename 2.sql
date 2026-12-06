SELECT *
FROM товар
WHERE страна_производства IS NOT NULL
  AND страна_производства NOT ILIKE 'россия'
  AND производитель IS NOT NULL
  AND производитель NOT ILIKE '%р%';