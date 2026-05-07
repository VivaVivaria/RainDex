# RainDex CSV Schema

RainDex exports observations to `raindex_log.csv`.

## Columns

| Column | Description |
|---|---|
| site | Rain garden or field site name |
| date | Observation timestamp |
| plant | Selected plant or unknown plant |
| veg_activity | Plant activity or condition |
| moisture | Soil moisture condition |
| drainage | Surface water and drainage condition |
| ground_cover | Visible ground cover condition |
| issue | Visible issue or maintenance concern |
| pollinators | Pollinator activity observed |
| photo_id | Linked photo reference ID |
| notes | Short field note |
| bloom_window | Expected bloom period for selected plant |
| plant_type | Plant functional type |

## Analysis Use

This schema supports rainfall-context analysis in BigQuery.

Possible outputs include:

1. Possible drainage issue
2. Normal rain garden behavior
3. Habitat success
4. Needs maintenance
