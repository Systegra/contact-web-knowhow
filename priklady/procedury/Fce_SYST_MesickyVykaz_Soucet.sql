DROP ROUTINE IF EXISTS "Fce_SYST_MesickyVykaz_Soucet";

CREATE FUNCTION Fce_SYST_MesickyVykaz_Soucet
(
    NUMBER1 double precision, // 1
    TABDATA_10_187 double precision, // 2
    TABDATA_10_188 double precision, // 3
    TABDATA_10_189 double precision, // 4
    TABDATA_10_190 double precision, // 5
    TABDATA_10_191 double precision, // 6
    TABDATA_10_192 double precision, // 7
    TABDATA_10_193 double precision, // 8
    TABDATA_10_194 double precision, // 9
    TABDATA_10_195 double precision, // 10
    TABDATA_10_196 double precision, // 11
    TABDATA_10_197 double precision, // 12
    TABDATA_10_198 double precision, // 13
    TABDATA_10_199 double precision, // 14
    TABDATA_10_200 double precision, // 15
    TABDATA_10_201 double precision, // 16
    TABDATA_10_202 double precision, // 17
    TABDATA_10_203 double precision, // 18
    TABDATA_10_204 double precision, // 19
    TABDATA_10_205 double precision, // 20
    TABDATA_10_206 double precision, // 21
    TABDATA_10_207 double precision, // 22
    TABDATA_10_208 double precision, // 23
    TABDATA_10_209 double precision, // 24
    TABDATA_10_210 double precision, // 25
    TABDATA_10_211 double precision, // 26
    TABDATA_10_212 double precision, // 27
    TABDATA_10_213 double precision, // 28
    TABDATA_10_214 double precision, // 29
    TABDATA_10_215 double precision, // 30
    TABDATA_10_216 double precision // 31
)
RETURNS table
READS SQL DATA
BEGIN
    DECLARE result double precision;
    SET result = (
        NUMBER1 + TABDATA_10_187 + TABDATA_10_188 + TABDATA_10_189 + TABDATA_10_190
        + TABDATA_10_191 + TABDATA_10_192 + TABDATA_10_193 + TABDATA_10_194 + TABDATA_10_195
        + TABDATA_10_196 + TABDATA_10_197 + TABDATA_10_198 + TABDATA_10_199 + TABDATA_10_200
        + TABDATA_10_201 + TABDATA_10_202 + TABDATA_10_203 + TABDATA_10_204 + TABDATA_10_205
        + TABDATA_10_206 + TABDATA_10_207 + TABDATA_10_208 + TABDATA_10_209 + TABDATA_10_210
        + TABDATA_10_211 + TABDATA_10_212 + TABDATA_10_213 + TABDATA_10_214 + TABDATA_10_215
        + TABDATA_10_216
    );
    RETURN SELECT TOP 1 result FROM "profilset";
END
