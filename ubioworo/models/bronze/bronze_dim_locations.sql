   with  dim_location as (
   select 
  *
  from 
    {{source ('source', 'raw_locations')}})


select 
  location_id,
  city,
  region,
  country,
  initcap(region_zone) as region_zone
from 
  dim_location