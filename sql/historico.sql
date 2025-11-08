with ce as (
	select subject_id,
		array_agg(distinct 
			'<chart-event> ' || i.label || ': ' || cast(ce.valuenum as varchar) || ' ' || ce.valueuom
		) as chart_event
	from "mimic"."chartevents" ce
		left join "mimic"."d_items" i on i.itemid = ce.itemid
	where ce.value is not null
	group by subject_id
),
pat as (
	select subject_id,
		max(pat.gender) as gender,
		max(pat.anchor_age) as anchor_age
	FROM "mimic"."patients" pat
	group by pat.subject_id
),

pe as (
	SELECT array_agg(distinct 
			'<procedure>: ' || coalesce(i.label, '') || pe.starttime || ' = ' || cast(pe.value as varchar) || ' ' || coalesce(pe.valueuom, '') || ' ' || coalesce(pe.locationcategory, '') 
		) as procedure_events,
		pe.subject_id,
		avg(pe.patientweight) as weight
	FROM "mimic"."procedureevents" pe
		left join d_items i on i.itemid = pe.itemid
		group by pe.subject_id
)

SELECT pat.subject_id,
	round(pe.weight, 2) as weight,
	gender,
	anchor_age,
	ce.chart_event,
	pe.procedure_events
	
FROM pat
	left join ce on ce.subject_id = pat.subject_id
	left join pe on pe.subject_id = pat.subject_id
limit 10;