## Data profile: Montgomery County (of Maryland) warehouse and retail sales
Row count: 352419 
Column count: 9

| Column | What it means | Missing Values | MIN | MAX | Unique Values | Notes | 
| ------ | ------------- | -------------- | --- | --- | ------------- | ----- | 
| YEAR | Year of sales | 0 | 2017 | 2026 | 2017, 2018, 2019, 2020, 2026 | The data covers 2017 to 2020 and then jumps to 2026. Nothing for 2021 to 2025, so a forecast can't treat it as one continuous series | 
| MONTH | Month of sales | 0 | 1 | 12 | 1 to 12 | All months covered | 
| SUPPLIER | Name of Supplier | 217 | - | - | Several | - | 
| ITEM CODE | Numerical code, sometimes alphabets | 0 | - | - | Several | -  | 
| ITEM DESCRIPTION | Alcohol or liquor full name with ml of liquid | 0 | - | - | Several | -  | 
| ITEM TYPE | Type of alcohol or liquor | 1 | - | - | WINE, LIQUOR, BEER, KEGS, NON-ALCOHOL, DUNNAGE, STR-SUPPLIER, REF | Item types include things like DUNNAGE and REF, which look like packaging or refunds, not drinks. These need separating before ranking items  | 
| RETAIL SALES | Units sold by retailers to consumers | 7 | -6.49 | 2923 | Several | Some rows show negative retail and warehouse sales, probably returns or corrections. I'll check before deciding how to treat them  | 
| RETAIL TRANSFERS | Retail transfers | 0 | -38.49 | 1990.83 | Several | Inventory moved from one retail location to another retail location | 
| WAREHOUSE SALES | Units sold from wholesalers to retailers | 0 | -7800 | 18317 | Several | -7800 is too large, need to investigate it | 

