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