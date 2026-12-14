DROP ROUTINE IF EXISTS "YALE_WEB_AKCE_FakturaKon";

CREATE FUNCTION "YALE_WEB_AKCE_FakturaKon"
(NOTE_CPCN int, NOTE_CN int)
RETURNS table
READS SQL DATA
MODIFIES SQL DATA
BEGIN

//=========================================================================================================================================================
//================= POMOCNÉ PROMĚNNÉ PRO SELECT DO DOČASNÉ TABULKY =================
declare v_cpcm_vcstroje, v_cm_vcstroje, v_cpcm_mena, v_cm_mena, v_cpcm_sazba, v_cm_sazba, v_cpcm_uctovane_obdobi, v_cm_uctovane_obdobi, v_cpcm_doprava_zpet, v_cm_doprava_zpet int;

set v_cpcm_vcstroje = 1000;
set v_cm_vcstroje = 57;

set v_cpcm_mena = 1000;
set v_cm_mena = 10;

set v_cpcm_sazba = 1000;
set v_cm_sazba = 93;

set v_cpcm_uctovane_obdobi = 1000;
set v_cm_uctovane_obdobi = 163;

set v_cpcm_doprava_zpet = 1000;
set v_cm_doprava_zpet = 145;

//=====================================================
// ================= SELECT DO POMOCNÉ DOČASNÉ TABULKY =================
select *, pocetDnu * sazbaNajmu as najemCelkem into #faktury from (
select n.*, extract(day from n.enddate) as pocetDnu, stroj, mena, sazbaNajmuMes,
case
when uctovaneObdobi = 'den' then sazbaNajmuMes
when uctovaneObdobi = 'měsíc' then sazbaNajmuMes / (extract(day from DateToFirstDay(n.enddate) + interval '1' month - interval '1' day)) 
else 0
end
as sazbaNajmu, dopravaZpet,
 n1.cpcn as cpcn_vozik, n1.cn as cn_vozik, n1.NAZEV as nazev_vozik, n1.IDENT as vc_vozik
from (select * from note where NOTES_OWNER = 'NAJEMNIZAKAZKY' and cpcn = NOTE_CPCN and cn = NOTE_CN) n
     join (select cpcx, cx, value as stroj from addition where cpcm = v_cpcm_vcstroje and cm = v_cm_vcstroje)ad on ad.cpcx = n.cpcn and ad.cx = n.cn //Výrobní číslo stroje
     left join (select cpcx, cx, value as mena from addition where cpcm = v_cpcm_mena and cm =v_cm_mena)ad1 on ad1.cpcx = n.cpcn and ad1.cx = n.cn // Mena
     left join (select cpcx, cx, value as uctovaneObdobi from addition where cpcm = v_cpcm_uctovane_obdobi and cm =v_cm_uctovane_obdobi)ad2 on ad2.cpcx = n.cpcn and ad2.cx = n.cn // Uctovane obdobi
     left join (select cpcx, cx, cast(StringReplace(value, ',', '.') as double precision) as sazbaNajmuMes from addition where cpcm = v_cpcm_sazba and cm = v_cm_sazba)ad3 on ad3.cpcx = n.cpcn and ad3.cx = n.cn // Sazba nájmu
     left join (select cpcx, cx, value as dopravaZpet from addition where cpcm = v_cpcm_doprava_zpet and cm = v_cm_doprava_zpet)ad4 on ad4.cpcx = n.cpcn and ad4.cx = n.cn // Doprava Zpět
     join (select cpcn, cn, ident, nazev from note where NOTES_OWNER = '04_STROJEAZARIZENI')n1 on n1.cpcn = SplitToCPCX(ad.stroj) and n1.cn = SplitToCX(ad.stroj) //Stroj
)SE
;

//===========================================================================================================================================================
//==================================================================== HLAVIČKA FAKTURY ====================================================================
//===========================================================================================================================================================
//================= PROMĚNNÉ PRO INSERT DO HLAVIČKY FAKTURY =================
declare v_CPCR, v_CR, v_CPCT, v_CT, v_lastINC int;
declare v_year varchar(2);
declare v_ident varchar(20);
declare v_jedinecny_ident varchar(100);

set v_jedinecny_ident = case when (select top 1 ident + '_' + cast(cpcx1 as varchar(10)) + '_' + cast(cx1 as varchar(10)) from #faktury) is not null then (select top 1 cast(current_date as varchar(20)) + '_' + ident + '_' + cast(cpcx1 as varchar(10)) + '_' + cast(cx1 as varchar(10)) from #faktury) else ' ' end;
set v_CPCR = 123;
set v_CR = case when (select max(CR) from tabrow where cpcr = v_CPCR) is not null then (select max(cr) from tabrow where cpcr = v_CPCR) else 0 end;
set v_CPCT = 1000;
set v_CT = 41;
set v_lastINC = case when (select LASTVALUE from LASTINC where INCNAME = 'TAB_1000_41' and "year" = extract(year from current_date)) is not null 
    then (select LASTVALUE from LASTINC where INCNAME = 'TAB_1000_41' and "year" = extract(year from current_date)) + 1 else 1 
    end;
set v_year = substring(cast(extract(year from current_date) as varchar(4)) from 3 for 2);
set v_ident = v_year + 'DFA' + AddZeros(cast(v_lastINC as varchar(4)), 4);
//==========================================================================
// ================= VLOŽENÍ DO HLAVIČKY FAKTURY ================= 
if exists 
   (select * from #faktury where v_jedinecny_ident in (select cast(date2 as varchar(20)) + '_' + text2 + '_' + cast(cpcx as varchar(10)) + '_' + cast(cx as varchar(10)) from tabrow where cpct = v_CPCT and ct = v_CT)) 
then 
     select top 1 'Řádek je již vložen' as STATUS from firm;
else
   insert into tabrow(ID, CPCR, CR, CPCT, CT, CPCX, CX, COLOR, IDENT, CPCX1, CX1, DATE1, DATE2, TEXT1, TEXT2, NUMBER1, NUMBER2, CREATOR, LASTEDIT, CRDATE, EDDATE, SYNDATE)
   select 1, v_CPCR, v_CR+1, v_CPCT, v_CT, se.cpcx1, se.cx1, 10698588, v_ident, NOTE_CPCN, NOTE_CN, se.STARTDATE, current_date,
   substring('Fakturujeme Vám pronájem vozíku YALE, dle Nájemní smlouvy č. ' + se.IDENT + '. Období: ' + GetMonth(extract(month from se.ENDDATE)) + ' ' + cast(extract(year from se.ENDDATE) as varchar(4)) from 1 for 100),
    se.ident, se.najemCelkem, cast(null as int), '1_1SPRÁVCE', '1_1SPRÁVCE', current_timestamp, current_timestamp, current_timestamp 
   from (select top 1 * from #faktury) se;
// =============================================================== 
// ================= UPDATE POSLEDNÍHO ČÍSLA FAKTURY ================= 
if exists
   (select * from lastINC where INCNAME = 'TAB_1000_41' and "year" = extract(year from current_date))
   then
       update lastINC set lastVALUE = v_lastINC, eddate = current_timestamp where INCNAME = 'TAB_1000_41' and "year" = extract(year from current_date);
   else
       insert into lastINC(INCNAME, NOTES_OWNER, DOMNAME, "YEAR", "MONTH", "DAY", "LASTVALUE", EDDATE)
       values ('TAB_1000_41', '', '', extract(year from current_date), 0, 0, 1, current_timestamp);
end if;
// ===================================================================

// ================= SELECT CPCR, CR VLOŽENÉ HLAVIČKY ================= 
   select cpcr, cr, memoowner into #prodejce from (select cpcr, cr, cpcx, cx, text2 from tabrow where cpct = v_cpct and ct = v_ct and ident = v_ident)tr
   join #faktury s on tr.cpcx = s.cpcx1 and tr.cx = s.cx1 and s.ident = tr.text2;
// ==================================================================== 

// ================= PROMĚNNÉ PRO VLOŽENÍ DODATKU HLAVIČKY - PRODEJCE  ================= 
   declare v_CPCM, v_CM, v_CPCD, v_CD, v_TYP int;
   set v_CPCM = 1000;
   set v_CM = 554;
   set v_CPCD = 123;
   set v_CD = case when (select max(cd) from tabdata where cpcd = v_CPCD) is not null then (select max(cd) from tabdata where cpcd = v_CPCD) else 0 end;
   set v_TYP = 106;
// ================================================================================ 

// ================= VLOŽENÍ DODATKU HLAVIČKY - PRODEJCE  ================= 
   insert into tabdata (ID, CPCD, CD, CPCM, CM, TYP, CPCR, CR, VALUE, CREATOR, LASTEDIT, CRDATE, EDDATE, SYNDATE)
   select 1, v_CPCD, v_CD + 1, v_CPCM, v_CM, v_TYP, s.CPCR, s.CR, s.memoowner, '1_1SPRÁVCE', '1_1SPRÁVCE', current_timestamp, current_timestamp, current_timestamp from #prodejce s;
// =============================================================== 

//================= PROMĚNNÉ PRO VLOŽENÍ DODATKU HLAVIČKY - SPLATNOST ================= 
   set v_CPCM = 1000;
   set v_CM = 566;
   set v_CD = case when (select max(cd) from tabdata where cpcd = v_CPCD) is not null then (select max(cd) from tabdata where cpcd = v_CPCD) else 0 end;
   set v_TYP = 20;
// ================================================================================ 

// ================= VLOŽENÍ DODATKU HLAVIČKY - SPLATNOST  =================
   insert into tabdata (ID, CPCD, CD, CPCM, CM, TYP, CPCR, CR, VALUE, CREATOR, LASTEDIT, CRDATE, EDDATE, SYNDATE)
   select 1, v_CPCD, v_CD + 1, v_CPCM, v_CM, v_TYP, s.CPCR, s.CR, '14', '1_1SPRÁVCE', '1_1SPRÁVCE', current_timestamp, current_timestamp, current_timestamp from #prodejce s;
// ================================================================= 

//================= PROMĚNNÉ PRO VLOŽENÍ DODATKU HLAVIČKY - MENA =================
   declare v_cenaCelkem varchar(100);
   declare v_mena varchar(10);
   set v_mena = (select top 1 mena from #faktury);
   set v_CPCM = 1000;
   set v_CM = 578;
   set v_TYP = 101;
   set v_CD = case when (select max(cd) from tabdata where cpcd = v_CPCD) is not null then (select max(cd) from tabdata where cpcd = v_CPCD) else 0 end;

// ================= VLOŽENÍ DODATKU HLAVIČKY - MENA  =================
   
   insert into tabdata (ID, CPCD, CD, CPCM, CM, TYP, CPCR, CR, VALUE, CREATOR, LASTEDIT, CRDATE, EDDATE, SYNDATE)
   select 1, v_CPCD, v_CD + 1, v_CPCM, v_CM, v_TYP, s.CPCR, s.CR, v_mena, '1_1SPRÁVCE', '1_1SPRÁVCE', current_timestamp, current_timestamp, current_timestamp from #prodejce s;
// ================================================================= 

//  ==========================================================================================================================================================
//==================================================================== POLOŽKY FAKTURY ====================================================================
//  ==========================================================================================================================================================

//================= PROMĚNNÉ PRO VLOŽENÍ DO PODTABULKY =================
   declare v_parent_cpcr, v_parent_cr int;
   set v_parent_cpcr = (select cpcr from #prodejce);
   set v_parent_cr = (select cr from #prodejce);
   set v_CT = 42;
//=========================================================================

//================= VLOŽENÍ ŘÁDKU DO PODTABULKY - POLOŽKY FAKTURY ================= 
   set v_CR = case when (select max(CR) from tabrow where cpcr = v_CPCR) is not null then (select max(cr) from tabrow where cpcr = v_CPCR) else 0 end;
   
   insert into tabrow(ID, CPCR, CR, CPCT, CT, CPCX, CX, COLOR, IDENT, DATE1, NUMBER1, NUMBER2, TEXT1, PARENT_CPCR, PARENT_CR, CPCX1, CX1, CREATOR, LASTEDIT, CRDATE, EDDATE, SYNDATE)
   select SYSTEM_ROW#, v_CPCR, cast(null as int), v_CPCT, v_CT, se.cpcx1, se.cx1, 10698588, se.vc_vozik, se.STARTDATE, se.pocetDnu, se.sazbaNajmu,
    se.nazev_vozik, v_parent_cpcr, v_parent_cr, se.cpcn, se.cn, '1_1SPRÁVCE', '1_1SPRÁVCE', current_timestamp, current_timestamp, current_timestamp from #faktury se;
// ==================================================================================== 

//================= UPDATE CR A ID U NOVĚ VLOŽENÝCH ŘÁDKŮ ================= 
   update tabrow set cr = v_CR + id, id = 1 where cpcr = v_CPCR and cr is null and cpct = v_CPCT and ct = v_CT;
//=========================================================================== 

//================================== VKLÁDÁNÍ DODATKŮ PRO ŘÁDKY PODTABULKY ================================== 

//================= ZJIŠTĚNÍ CPCR A CR VLOŽENÝCH ŘÁDKŮ PODTABULKY ================= 
   select tr.cpcr, tr.cr, ts.* into #dodatky from #faktury ts
   join (select cpcr, cr, ident from tabrow where cpct = v_CPCT and ct = v_CT and parent_CPCR = v_parent_cpcr and parent_CR = v_parent_cr)tr on tr.ident = ts.vc_vozik;
//==================================================================================== 

// ================= PROMĚNNÉ PRO VLOŽENÍ DODATKU DO ŘÁDKU PODTABULKY - CELKEM ================= 
   set v_cm = 567;
   set v_typ = 10;
   set v_cd = case when (select max(cd) from tabdata where cpcd = v_cpcd) is not null then (select max(cd) from tabdata where cpcd = v_cpcd) else 0 end;
// ================================================================================================= 

// ================= VLOŽENÍ DODATKU DO ŘÁDKU PODTABULKY - CELKEM ================= 
   insert into tabdata (ID, CPCD, CD, CPCM, CM, TYP, CPCR, CR, VALUE, CREATOR, LASTEDIT, CRDATE, EDDATE, SYNDATE)
   select SYSTEM_ROW#, v_CPCD, cast(null as int), v_CPCM, v_CM, v_TYP, se.cpcr, se.cr, StringReplace(cast(se.najemCelkem as varchar(20)), '.', ',') , '1_1SPRÁVCE', '1_1SPRÁVCE', current_timestamp, current_timestamp, current_timestamp from #dodatky se;
// ================================================================================= 

// ================= UPDATE CD, ID U VLOŽENÉHO DODATKU - CELKEM =================
   update tabdata set cd = v_cd + id, id = 1 where cpcm = v_cpcm and cm = v_cm and cpcd = v_cpcd and cd is null;
// ============================================================================= 

//  ==========================================================================================================================================================
//==================================================================== POLOŽKY FAKTURY ====================================================================
//  ==========================================================================================================================================================

//================= VLOŽENÍ ŘÁDKU DO PODTABULKY - POLOŽKY FAKTURY ================= 
   set v_CR = case when (select max(CR) from tabrow where cpcr = v_CPCR) is not null then (select max(cr) from tabrow where cpcr = v_CPCR) else 0 end;
   
   insert into tabrow(ID, CPCR, CR, CPCT, CT, CPCX, CX, COLOR, IDENT, DATE1, NUMBER1, NUMBER2, TEXT1, PARENT_CPCR, PARENT_CR, CPCX1, CX1, CREATOR, LASTEDIT, CRDATE, EDDATE, SYNDATE)
   select SYSTEM_ROW#, v_CPCR, cast(null as int), v_CPCT, v_CT, se.cpcx1, se.cx1, 10698588, 'Dopravné 1', se.STARTDATE, 1, cast(StringReplace(se.dopravaZpet, ',', '.') as double precision),
    'Dopravné', v_parent_cpcr, v_parent_cr, se.cpcn, se.cn, '1_1SPRÁVCE', '1_1SPRÁVCE', current_timestamp, current_timestamp, current_timestamp from #faktury se;
// ==================================================================================== 
//================= UPDATE CR A ID U NOVĚ VLOŽENÝCH ŘÁDKŮ ================= 
   update tabrow set cr = v_CR + id, id = 1 where cpcr = v_CPCR and cr is null and cpct = v_CPCT and ct = v_CT;
// ============================================================================= 

//================================== VKLÁDÁNÍ DODATKŮ PRO ŘÁDKY PODTABULKY ================================== 

//================= ZJIŠTĚNÍ CPCR A CR VLOŽENÝCH ŘÁDKŮ PODTABULKY ================= 
   select tr.cpcr, tr.cr, ts.dopravaZpet into #dodatky from #faktury ts
   join (select cpcr, cr, ident from tabrow where cpct = v_CPCT and ct = v_CT and parent_CPCR = v_parent_cpcr and parent_CR = v_parent_cr and ident = 'Dopravné 1' and text1 = 'Dopravné')tr on true;
//==================================================================================== 

// ================= PROMĚNNÉ PRO VLOŽENÍ DODATKU DO ŘÁDKU PODTABULKY - CELKEM ================= 
   set v_cm = 567;
   set v_typ = 10;
   set v_cd = case when (select max(cd) from tabdata where cpcd = v_cpcd) is not null then (select max(cd) from tabdata where cpcd = v_cpcd) else 0 end;
// ================================================================================================= 

// ================= VLOŽENÍ DODATKU DO ŘÁDKU PODTABULKY - CELKEM ================= 
   insert into tabdata (ID, CPCD, CD, CPCM, CM, TYP, CPCR, CR, VALUE, CREATOR, LASTEDIT, CRDATE, EDDATE, SYNDATE)
   select SYSTEM_ROW#, v_CPCD, cast(null as int), v_CPCM, v_CM, v_TYP, se.cpcr, se.cr, se.dopravaZpet , '1_1SPRÁVCE', '1_1SPRÁVCE', current_timestamp, current_timestamp, current_timestamp from #dodatky se;
// ================================================================================= 
// ================= UPDATE CD, ID U VLOŽENÉHO DODATKU - CELKEM =================
   update tabdata set cd = v_cd + id, id = 1 where cpcm = v_cpcm and cm = v_cm and cpcd = v_cpcd and cd is null;
// ============================================================================= 

end if;

// ================ Aktualizace stavu zakázky na Vyúčtovaná ============================================
   update note set icontype=8 where NOTES_OWNER = 'NAJEMNIZAKAZKY' and cpcn = NOTE_CPCN and cn = NOTE_CN ;

  RETURN SELECT top 1 true FROM profilset;
END