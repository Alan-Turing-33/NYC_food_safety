NYC Restaurant Health Inspection Analysis (2022 to 2025)
One-line pitch



Analysed 80,040 restaurant inspections across New York City's five boroughs to find which cuisines, neighborhoods and violation types drive food safety risk, and where the Department of Health should focus inspections and education.



Dataset and scope



NYC DOHMH restaurant inspection results, one row per violation.




288,888 raw rows, 277,908 kept after cleaning, 10,980 eliminated.




80,040 inspections, 26,364 restaurants, 3.04 inspections per restaurant.




Coverage complete from Q1 2022 to Q3 2025.




Tech stack



MySQL for ingestion, cleaning and analysis. Excel and Power BI for charts. All analysis is pure SQL.



What I built



Validated  CAMIS  as the restaurant key in both directions (one restaurant per ID, chains allowed).




Built an  inspection_id  from restaurant plus date, then verified it as the inspection grain.




Converted text dates with  STR_TO_DATE , cast  score  to  DECIMAL , added indexes on the join and group-by columns.




Mapped 89 raw cuisine descriptions to 25 cuisine types, then used restaurant names to recover unassigned rows (2,959 down to 2,061).




Joined the full NTA lookup to rank neighborhoods citywide.




Key findings



Violations per restaurant: Queens 11.25, Bronx 11.06, Brooklyn 10.50, Manhattan 9.91, Staten Island 9.75.




Grade distribution: Manhattan 88.8% A, Staten Island 88.1%, Brooklyn 87.3%, Queens 85.1%, Bronx 84.9%.




Cuisine matters more than borough: A-grade share runs from 67.5% (Indian) to 96.3% (Bar), a 29-point spread, against only 4 points across boroughs.




Top violations: 10F (non-food contact surfaces, 39,066) and 08A (vermin harborage, 26,460) are the two most common, and both are non-critical. That points to cleaning and maintenance education rather than enforcement.




Lowest average scores (best performers): Hamburgers 11.9, Hotdog 12.3, Bar 13.1, Coffee/Tea 14.9, Frozen Desserts 15.0. The best performers are the cuisines that do the least cooking, which suggests cooking intensity drives violations.




Neighborhood hotspots: Elmhurst-Maspeth 4.42 violations per inspection, North Corona 4.09, Flushing 4.07.




Consistent underperformer: Briarwood-Jamaica Hills averaged a score above 25 in all four years, the only neighborhood to do so.




Data quality findings



3,699 inspections (4.3%) carry a placeholder date of 1900 and were excluded.




2,515 inspections from 2015 to 2021 were excluded as incomplete coverage.




No NULLs in the key fields, no duplicate inspection keys.




Limitations



2025 Q4 is missing, so 2025 figures are partial.




2022 volume is 36% below 2024, so 2022 may also be partial.




Cuisine mapping involves judgment calls (for example, Chinese folded into Asian).




Violations per restaurant is confounded by inspection frequency, which ranges from 2.95 to 3.18 across boroughs.




Cuisine versus location is a suggestive comparison, not a causal finding.




Interview talking points



Catching that a neighborhood ranking built on a 15-row lookup table was circular, and fixing it with the full NTA lookup.




Finding 3,699 inspections with a 1900 placeholder date, which explained most of the eliminated rows.




Noticing that the best-scoring cuisines are the ones that barely cook, and what that implies for policy.




Choosing violations per inspection over violations per restaurant once inspection frequency turned out to vary by borough.




Links



Code and data:  https://github.com/Alan-Turing-33/NYC_food_safety


