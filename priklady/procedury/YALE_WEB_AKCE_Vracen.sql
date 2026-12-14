DROP ROUTINE IF EXISTS "YALE_WEB_AKCE_Vracen";

CREATE FUNCTION "YALE_WEB_AKCE_Vracen"
(NOTE_CPCN int, NOTE_CN int, LOGGEDUSER_DOMNAME varchar(100))
RETURNS table
READS SQL DATA
MODIFIES SQL DATA
BEGIN

update note set icontype = 53, lastedit = '1_1SPRÁVCE', eddate = current_timestamp, syndate = current_timestamp where cpcn = NOTE_CPCN and cn = NOTE_CN;

declare stroj varchar(100);
set stroj = (select value from addition where id = 34 and cpcm = 1000 and cm = 57 and cpcx = NOTE_CPCN and cx = NOTE_CN);

update note nt set
id1 = 1,
cpcx1 = 1360,
cx1 = 4,
sort1 = 'YALE',
icontype = 34,
lastedit = '1_1SPRÁVCE', eddate = current_timestamp, syndate = current_timestamp
where MergeCPCX_CX(nt.cpcn, nt.cn) = stroj;

//==================mistoProvozu
if exists (select value from addition where id = 34 and cpcm = 1000 and cm = 33 and MergeCPCX_CX(cpcx, cx) = stroj) then
//update
update addition ad set value = '', lastedit = '1_1SPRÁVCE', eddate = current_timestamp, syndate = current_timestamp where id = 34 and cpcm = 1000 and cm = 33 and MergeCPCX_CX(cpcx, cx) = stroj;
end if;

//==================terminNajmu
if exists (select value from addition where id = 34 and cpcm = 1000 and cm = 139 and MergeCPCX_CX(cpcx, cx) = stroj) then
//update
update addition ad set value = '', lastedit = '1_1SPRÁVCE', eddate = current_timestamp, syndate = current_timestamp where id = 34 and cpcm = 1000 and cm = 139 and MergeCPCX_CX(cpcx, cx) = stroj;
end if;

//=========================================================================

//==========Ukončení kontraktu - zrušeno 15.10.2026 ===============================================================
/*
declare v_cpct_kontraktySTR, v_ct_kontraktySTR int;
declare v_cpcm_vcstroje, v_cm_vcstroje int;

set v_cpcm_vcstroje = 1000;
set v_cm_vcstroje = 57;

set v_cpct_kontraktySTR = 1000;
set v_ct_kontraktySTR = 46;

select MergeCPCX_CX(cpcr, cr) as cpcr_cr into #kontraktSTR from
(select cpcn, cn, ident from note where cpcn = NOTE_CPCN and cn = NOTE_CN)nt
join
(select cpcx, cx, value from addition where cpcm = v_cpcm_vcstroje and cm = v_cm_vcstroje)stroj
on nt.cpcn = stroj.cpcx and nt.cn = stroj.cx
join
(select cpcr, cr, MergeCPCX_CX(cpcx1, cx1) as cpcx1_cx1 from tabrow where cpct = v_cpct_kontraktySTR and ct = v_ct_kontraktySTR and color = 13229215 and text1 = 'Pronájem' and text2 = nt.ident)kontSTR
on
kontSTR.cpcx1_cx1 = stroj.value;

update tabrow set color = 13553403, eddate = current_timestamp, syndate = current_timestamp, lastedit = LOGGEDUSER_DOMNAME where cpct = v_cpct_kontraktySTR and ct = v_ct_kontraktySTR and MergeCPCX_CX(cpcr, cr) in (select cpcr_cr from #kontraktSTR);
*/

 RETURN SELECT top 1 true FROM profilset;
END
