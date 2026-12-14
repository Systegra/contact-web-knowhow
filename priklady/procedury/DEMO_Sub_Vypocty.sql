-- NexusDB, profil DEMO. Vytvoreni tri funkci pro radek Subdodavek.
-- Pred spustenim overte, zda funkce jiz neexistuji. Skript je neprepisuje.
CREATE FUNCTION "DEMO_Sub_Zaklad"
(NUMBER1 double precision, NUMBER2 double precision)
RETURNS TABLE
READS SQL DATA
BEGIN
    DECLARE z double precision;
    SET z=COALESCE(NUMBER1,0)*COALESCE(NUMBER2,0)*100;
    SET z=CASE WHEN z<0 THEN -FLOOR(-z+0.500000001) ELSE FLOOR(z+0.500000001) END;
    RETURN SELECT TOP 1 z/100.0 AS result FROM profilset;
END;

CREATE FUNCTION "DEMO_Sub_Dan"
(NUMBER1 double precision, NUMBER2 double precision, TABDATA_6060_39 int)
RETURNS TABLE
READS SQL DATA
BEGIN
    DECLARE z double precision;
    DECLARE d double precision;
    SET z=COALESCE(NUMBER1,0)*COALESCE(NUMBER2,0)*100;
    SET z=CASE WHEN z<0 THEN -FLOOR(-z+0.500000001) ELSE FLOOR(z+0.500000001) END;
    SET d=z*COALESCE(TABDATA_6060_39,0)/100.0;
    SET d=CASE WHEN d<0 THEN -FLOOR(-d+0.500000001) ELSE FLOOR(d+0.500000001) END;
    RETURN SELECT TOP 1 d/100.0 AS result FROM profilset;
END;

CREATE FUNCTION "DEMO_Sub_Celkem"
(NUMBER1 double precision, NUMBER2 double precision, TABDATA_6060_39 int)
RETURNS TABLE
READS SQL DATA
BEGIN
    DECLARE z double precision;
    DECLARE d double precision;
    SET z=COALESCE(NUMBER1,0)*COALESCE(NUMBER2,0)*100;
    SET z=CASE WHEN z<0 THEN -FLOOR(-z+0.500000001) ELSE FLOOR(z+0.500000001) END;
    SET d=z*COALESCE(TABDATA_6060_39,0)/100.0;
    SET d=CASE WHEN d<0 THEN -FLOOR(-d+0.500000001) ELSE FLOOR(d+0.500000001) END;
    RETURN SELECT TOP 1 (z+d)/100.0 AS result FROM profilset;
END
