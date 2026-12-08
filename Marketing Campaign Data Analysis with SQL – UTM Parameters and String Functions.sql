with facebook_ads as (
	select 
		fbd.ad_date,
		fbd.url_parameters,
		fbd.spend,
		fbd.impressions,
		fbd.reach,
		fbd.clicks,
		fbd.leads,
		fbd.value
	from facebook_ads_basic_daily fbd
	left join facebook_adset fa on fa.adset_id = fbd.adset_id
	left join facebook_campaign fc on fc.campaign_id = fbd.campaign_id 
),
all_ads_data as (
	select 
		ad_date,
		url_parameters,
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
		url_parameters,
		spend,
		impressions,
		reach,
		clicks,
		leads,
		value
	from facebook_ads
)
select ad_date,
	 case
     when lower(substring(url_parameters from 'utm_campaign=([^&]*)')) = 'nan' then null
     else lower(substring(url_parameters from 'utm_campaign=([^&]*)'))
 end as utm_campaign_value,
 sum(coalesce(spend,0)) as total_spend,
 sum(coalesce(impressions,0)) as total_impressions,
 sum(coalesce(clicks,0)) as total_clicks,
 sum(coalesce(value,0)) as total_value,
 case 
 	when sum(impressions) > 0 then round(sum(clicks)*100/sum(impressions),2)
 	else 0
 end as ctr,
  case 
 	when sum(clicks) > 0 then round(sum(spend)/sum(clicks),2)
 	else 0
 end as cpc,
  case 
 	when sum(impressions) > 0 then round(sum(spend)*1000/sum(impressions),2)
 	else 0
 end as cpm,
  case 
 	when sum(spend) > 0 then round(((sum(value)-sum(spend))*100/sum(spend)),2)
 	else 0
 end as romi
 from all_ads_data
 group by ad_date, utm_campaign_value
 order by ad_date desc;
 
 
 
 






