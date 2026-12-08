select ad_date, 
	campaign_id, 
	sum(spend) as total_cost, 
	sum (impressions) as total_impressions, 
	sum(clicks) as total_clicks, 
	sum(value) as total_value,
	sum(spend) :: numeric /sum(clicks)  :: numeric  as CPC,
	(sum(spend):: numeric / sum (impressions):: numeric)*1000 as CPM,
	(sum(clicks):: numeric / sum (impressions):: numeric)*100 as CTR,
	((sum(value)::numeric -sum(spend):: numeric)/sum(spend)::numeric)*100 as ROMI
from facebook_ads_basic_daily
where clicks >0
group by ad_date, campaign_id
order by ad_date, campaign_id DESC;