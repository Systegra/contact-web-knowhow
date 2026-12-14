DROP ROUTINE IF EXISTS "Fce_SYST_PolozkyF_Celkem";

CREATE FUNCTION "Fce_SYST_PolozkyF_Celkem"
(NUMBER1 double precision, NUMBER2 double precision)
RETURNS table
READS SQL DATA
BEGIN
    DECLARE result double precision;
    SET result = (NUMBER2 * NUMBER1); // množství * jednotková cena
    RETURN SELECT TOP 1 result FROM "profilset";
END
