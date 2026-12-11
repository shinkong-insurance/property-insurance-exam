-- ============================================================
-- 產險站：單位標準化（2026-12-12）
--   * 外勤：登入時從標準清單選單位（3 部室／26 區部／199 單位），員編＝電腦編號
--   * 內勤／專銷／多元通路：選身分別＋自填部門（統計學習成效與網站效果）
--   * 後台統計增加 部室／區部／身分別
-- 套用：Supabase Dashboard → SQL Editor → 貼上整份 → Run（可重複執行）
-- 需在 20261211_prop_backend.sql 之後執行。回滾見最下方。
-- ============================================================

-- 標準單位對照表與自動對應函數（由 exam-ops/units/build_units_sql.py 產生，請勿手改）
-- 來源：【統計】202612_外幣測驗統計.xls／持證率_單位（現職更新至 20261125）
-- 可重複執行：每次會以最新名單覆蓋 units_ref
create table if not exists public.units_ref (
  ord         integer not null,
  dept        text not null,
  dept_code   text,
  region      text not null,
  region_code text,
  unit        text primary key
);
alter table public.units_ref enable row level security;
revoke all on public.units_ref from anon, public;
grant select on public.units_ref to authenticated;
drop policy if exists units_ref_read on public.units_ref;
create policy units_ref_read on public.units_ref for select to authenticated using (true);

delete from public.units_ref;
insert into public.units_ref (ord, dept, dept_code, region, region_code, unit) values
(1,'營業推展部','A0F000','士林區部','AD4000','士林通訊處'),
(2,'營業推展部','A0F000','士林區部','AD4000','天母通訊處'),
(3,'營業推展部','A0F000','士林區部','AD4000','文林通訊處'),
(4,'營業推展部','A0F000','士林區部','AD4000','北投通訊處'),
(5,'營業推展部','A0F000','士林區部','AD4000','石牌通訊處'),
(6,'營業推展部','A0F000','士林區部','AD4000','淡水通訊處'),
(7,'營業推展部','A0F000','士林區部','AD4000','淡江通訊處'),
(8,'營業推展部','A0F000','士林區部','AD4000','陽明通訊處'),
(9,'營業推展部','A0F000','士林區部','AD4000','圓山通訊處'),
(10,'營業推展部','A0F000','大文區部','APS000','木柵通訊處'),
(11,'營業推展部','A0F000','大文區部','APS000','永和通訊處'),
(12,'營業推展部','A0F000','大文區部','APS000','和興通訊處'),
(13,'營業推展部','A0F000','大文區部','APS000','景平通訊處'),
(14,'營業推展部','A0F000','大文區部','APS000','景安通訊處'),
(15,'營業推展部','A0F000','大文區部','APS000','景美通訊處'),
(16,'營業推展部','A0F000','大文區部','APS000','新店通訊處'),
(17,'營業推展部','A0F000','中山區部','A2B000','大新通訊處'),
(18,'營業推展部','A0F000','中山區部','A2B000','仰德通訊處'),
(19,'營業推展部','A0F000','中山區部','A2B000','仰賢通訊處'),
(20,'營業推展部','A0F000','中山區部','A2B000','宏業通訊處'),
(21,'營業推展部','A0F000','中山區部','A2B000','宏德通訊處'),
(22,'營業推展部','A0F000','中山區部','A2B000','信義通訊處'),
(23,'營業推展部','A0F000','中壢區部','ADS000','中壢通訊處'),
(24,'營業推展部','A0F000','中壢區部','ADS000','平鎮通訊處'),
(25,'營業推展部','A0F000','中壢區部','ADS000','楊梅通訊處'),
(26,'營業推展部','A0F000','中壢區部','ADS000','龍潭通訊處'),
(27,'營業推展部','A0F000','中壢區部','ADS000','壢富通訊處'),
(28,'營業推展部','A0F000','中壢區部','ADS000','觀音通訊處'),
(29,'營業推展部','A0F000','宜花區部','ADJ000','玉里通訊處'),
(30,'營業推展部','A0F000','宜花區部','ADJ000','宜成通訊處'),
(31,'營業推展部','A0F000','宜花區部','ADJ000','宜和通訊處'),
(32,'營業推展部','A0F000','宜花區部','ADJ000','宜泰通訊處'),
(33,'營業推展部','A0F000','宜花區部','ADJ000','宜興通訊處'),
(34,'營業推展部','A0F000','宜花區部','ADJ000','花市通訊處'),
(35,'營業推展部','A0F000','宜花區部','ADJ000','保吉通訊處'),
(36,'營業推展部','A0F000','宜花區部','ADJ000','礁溪通訊處'),
(37,'營業推展部','A0F000','宜花區部','ADJ000','羅東通訊處'),
(38,'營業推展部','A0F000','宜花區部','ADJ000','羅興通訊處'),
(39,'營業推展部','A0F000','松信區部','APQ000','大安通訊處'),
(40,'營業推展部','A0F000','松信區部','APQ000','台欣通訊處'),
(41,'營業推展部','A0F000','松信區部','APQ000','安和通訊處'),
(42,'營業推展部','A0F000','松信區部','APQ000','宏揚通訊處'),
(43,'營業推展部','A0F000','松信區部','APQ000','和平通訊處'),
(44,'營業推展部','A0F000','松信區部','APQ000','螢橋通訊處'),
(45,'營業推展部','A0F000','板橋區部','ADR000','三和通訊處'),
(46,'營業推展部','A0F000','板橋區部','ADR000','大漢通訊處'),
(47,'營業推展部','A0F000','板橋區部','ADR000','板盛通訊處'),
(48,'營業推展部','A0F000','板橋區部','ADR000','板富通訊處'),
(49,'營業推展部','A0F000','板橋區部','ADR000','板榮通訊處'),
(50,'營業推展部','A0F000','板橋區部','ADR000','重陽通訊處'),
(51,'營業推展部','A0F000','板橋區部','ADR000','新盛通訊處'),
(52,'營業推展部','A0F000','桃園區部','AD5000','八德通訊處'),
(53,'營業推展部','A0F000','桃園區部','AD5000','大園通訊處'),
(54,'營業推展部','A0F000','桃園區部','AD5000','桃一通訊處'),
(55,'營業推展部','A0F000','桃園區部','AD5000','桃揚通訊處'),
(56,'營業推展部','A0F000','桃園區部','AD5000','新桃通訊處'),
(57,'營業推展部','A0F000','桃園區部','AD5000','龜山通訊處'),
(58,'營業推展部','A0F000','桃園區部','AD5000','蘆竹通訊處'),
(59,'營業推展部','A0F000','基隆區部','ADA000','七堵通訊處'),
(60,'營業推展部','A0F000','基隆區部','ADA000','內湖通訊處'),
(61,'營業推展部','A0F000','基隆區部','ADA000','汐止通訊處'),
(62,'營業推展部','A0F000','基隆區部','ADA000','金山通訊處'),
(63,'營業推展部','A0F000','基隆區部','ADA000','信隆通訊處'),
(64,'營業推展部','A0F000','基隆區部','ADA000','南港通訊處'),
(65,'營業推展部','A0F000','基隆區部','ADA000','海昌通訊處'),
(66,'營業推展部','A0F000','新莊區部','ADZ000','五股通訊處'),
(67,'營業推展部','A0F000','新莊區部','ADZ000','重和通訊處'),
(68,'營業推展部','A0F000','新莊區部','ADZ000','泰山通訊處'),
(69,'營業推展部','A0F000','新莊區部','ADZ000','菜寮通訊處'),
(70,'營業推展部','A0F000','新莊區部','ADZ000','新泰通訊處'),
(71,'營業推展部','A0F000','新莊區部','ADZ000','新榮通訊處'),
(72,'營業推展部','A0F000','新莊區部','ADZ000','新興通訊處'),
(73,'營業推展部','A0F000','新莊區部','ADZ000','蘆洲通訊處'),
(74,'營業推展部','A0F000','樹林區部','A3J000','三峽通訊處'),
(75,'營業推展部','A0F000','樹林區部','A3J000','土城通訊處'),
(76,'營業推展部','A0F000','樹林區部','A3J000','樹昌通訊處'),
(77,'營業推展部','A0F000','樹林區部','A3J000','樹林通訊處'),
(78,'營業推展部','A0F000','樹林區部','A3J000','樹達通訊處'),
(79,'營業推展部','A0F000','樹林區部','A3J000','鶯歌通訊處'),
(80,'業務推展部','A0E000','南投區部','A2J000','名間通訊處'),
(81,'業務推展部','A0E000','南投區部','A2J000','竹山通訊處'),
(82,'業務推展部','A0E000','南投區部','A2J000','投欣通訊處'),
(83,'業務推展部','A0E000','南投區部','A2J000','南投通訊處'),
(84,'業務推展部','A0E000','南投區部','A2J000','埔里通訊處'),
(85,'業務推展部','A0E000','南投區部','A2J000','埔欣通訊處'),
(86,'業務推展部','A0E000','南投區部','A2J000','草屯通訊處'),
(87,'業務推展部','A0E000','南投區部','A2J000','草欣通訊處'),
(88,'業務推展部','A0E000','員林區部','A2N000','北斗通訊處'),
(89,'業務推展部','A0E000','員林區部','A2N000','田中通訊處'),
(90,'業務推展部','A0E000','員林區部','A2N000','西螺通訊處'),
(91,'業務推展部','A0E000','員林區部','A2N000','社頭通訊處'),
(92,'業務推展部','A0E000','員林區部','A2N000','虎尾通訊處'),
(93,'業務推展部','A0E000','員林區部','A2N000','員成通訊處'),
(94,'業務推展部','A0E000','員林區部','A2N000','員昌通訊處'),
(95,'業務推展部','A0E000','員林區部','A2N000','員林通訊處'),
(96,'業務推展部','A0E000','復興區部','A2D000','中欣通訊處'),
(97,'業務推展部','A0E000','復興區部','A2D000','中泰通訊處'),
(98,'業務推展部','A0E000','復興區部','A2D000','中嘉通訊處'),
(99,'業務推展部','A0E000','復興區部','A2D000','中榮通訊處'),
(100,'業務推展部','A0E000','復興區部','A2D000','五權通訊處'),
(101,'業務推展部','A0E000','復興區部','A2D000','太平通訊處'),
(102,'業務推展部','A0E000','復興區部','A2D000','文昌通訊處'),
(103,'業務推展部','A0E000','復興區部','A2D000','烏日通訊處'),
(104,'業務推展部','A0E000','復興區部','A2D000','霧峰通訊處'),
(105,'業務推展部','A0E000','惠國區部','ADH000','中昌通訊處'),
(106,'業務推展部','A0E000','惠國區部','ADH000','中南通訊處'),
(107,'業務推展部','A0E000','惠國區部','ADH000','中盛通訊處'),
(108,'業務推展部','A0E000','惠國區部','ADH000','民權通訊處'),
(109,'業務推展部','A0E000','惠國區部','ADH000','永昌通訊處'),
(110,'業務推展部','A0E000','惠國區部','ADH000','沙鹿通訊處'),
(111,'業務推展部','A0E000','惠國區部','ADH000','清水通訊處'),
(112,'業務推展部','A0E000','惠國區部','ADH000','清新通訊處'),
(113,'業務推展部','A0E000','新苗區部','A2C000','文苑通訊處'),
(114,'業務推展部','A0E000','新苗區部','A2C000','竹一通訊處'),
(115,'業務推展部','A0E000','新苗區部','A2C000','竹北通訊處'),
(116,'業務推展部','A0E000','新苗區部','A2C000','竹東通訊處'),
(117,'業務推展部','A0E000','新苗區部','A2C000','苗盛通訊處'),
(118,'業務推展部','A0E000','新苗區部','A2C000','苗富通訊處'),
(119,'業務推展部','A0E000','新苗區部','A2C000','新昌通訊處'),
(120,'業務推展部','A0E000','新苗區部','A2C000','新福通訊處'),
(121,'業務推展部','A0E000','新苗區部','A2C000','新豐通訊處'),
(122,'業務推展部','A0E000','新苗區部','A2C000','頭份通訊處'),
(123,'業務推展部','A0E000','彰化區部','ADC000','二林通訊處'),
(124,'業務推展部','A0E000','彰化區部','ADC000','秀水通訊處'),
(125,'業務推展部','A0E000','彰化區部','ADC000','和美通訊處'),
(126,'業務推展部','A0E000','彰化區部','ADC000','鹿港通訊處'),
(127,'業務推展部','A0E000','彰化區部','ADC000','鹿興通訊處'),
(128,'業務推展部','A0E000','彰化區部','ADC000','溪湖通訊處'),
(129,'業務推展部','A0E000','彰化區部','ADC000','彰市通訊處'),
(130,'業務推展部','A0E000','彰化區部','ADC000','彰昌通訊處'),
(131,'業務推展部','A0E000','豐原區部','ADD000','大甲通訊處'),
(132,'業務推展部','A0E000','豐原區部','ADD000','大雅通訊處'),
(133,'業務推展部','A0E000','豐原區部','ADD000','甲昌通訊處'),
(134,'業務推展部','A0E000','豐原區部','ADD000','東勢通訊處'),
(135,'業務推展部','A0E000','豐原區部','ADD000','潭子通訊處'),
(136,'業務推展部','A0E000','豐原區部','ADD000','豐東通訊處'),
(137,'業務推展部','A0E000','豐原區部','ADD000','豐原通訊處'),
(138,'業務推展部','A0E000','豐原區部','ADD000','豐榮通訊處'),
(139,'業務開發部','A0M000','台東區部','ADU000','東市通訊處'),
(140,'業務開發部','A0M000','台東區部','ADU000','東昌通訊處'),
(141,'業務開發部','A0M000','台東區部','ADU000','東勝通訊處'),
(142,'業務開發部','A0M000','台東區部','ADU000','東鑫通訊處'),
(143,'業務開發部','A0M000','南市區部','A2M000','大誠通訊處'),
(144,'業務開發部','A0M000','南市區部','A2M000','文和通訊處'),
(145,'業務開發部','A0M000','南市區部','A2M000','文賢通訊處'),
(146,'業務開發部','A0M000','南市區部','A2M000','永康通訊處'),
(147,'業務開發部','A0M000','南市區部','A2M000','永勝通訊處'),
(148,'業務開發部','A0M000','南市區部','A2M000','立人通訊處'),
(149,'業務開發部','A0M000','南市區部','A2M000','安順通訊處'),
(150,'業務開發部','A0M000','南市區部','A2M000','崇明通訊處'),
(151,'業務開發部','A0M000','南市區部','A2M000','崇德通訊處'),
(152,'業務開發部','A0M000','南都區部','ADM000','佳里通訊處'),
(153,'業務開發部','A0M000','南都區部','ADM000','官田通訊處'),
(154,'業務開發部','A0M000','南都區部','ADM000','麻豆通訊處'),
(155,'業務開發部','A0M000','南都區部','ADM000','新化通訊處'),
(156,'業務開發部','A0M000','南都區部','ADM000','新益通訊處'),
(157,'業務開發部','A0M000','南都區部','ADM000','新營通訊處'),
(158,'業務開發部','A0M000','南都區部','ADM000','學甲通訊處'),
(159,'業務開發部','A0M000','南都區部','ADM000','關廟通訊處'),
(160,'業務開發部','A0M000','屏東區部','A2X000','里港通訊處'),
(161,'業務開發部','A0M000','屏東區部','A2X000','東港通訊處'),
(162,'業務開發部','A0M000','屏東區部','A2X000','屏欣通訊處'),
(163,'業務開發部','A0M000','屏東區部','A2X000','屏揚通訊處'),
(164,'業務開發部','A0M000','屏東區部','A2X000','屏榮通訊處'),
(165,'業務開發部','A0M000','屏東區部','A2X000','恆春通訊處'),
(166,'業務開發部','A0M000','屏東區部','A2X000','潮州通訊處'),
(167,'業務開發部','A0M000','高市區部','ADN000','九如通訊處'),
(168,'業務開發部','A0M000','高市區部','ADN000','三民通訊處'),
(169,'業務開發部','A0M000','高市區部','ADN000','永達通訊處'),
(170,'業務開發部','A0M000','高市區部','ADN000','前金通訊處'),
(171,'業務開發部','A0M000','高市區部','ADN000','苓雅通訊處'),
(172,'業務開發部','A0M000','高市區部','ADN000','高三通訊處'),
(173,'業務開發部','A0M000','高市區部','ADN000','凱旋通訊處'),
(174,'業務開發部','A0M000','高市區部','ADN000','新雅通訊處'),
(175,'業務開發部','A0M000','高市區部','ADN000','鼓山通訊處'),
(176,'業務開發部','A0M000','高都區部','AD6000','仁武通訊處'),
(177,'業務開發部','A0M000','高都區部','AD6000','岡山通訊處'),
(178,'業務開發部','A0M000','高都區部','AD6000','阿蓮通訊處'),
(179,'業務開發部','A0M000','高都區部','AD6000','馬公通訊處'),
(180,'業務開發部','A0M000','高都區部','AD6000','梓官通訊處'),
(181,'業務開發部','A0M000','高都區部','AD6000','楠梓通訊處'),
(182,'業務開發部','A0M000','高都區部','AD6000','路竹通訊處'),
(183,'業務開發部','A0M000','高都區部','AD6000','旗山通訊處'),
(184,'業務開發部','A0M000','雲嘉區部','ADW000','斗六通訊處'),
(185,'業務開發部','A0M000','雲嘉區部','ADW000','斗南通訊處'),
(186,'業務開發部','A0M000','雲嘉區部','ADW000','北港通訊處'),
(187,'業務開發部','A0M000','雲嘉區部','ADW000','民雄通訊處'),
(188,'業務開發部','A0M000','雲嘉區部','ADW000','白河通訊處'),
(189,'業務開發部','A0M000','雲嘉區部','ADW000','崙背通訊處'),
(190,'業務開發部','A0M000','雲嘉區部','ADW000','嘉明通訊處'),
(191,'業務開發部','A0M000','雲嘉區部','ADW000','嘉興通訊處'),
(192,'業務開發部','A0M000','鳳山區部','ADF000','大發通訊處'),
(193,'業務開發部','A0M000','鳳山區部','ADF000','五甲通訊處'),
(194,'業務開發部','A0M000','鳳山區部','ADF000','林園通訊處'),
(195,'業務開發部','A0M000','鳳山區部','ADF000','金門通訊處'),
(196,'業務開發部','A0M000','鳳山區部','ADF000','鳥松通訊處'),
(197,'業務開發部','A0M000','鳳山區部','ADF000','福港通訊處'),
(198,'業務開發部','A0M000','鳳山區部','ADF000','鳳南通訊處'),
(199,'業務開發部','A0M000','鳳山區部','ADF000','鳳興通訊處');

-- 自填單位文字 → (level, dept, region, unit)
--   level: unit（對到通訊處）/ region（只對到區部）/ dept（只對到部室）/ internal（像內勤）/ none
create or replace function public.std_unit(p_text text,
  out level text, out dept text, out region text, out unit text)
language plpgsql stable set search_path = public as $$
#variable_conflict use_column
declare
  s text := replace(regexp_replace(coalesce(p_text, ''), '[[:space:]\-－/／、,，．.]', '', 'g'), '新光', '');
  s_unit text;
  rh record;
  rx text;
  u record;
begin
  level := 'none';
  if s = '' then return; end if;
  -- 「XX區」字樣 → 區部
  select r.dept, r.region, replace(r.region, '區部', '') core into rh
    from (select distinct dept, region, min(ord) o from units_ref group by 1, 2) r
   where strpos(s, replace(r.region, '區部', '') || '區') > 0
   order by length(replace(r.region, '區部', '')) desc, r.o limit 1;
  s_unit := s;
  if found then
    select '(' || string_agg(distinct replace(region, '區部', ''), '|') || ')區部?' into rx from units_ref;
    s_unit := regexp_replace(s, rx, '', 'g');
  end if;
  -- 找單位：同時出現多個時取最右邊（先寫區部再寫單位的習慣），同位置取較長者
  select x.dept, x.region, x.unit into u from (
    select ur.*, replace(ur.unit, '通訊處', '') core,
           length(s_unit) - strpos(reverse(s_unit), reverse(replace(ur.unit, '通訊處', ''))) - length(replace(ur.unit, '通訊處', '')) + 2 lastpos
      from units_ref ur
     where strpos(s_unit, replace(ur.unit, '通訊處', '')) > 0) x
   order by (rh.region is not null and x.region = rh.region) desc, x.lastpos desc, length(x.core) desc, x.ord
   limit 1;
  if found then
    level := 'unit'; dept := u.dept; region := u.region; unit := u.unit; return;
  end if;
  if rh.region is null then
    select r.dept, r.region, replace(r.region, '區部', '') core into rh
      from (select distinct dept, region, min(ord) o from units_ref group by 1, 2) r
     where left(s, length(replace(r.region, '區部', ''))) = replace(r.region, '區部', '')
       and length(s) <= length(replace(r.region, '區部', '')) + 2
     order by length(replace(r.region, '區部', '')) desc, r.o limit 1;
  end if;
  if rh.region is not null then
    level := 'region'; dept := rh.dept; region := rh.region; return;
  end if;
  select d.dept into std_unit.dept from (select distinct ur.dept from units_ref ur) d
   where strpos(s, replace(d.dept, '部', '')) > 0 limit 1;
  if std_unit.dept is not null then level := 'dept'; return; end if;
  if exists (select 1 from unnest(array['訓練','總公司','內勤','人資','行政','專銷','多元','銀保','經代']) h where strpos(s, h) > 0) then level := 'internal'; end if;
end;
$$;
grant execute on function public.std_unit(text) to authenticated;

-- ---------- 學員欄位 ----------
alter table public.students
  add column if not exists channel    text not null default '外勤',
  add column if not exists dept       text,
  add column if not exists region     text,
  add column if not exists unit_std   text,
  add column if not exists unit_match text;
alter table public.students drop constraint if exists students_channel_chk;
alter table public.students add constraint students_channel_chk
  check (channel in ('外勤', '內勤', '專銷', '多元通路'));

-- 既有學員回填（手動指定過的不動）
update public.students s
   set unit_match = r.level, dept = r.dept, region = r.region, unit_std = r.unit,
       channel = case when r.level = 'internal' then '內勤' else s.channel end
  from public.students s2, lateral public.std_unit(s2.unit_name) r
 where s.id = s2.id and coalesce(s.unit_match, '') <> 'manual';

-- ---------- 登入（加 p_channel；外勤單位必須是標準清單裡的通訊處） ----------
drop function if exists public.prop_login(text, text, text, text, text);
create or replace function public.prop_login(
  p_name text, p_unit text, p_employee_id text, p_device text,
  p_user_agent text default null, p_channel text default '外勤')
returns json language plpgsql security definer set search_path = public as $$
declare
  v_name text := public.prop_clean(p_name);
  v_unit text := public.prop_clean(p_unit);
  v_emp  text := upper(replace(public.prop_clean(p_employee_id), ' ', ''));
  v_ch   text := coalesce(nullif(public.prop_clean(p_channel), ''), '外勤');
  v_dept text;
  v_region text;
  v_unit_std text;
  v_student record;
  v_token uuid;
begin
  if p_device is null or length(p_device) < 4 or length(p_device) > 100 then
    return json_build_object('result', 'error');
  end if;
  if v_ch not in ('外勤', '內勤', '專銷', '多元通路') then
    return json_build_object('result', 'invalid', 'field', 'channel');
  end if;
  if v_ch = '外勤' then
    select dept, region, unit into v_dept, v_region, v_unit_std from public.units_ref where unit = v_unit;
    if v_unit_std is null then
      return json_build_object('result', 'invalid', 'field', 'unit');
    end if;
  elsif length(v_unit) < 1 or length(v_unit) > 40 then
    return json_build_object('result', 'invalid', 'field', 'unit');
  end if;
  if v_emp !~ '^[A-Z0-9-]{1,20}$' then
    return json_build_object('result', 'invalid', 'field', 'employee_id');
  end if;
  if length(v_name) < 1 or length(v_name) > 30 then
    return json_build_object('result', 'invalid', 'field', 'name');
  end if;

  insert into public.students (name, unit_name, employee_id, channel, dept, region, unit_std, unit_match)
  values (v_name, v_unit, v_emp, v_ch, v_dept, v_region, v_unit_std,
          case when v_ch = '外勤' then 'unit' else 'internal' end)
  on conflict (employee_id, unit_name, name) do update
     set channel = excluded.channel, dept = excluded.dept, region = excluded.region,
         unit_std = excluded.unit_std, unit_match = excluded.unit_match
  returning id, is_active into v_student;

  if not v_student.is_active then
    return json_build_object('result', 'disabled');
  end if;

  insert into public.student_sessions (student_id, device_id, user_agent)
  values (v_student.id, p_device, left(p_user_agent, 300))
  on conflict (student_id, device_id)
    do update set last_seen_at = now(), user_agent = excluded.user_agent
  returning id into v_token;

  update public.students set login_count = login_count + 1, last_seen_at = now() where id = v_student.id;
  insert into public.daily_activity (student_id, day, visits)
  values (v_student.id, public.prop_today(), 1)
  on conflict (student_id, day) do update set visits = daily_activity.visits + 1;

  return json_build_object('result', 'success', 'token', v_token, 'name', v_name, 'unit_name', v_unit,
    'employee_id', v_emp, 'channel', v_ch, 'region', v_region, 'dept', v_dept);
end;
$$;
revoke all on function public.prop_login(text, text, text, text, text, text) from public;
grant execute on function public.prop_login(text, text, text, text, text, text) to anon, authenticated;

-- ---------- 後台統計（加 部室／區部／身分別） ----------
create or replace function public.admin_units_overview()
returns json language plpgsql stable security invoker set search_path = public as $$
begin
  if not public.is_exam_admin() then raise exception 'not authorized'; end if;
  return json_build_object(
    'units_total', (select count(*) from units_ref),
    'units_covered', (select count(distinct unit_std) from students where channel = '外勤' and unit_std is not null),
    'by_channel', (select coalesce(json_agg(x order by x.ord), '[]') from (
        select c.channel, c.ord,
               count(s.id) as students,
               count(s.id) filter (where s.last_seen_at >= now() - interval '30 days') as active_30d,
               coalesce(sum(a.answers), 0) as answers, coalesce(sum(a.correct), 0) as correct,
               coalesce(sum(e.exams), 0) as exams, coalesce(sum(e.passed), 0) as exams_passed
          from (values ('外勤', 1), ('內勤', 2), ('專銷', 3), ('多元通路', 4)) c(channel, ord)
          left join students s on s.channel = c.channel
          left join (select student_id, count(*) answers, count(*) filter (where is_correct) correct
                       from answer_logs group by 1) a on a.student_id = s.id
          left join (select student_id, count(*) exams, count(*) filter (where passed) passed
                       from exam_records group by 1) e on e.student_id = s.id
         group by c.channel, c.ord) x),
    'by_region', (select coalesce(json_agg(x order by x.ord), '[]') from (
        select r.dept, r.region, min(r.ord) ord, count(distinct r.unit) as units_total,
               count(distinct s.unit_std) as units_covered,
               count(distinct s.id) as students,
               count(distinct s.id) filter (where s.last_seen_at >= now() - interval '30 days') as active_30d,
               coalesce(sum(a.answers), 0) as answers, coalesce(sum(a.correct), 0) as correct,
               coalesce(sum(e.exams), 0) as exams, coalesce(sum(e.passed), 0) as exams_passed
          from units_ref r
          left join students s on s.unit_std = r.unit and s.channel = '外勤'
          left join (select student_id, count(*) answers, count(*) filter (where is_correct) correct
                       from answer_logs group by 1) a on a.student_id = s.id
          left join (select student_id, count(*) exams, count(*) filter (where passed) passed
                       from exam_records group by 1) e on e.student_id = s.id
         group by r.dept, r.region) x),
    'by_unit', (select coalesce(json_agg(x order by x.ord), '[]') from (
        select r.ord, r.dept, r.region, r.unit, count(s.id) as students,
               count(s.id) filter (where s.last_seen_at >= now() - interval '30 days') as active_30d,
               coalesce(sum(a.answers), 0) as answers, coalesce(sum(a.correct), 0) as correct,
               coalesce(sum(e.exams), 0) as exams, coalesce(sum(e.passed), 0) as exams_passed
          from units_ref r
          join students s on s.unit_std = r.unit and s.channel = '外勤'
          left join (select student_id, count(*) answers, count(*) filter (where is_correct) correct
                       from answer_logs group by 1) a on a.student_id = s.id
          left join (select student_id, count(*) exams, count(*) filter (where passed) passed
                       from exam_records group by 1) e on e.student_id = s.id
         group by r.ord, r.dept, r.region, r.unit) x),
    'non_field_depts', (select coalesce(json_agg(x order by x.students desc), '[]') from (
        select channel, unit_name as dept_name, count(*) as students
          from students where channel <> '外勤' group by 1, 2) x));
end;
$$;
revoke all on function public.admin_units_overview() from public, anon;
grant execute on function public.admin_units_overview() to authenticated;

drop function if exists public.admin_students();
create or replace function public.admin_students()
returns table (
  id uuid, name text, unit_name text, employee_id text, is_active boolean, notes text,
  created_at timestamptz, last_seen_at timestamptz, login_count integer,
  devices bigint, active_days bigint, visits bigint,
  answers bigint, correct bigint, exams bigint, exams_passed bigint, best_full_score integer,
  channel text, dept text, region text, unit_std text)
language plpgsql stable security invoker set search_path = public as $$
#variable_conflict use_column
begin
  if not public.is_exam_admin() then raise exception 'not authorized'; end if;
  return query
  select s.id, s.name, s.unit_name, s.employee_id, s.is_active, s.notes,
         s.created_at, s.last_seen_at, s.login_count,
         coalesce(ss.n, 0), coalesce(da.days, 0), coalesce(da.visits, 0),
         coalesce(a.n, 0), coalesce(a.c, 0), coalesce(e.n, 0), coalesce(e.p, 0), e.best,
         s.channel, s.dept, s.region, s.unit_std
    from students s
    left join (select student_id, count(*) n from student_sessions group by 1) ss on ss.student_id = s.id
    left join (select student_id, count(*) filter (where visits > 0) days, sum(visits) visits
                 from daily_activity group by 1) da on da.student_id = s.id
    left join (select student_id, count(*) n, count(*) filter (where is_correct) c
                 from answer_logs group by 1) a on a.student_id = s.id
    left join (select student_id, count(*) n, count(*) filter (where passed) p,
                      max(score) filter (where kind = 'full')::int best
                 from exam_records group by 1) e on e.student_id = s.id
   order by s.last_seen_at desc nulls last;
end;
$$;
revoke all on function public.admin_students() from public, anon;
grant execute on function public.admin_students() to authenticated;

/* 回滾（回到 20261211 版；前端需同時退回上一版 index.html）：
drop function if exists public.admin_units_overview();
drop function if exists public.prop_login(text, text, text, text, text, text);
-- 再重新執行 20261211_prop_backend.sql 即可恢復舊版 prop_login / admin_students
alter table public.students drop constraint if exists students_channel_chk,
  drop column if exists channel, drop column if exists dept, drop column if exists region,
  drop column if exists unit_std, drop column if exists unit_match;
drop function if exists public.std_unit(text);
drop table if exists public.units_ref;
*/
