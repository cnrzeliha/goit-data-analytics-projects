--Görev 2--
select
  date(timestamp_micros(event_timestamp)) as event_date, 
  user_pseudo_id,
  (select value.int_value
          from e.event_params
          where key = 'ga_session_id') as session_id, 
  event_name, 
  geo.country, 
  device.category as device_category, 
  traffic_source.source as source, 
  traffic_source.medium as medium, 
  traffic_source.name as campaign 
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` e 
where _table_suffix between '20210101' and '20211231'
and event_name in ('session_start',
                   'view_item',
                   'add_to_cart',
                   'begin_checkout',
                   'add_shipping_info',
                   'add_payment_info',
                   'purchase')
order by event_date desc;

--Görev 3--
with
  cr_events as (
      select
        timestamp_micros(event_timestamp) as event_timestamp, 
        event_name,
        user_pseudo_id || cast ((
                                select value.int_value
                                from e.event_params
                                where key = 'ga_session_id')
            as string) as user_session_id, 
        traffic_source.source, 
        traffic_source.medium, 
        traffic_source.name as campaign 
      from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` e
      where _table_suffix between '20210101' and '20211231' 
      and event_name in(
                        'session_start',
                        'add_to_cart',
                        'begin_checkout',
                        'purchase')
  ), 
event_count as (
  select
    date(event_timestamp) as event_date,
    source,
    medium,
    campaign,
    count(distinct user_session_id) as user_sessions_count, 
    count(distinct
        case
          when event_name = 'add_to_cart' then user_session_id
          end) as added_to_cart_count, 
    count(distinct
        case
          when event_name = 'begin_checkout' then user_session_id
          end) as began_checkout_count, 
    count(distinct
        case
          when event_name = 'purchase' then user_session_id
          end) as purchased_count 
  from cr_events
  group by event_date,
           source,
           medium,
           campaign
)

select 
  event_date,
  source,
  medium,
  campaign,
  user_sessions_count,
  added_to_cart_count / user_sessions_count as visit_to_cart,
  began_checkout_count / user_sessions_count as visit_to_checkout,
  purchased_count / user_sessions_count as visit_to_purchase
from event_count
order by event_date

--Görev 4--

with session_starts as(
  select user_pseudo_id,
    (
      select value.int_value
      from unnest(event_params)
      where key='ga_session_id') as session_id, 
    regexp_extract((
      select value.string_value
      from unnest(event_params)
      where key= 'page_location'
      ),
       r'^https?://[^/]+([^?#]*)'
    ) as page_path 
  from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  where _table_suffix between '20200101' and '20201231' 
    and event_name = 'session_start' 
), 

purchases as (
  select distinct user_pseudo_id,
    ( select value.int_value
      from unnest(event_params)
      where key = 'ga_session_id'
    ) as session_id
  from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  where _table_suffix between '20200101' and '20201231' 
    and event_name = 'purchase' 
  )
select ss.page_path,
  count(distinct concat(
    ss.user_pseudo_id,
    '-',
    cast(ss.session_id as string)
  )) as sessions_count, 
  count(distinct case
    when p.user_pseudo_id is not null
    then concat(
      p.user_pseudo_id,
      '-',
      cast(p.session_id as string))
    end) as purchases_count, 
  round(
    count(distinct case
      when p.user_pseudo_id is not null
      then concat(
        p.user_pseudo_id,
        '-',
        cast(p.session_id as string))
      end)
      /
      count(distinct concat(
        ss.user_pseudo_id,
        '-',
        cast(ss.session_id as string)
      )),
      4
  ) as cr_to_purchase 
from session_starts ss
left join purchases p
  on ss.user_pseudo_id = p.user_pseudo_id 
  and ss.session_id = p.session_id
group by ss.page_path
order by sessions_count desc;

--Görev 5--

with session_data as (
  select
    user_pseudo_id,
    
    (
      select value.int_value
      from unnest(event_params)
      where key = 'ga_session_id'
    ) as session_id,
    
    cast(
      max(
        case
          when (
              select value.int_value
              from unnest(event_params)
              where key = 'session_engaged') = 1 then 1
              else 0
          end) as int64 
    ) as session_engaged,
   
    sum(
      coalesce(
        (
          select value.int_value
          from unnest(event_params)
          where key = 'engagement_time_msec'),
          0
      )
    ) as engagement_time_msec,
   
    max(
      case
        when event_name = 'purchase' then 1
        else 0
      end
    ) as purchase
  from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  group by user_pseudo_id,
  session_id
)

select
  corr(session_engaged, purchase) as engaged_purchase,
  corr(engagement_time_msec, purchase) as time_purchase
from session_data;

