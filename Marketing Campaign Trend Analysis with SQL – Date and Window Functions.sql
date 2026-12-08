--- Eski CTE--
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
),
-- Yeni CTE--
monthly_data as (
	select
		date_trunc('month', ad_date):: date as ad_month,
		case
     		when lower(substring(url_parameters from 'utm_campaign=([^&]*)')) = 'nan' then null
     		else lower(substring(url_parameters from 'utm_campaign=([^&]*)'))
 		end as utm_campaign_value,
 		
 		sum(coalesce(spend,0)) as total_cost,
 		sum(coalesce(impressions,0)) as total_impressions,
 		sum(coalesce(clicks,0)) as total_clicks,
 		sum(coalesce(value,0)) as conversion_value,
 		
 		--ctr--
 		round(case
 				when sum(impressions) > 0 then (sum(clicks):: numeric * 100 / sum(impressions))
 				else 0
 			  end, 2) as ctr,
 		
 		--cpc--
 		round(case
	 			when sum(clicks) > 0 then sum(spend):: numeric / sum(clicks)
	 			else 0
		      end, 2) as cpc,
		      
		---cpm--
		round(case
				when sum(impressions) > 0 then (sum(spend):: numeric * 1000 / sum(impressions))
				else 0
			  end, 2) as cpm,
		
		--romi--
		round(case
				when sum(spend) > 0 then ((sum(value):: numeric - sum(spend)) / sum(spend)) * 100
				else 0
			  end, 2) as romi
			 
	from all_ads_data
	group by date_trunc('month', ad_date) :: date,
			 utm_campaign_value			
)

select 
	ad_month,
	utm_campaign_value,
	total_cost,
	total_impressions,
	total_clicks,
	conversion_value,
	ctr,
	cpc,
	cpm,
	romi,
	
	-- cpm % değişimi--
	round(
		  (cpm - lag(cpm) over (partition by utm_campaign_value
		  						order by ad_month
		  	)) * 100 / nullif(lag(cpm) over(partition by utm_campaign_value
		  									order by ad_month),0
		  	), 2
		 ) as cpm_percent,
		  	

	-- ctr % değişimi--

	round(
		  (ctr - lag(ctr) over (partition by utm_campaign_value
		  						order by ad_month
		  	)) * 100 / nullif(lag(ctr) over(partition by utm_campaign_value
		  									order by ad_month),0
		  	), 2
		 ) as ctr_percent,
		 
	-- romi % değişimi--
		round(
		  (romi - lag(romi) over (partition by utm_campaign_value
		  						order by ad_month
		  	)) * 100 / nullif(lag(romi) over(partition by utm_campaign_value
		  									order by ad_month),0
		  	), 2
		 ) as romi_percent
		 
from monthly_data
order by ad_month desc;
		  	
		  	
























