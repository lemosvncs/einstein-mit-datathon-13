-- AWS Athena
with cid_social as (
	SELECT transform(
			regexp_extract_all(icd_mentioned, '(\w\d+\.\d+)'),
			x->replace(x, '.', '')
		) as cid,
		*
	FROM "mimic"."posts"
),
cid as (
	select subject_id,
		hadm_id,
		array_agg(icd_code) as cid
	from "mimic"."diagnoses_icd"
	group by subject_id,
		hadm_id
),
res as (
	select distinct -- dt.charttime,
		-- dt.storetime,
		array_agg(distinct username) as username,
		array_agg(distinct text) as posts
	from cid
		join cid_social on cid.cid = cid_social.cid
		left join "mimic".patients pat on pat.subject_id = cid.subject_id
	group by cid.subject_id
)
select *
from res
where cardinality(username) = 1 -- left join "mimic"."datetimeevents" dt on dt.subject_id = cid.subject_id
	-- where date(cid_social.date) between date_add('day', -7, date(dt.charttime)) and date_add('day', 7, date(dt.storetime))