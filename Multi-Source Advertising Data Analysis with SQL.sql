with ads_1 as (
	select 
		ad_date, 
		'google_ads' as media_source,
		spend,
		impressions,
		reach,
		clicks,
		leads,
		value
	from google_ads_basic_daily
	
	union all

	select 
		ad_date, 
		'facebook_ads' as media_source,
		spend,
		impressions,
		reach,
		clicks,
		leads,
		value
	from facebook_ads_basic_daily
)

select	
		ad_date,
		media_source,
		sum(spend) as total_cost, 
		sum (impressions) as total_impressions, 
		sum(clicks) as total_clicks, 
		sum(value) as total_value
from ads_1
group by ad_date, media_source 
order by ad_date;
