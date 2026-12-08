with facebook_1 as (

    select
        f.ad_date,
        c.campaign_name,
        a.adset_name,
        f.spend,
        f.impressions,
        f.reach,
        f.clicks,
        f.leads,
        f.value
    from facebook_ads_basic_daily f
    left join facebook_adset a
        on f.adset_id = a.adset_id
    left join facebook_campaign c
        on f.campaign_id = c.campaign_id

),

marketing as (

    select
        ad_date,
        'Facebook Ads' as media_source,
        campaign_name,
        adset_name,
        spend,
        impressions,
        clicks,
        value
    from facebook_1

    union all

    select
        ad_date,
        'Google Ads' as media_source,
        campaign_name,
        adset_name,
        spend,
        impressions,
        clicks,
        value
    from google_ads_basic_daily

)

select
	ad_date,
    media_source,
    campaign_name,
    adset_name,
    sum(spend) as total_cost,
    sum(impressions) as total_impressions,
    sum(clicks) as total_clicks,
    sum(value) as total_conversion_value
from marketing
group by
    ad_date,
    media_source,
    campaign_name,
    adset_name
order by
    ad_date,
    media_source;
