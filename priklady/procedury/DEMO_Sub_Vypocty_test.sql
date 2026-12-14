-- Pouze cteni. Ocekavane vysledky jsou v DEMO_Sub_Vypocty.md.
SELECT 1 AS test_id, a.result AS zaklad, b.result AS dan, c.result AS celkem
FROM TABLE("DEMO_Sub_Zaklad"(100,3)) AS a
CROSS JOIN TABLE("DEMO_Sub_Dan"(100,3,21)) AS b
CROSS JOIN TABLE("DEMO_Sub_Celkem"(100,3,21)) AS c
UNION ALL
SELECT 2 AS test_id, a.result AS zaklad, b.result AS dan, c.result AS celkem
FROM TABLE("DEMO_Sub_Zaklad"(19.99,3)) AS a
CROSS JOIN TABLE("DEMO_Sub_Dan"(19.99,3,12)) AS b
CROSS JOIN TABLE("DEMO_Sub_Celkem"(19.99,3,12)) AS c
UNION ALL
SELECT 3 AS test_id, a.result AS zaklad, b.result AS dan, c.result AS celkem
FROM TABLE("DEMO_Sub_Zaklad"(12.5,1)) AS a
CROSS JOIN TABLE("DEMO_Sub_Dan"(12.5,1,21)) AS b
CROSS JOIN TABLE("DEMO_Sub_Celkem"(12.5,1,21)) AS c
UNION ALL
SELECT 4 AS test_id, a.result AS zaklad, b.result AS dan, c.result AS celkem
FROM TABLE("DEMO_Sub_Zaklad"(110,2)) AS a
CROSS JOIN TABLE("DEMO_Sub_Dan"(110,2,0)) AS b
CROSS JOIN TABLE("DEMO_Sub_Celkem"(110,2,0)) AS c
UNION ALL
SELECT 5 AS test_id, a.result AS zaklad, b.result AS dan, c.result AS celkem
FROM TABLE("DEMO_Sub_Zaklad"(0,2)) AS a
CROSS JOIN TABLE("DEMO_Sub_Dan"(0,2,21)) AS b
CROSS JOIN TABLE("DEMO_Sub_Celkem"(0,2,21)) AS c
UNION ALL
SELECT 6 AS test_id, a.result AS zaklad, b.result AS dan, c.result AS celkem
FROM TABLE("DEMO_Sub_Zaklad"(19.99,3)) AS a
CROSS JOIN TABLE("DEMO_Sub_Dan"(19.99,3,21)) AS b
CROSS JOIN TABLE("DEMO_Sub_Celkem"(19.99,3,21)) AS c
ORDER BY test_id
