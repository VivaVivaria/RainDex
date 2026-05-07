# RainDex

RainDex is a Nintendo 3DS field logger that helps assess whether rain gardens are draining properly and supporting pollinator habitat over time.

It is part of the Viva-Dex / Viva Vivaria digital ecology toolkit.

## Purpose

Rain gardens are designed to hold and absorb stormwater while supporting native plants and pollinators. RainDex helps collect structured field observations so those observations can later be exported as CSV, uploaded to BigQuery, joined with rainfall data, and used for site condition assessment.

## Workflow

1. Go out to the field
2. Record rain garden observations on the 3DS
3. Export the CSV
4. Upload the CSV to BigQuery
5. Join observations with rainfall data
6. Analyze site condition over time

## Field Data Collected

RainDex records:

- Site
- Plant
- Vegetation activity
- Moisture
- Drainage
- Ground cover
- Visible issue
- Pollinator activity
- Photo ID
- Notes
- Bloom window
- Plant type

## Assessment Categories

RainDex supports four practical assessment outputs:

1. Possible drainage issue
2. Normal rain garden behavior
3. Habitat success
4. Needs maintenance

## System Role

The 3DS app is the field evidence collector.

BigQuery is the analysis memory.

Rainfall data provides environmental context.

The final assessment helps managers understand whether a rain garden appears to be functioning properly over time.

## Status

v1.0 Field Ready
