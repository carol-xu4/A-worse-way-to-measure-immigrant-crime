# Manhattan Institute's "Better Way to Measure Immigrant Crime" Is Worse

Code and methodlogy for the Cato at Liberty post by David J. Bier, Alex Nowrasteh, and Carol Xu (December 15, 2026): [Manhattan Institute's "Better Way to Measure Immigrant Crime" Is Worse](https://www.cato.org/blog/manhattan-institutes-better-way-measure-immigrant-crime-worse)

The post responds to the Manhattan Institute's report [A Better Way to Measure Immigrant Crime Rates](https://manhattan.institute/article/a-better-way-to-measure-immigrant-crime-rates) (Lilley and VerBruggen, December 3, 2026).

## Repository structure
| Folder | Contents |
|---|---|
| [`data-code/`](data-code/) | Cleaning scripts, including the residual method. Read the raw IPUMS extracts from `data/input/`, then write cleaned files to `data/output/` |
| [`analysis/illegals.R/`](analysis/illegals.R/) | Main analysis: MI replication, sample exclusions, corrected definitions, legal status, years of residence, and age |
| [`analysis/arrival.R/`](analysis/arrival.R/) | Arrival-cohort analysis: incarceration rates by survey year and year of arrival |
| `data/` | **Not included in this repository**  |

## Data
All data come from the American Community Survey (ACS) 1-year samples, downloaded from [IPUMS USA](https://usa.ipums.org/). The `data/` folder is excluded from the repository because of file size and IPUMS redistribution terms. To reproduce the analysis:

1. Create an IPUMS USA extract with the ACS 1-year samples and the variables used in the `select()` calls in `data-code/`.
   - Nativity analyses: 2006–2024
   - Legal status analyses: 2008–2024 (the first years with all the variables the residual method needs)
2. Save the extract files (`.dat` / `.xml`) in `data/input/`.
3. Run the scripts in `data-code/`. They write cleaned files to `data/output/`.
4. Run the scripts in `analysis/illegals/` and `analysis/arrival/`.

## Methodology

### Sample and incarceration
- **Ages:** 18–54, matching MI.
- **Incarceration:** residing in institutional group quarters (`gq == 3`). This includes prisons, jails, and ICE detention facilities. It also includes some non-correctional institutions; following MI and prior Cato research, we use it as the measure of incarceration.
- **Weights:** all counts and rates use person weights (`perwt`).

### Nativity definitions
- **Census definition (used for corrected estimates):** US-born includes people born in the 50 states and DC, people born in US territories (Puerto Rico, Guam, the US Virgin Islands, American Samoa, and the Northern Mariana Islands), and people born abroad to US citizen parents.
- **MI definition (used for replication):** the same, except that people born in US territories are counted as foreign-born.

### Replicating MI
- **MI's main sample:** men who arrived in the US at age 15 or younger (inclusive). People born abroad to US parents are filtered by arrival age as well, following MI.
- **All-arrival-age samples:** foreign-born people who have been in the US for one year or less are excluded, following MI.
- **Years:** 2006–2024 pooled for nativity estimates; 2008–2024 pooled for legal status estimates.
- **Benchmarks:** all US-born men and US-born non-Hispanic white men.
- **Estimates:** we report incarceration rates and raw (unadjusted) weighted odds ratios. MI's estimates come from logistic regressions with year, state, and single-year age fixed effects, which MI reports have little effect on the results.

### Corrected estimates
Each of MI's choices is reversed one at a time:
1. Including immigrants of all arrival ages
2. Including women
3. Counting territory-born people as US-born
4. Using recent years instead of pooling 2006–2024

Analyses by years of residence, age, and arrival cohort pool 2021–2024 for sample size. Years in the US = survey year − year of immigration. Where years in the US are grouped, they are top-coded at 30.

### Legal status: residual method
The ACS does not ask about legal status, so we estimate it with a residual method similar to MI's. Foreign-born people are coded as legal immigrants if they meet any of the conditions below; all remaining foreign-born people are coded as illegal immigrants.

- Naturalized citizen
- Arrived before 1982
- Receives Social Security, SSI, Medicare, or public assistance
- Has Medicaid, except in states and years where Medicaid or a state-funded equivalent covers immigrants without legal status (California, DC, Illinois, Washington, New York, Oregon, New Jersey, Connecticut, Rhode Island, Maine, Vermont, Massachusetts, and Utah, by age group and year)
- Veteran
- Works for the government or the armed forces
- Works in an occupation requiring a license or typical of temporary high-skilled visa holders (e.g., software developers, postsecondary teachers, registered nurses)
- Born in Cuba and arrived before 2017
- Household rules: spouses and children of legal immigrants or citizens are coded legal

Implementation notes:
- The residual method runs on the **full ACS population** before restricting to ages 18–54, so household rules can use every member of the household.
- **Undercount adjustment:** following DHS, the weights of people coded as illegal immigrants are multiplied by `1 + 0.13 × 0.925^(year − yrimmig)`, i.e., +13% at arrival, declining with years in the US. All other weights are unchanged. Because the incarcerated population is fully counted, the adjustment lowers the estimated illegal immigrant incarceration rate slightly.
- Occupation is coded with `occ2010` for consistency across years.

### Arrival cohorts
`analysis/arrival/` follows groups of immigrants by year of arrival across survey years, to separate the effect of time in the US from differences between cohorts:
- All immigrants vs. US-born: 2006–2024
- By legal status: 2008–2024

## Results

### 1. Who MI left out
Ages 18-54, 2008-2024, average per year. Foreign-born = MI's definition (incl. territory-born)
| | Foreign-born | % | Incarcerated foreign-born | % |
|---|---|---|---|---|
| Kept (men, arrived by 15) | 4,238,225 | 14.4% | 71,438 | 37.4% |
| Dropped: women | 14,572,787 | 49.6% | 13,365 | 7.0% |
| Dropped: men who arrived after 15 | 10,584,372 | 36.0% | 106,162 | 55.6% |
| **Total** | **29,395,384** | **100%** | **190,965** | **100%** |
- MI's main comparison covers 14% of immigrants ages 18-54
- Among men only: MI keeps 29% of foreign-born men, but 40% of incarcerated foreign-born men
- 72% of immigrants ages 18–54 arrived after age 15 (2006–2024, MI definition)

Territory-born men counted as immigrants (arrived by 15, men 18-54, 2008-2024)
| Birthplace | Per year | Incarceration rate | % of MI's immigrants | % of MI's incarcerated immigrants |
|---|---|---|---|---|
| Puerto Rico | 195,839 | 4.53% | 4.62% | 12.4% |
| Guam | 20,089 | 1.69% | 0.47% | 0.48% |
| US Virgin Islands | 11,219 | 4.98% | 0.27% | 0.78% |
| American Samoa | 6,006 | 5.31% | 0.14% | 0.45% |
| **All territories** | **233,153** | **4.33%** | **5.50%** | **14.1%** |
| *US-born men (comparison)* | | *2.56%* | | |

Non-Hispanic white benchmark: non-Hispanic whites were 62% of the US-born population ages 18–54 in 2024, so MI's white comparison excludes 38% of the US-born.

### 2. Replicating MI's Table 1
Men 18-54, 2008-2024 pooled, MI definitions. Cato = raw odds ratios (no controls)

**Arrived by 15 (MI's main sample)**
| Group | Rate | vs. US-born (Cato) | vs. US-born (MI) | vs. US-born whites (Cato) | vs. US-born whites (MI) |
|---|---|---|---|---|---|
| All immigrants | 1.69% | 0.65 | 0.65 | 1.19 | 1.25 |
| Legal | 1.39% | 0.54 | 0.52 | 0.98 | 0.98 |
| Illegal | 2.78% | 1.09 | 1.08 | 1.99 | 2.13 |
| US-born | 2.56% | 1 | 1 | | |
| US-born whites | 1.42% | | | 1 | 1 |

**All arrival ages**
| Group | Rate | vs. US-born (Cato) | vs. US-born (MI) | vs. US-born whites (Cato) | vs. US-born whites (MI) |
|---|---|---|---|---|---|
| All immigrants | 1.15% | 0.44 | 0.44 | 0.81 | 0.82 |
| Legal | 0.91% | 0.35 | 0.34 | 0.64 | 0.64 |
| Illegal | 1.63% | 0.63 | 0.60 | 1.15 | 1.14 |
| US-born | 2.55% | 1 | 1 | | |
| US-born whites | 1.42% | | | 1 | 1 |

- MI never reports rates or counts, only odds ratios
- Small differences from MI reflect raw vs. regression-adjusted odds ratios and minor differences in residual-method coding. Using the 2006–2024 nativity data (no legal status), the all-immigrant odds ratio is 0.67.

### 3. Correcting MI's definitions
Ages 18-54, 2006-2024 pooled. Rate ratio = foreign-born rate ÷ US-born rate

**Arrived by 15 (MI's main sample)**
| Definition | US-born rate | Foreign-born rate | Rate ratio |
|---|---|---|---|
| MI: men, territories = foreign-born | 2.56% | 1.73% | 0.67 |
| Men, territories = US-born | 2.57% | 1.57% | 0.61 |
| Men + women, territories = US-born | 1.47% | 0.87% | 0.60 |

**All arrival ages**
| Definition | US-born rate | Foreign-born rate | Rate ratio |
|---|---|---|---|
| MI: men, territories = foreign-born | 2.56% | 1.21% | 0.47 |
| Men, territories = US-born | 2.57% | 1.10% | 0.43 |
| Men + women, territories = US-born | 1.47% | 0.60% | 0.41 |

### 4. Pooling hides the trend
Rate ratio (foreign-born ÷ US-born). MI = men, territories = foreign-born; Corrected = men + women, territories = US-born

**Arrived by 15 (MI's main sample)**
| Definition | Pooled 2006-2024 | 2022-2024 | 2024 |
|---|---|---|---|
| MI | 0.67 | 0.54 | 0.58 |
| Corrected | 0.60 | 0.49 | 0.52 |

**All arrival ages**
| Definition | Pooled 2006-2024 | 2022-2024 | 2024 |
|---|---|---|---|
| MI | 0.47 | 0.40 | 0.43 |
| Corrected | 0.41 | 0.35 | 0.37 |

### 5. Correcting MI step by step (2024)
All immigrants vs. US-born, ages 18–54. Odds ratio = odds of incarceration, immigrants vs. US-born

| Step | Immigrant rate | US-born rate | Odds ratio | Immigrant odds lower by |
|---|---|---|---|---|
| MI: men, arrived by 15, territories = foreign-born, 2006–2024 pooled | 1.73% | 2.56% | 0.67 | 33% |
| Use 2024 only | 1.21% | 2.08% | 0.57 | 43% |
| Add women | 0.67% | 1.20% | 0.56 | 44% |
| Count territory-born as US-born | 0.62% | 1.20% | 0.51 | 49% |
| **Include all arrival ages (fully corrected)** | **0.44%** | **1.20%** | **0.37** | **63%** |
| Only immigrants with 5+ years in US | 0.44% | 1.20% | 0.36 | 64% |
| Only immigrants with 10+ years in US | 0.47% | 1.20% | 0.39 | 61% |
| Only immigrants with 15+ years in US | 0.51% | 1.20% | 0.42 | 58% |

Illegal immigrants (2008–2024 pooled for MI row; 2024 otherwise). Territory classification doesn't affect the illegal rows.
| Step | Illegal rate | US-born rate | Odds ratio |
|---|---|---|---|
| MI: men, arrived by 15, 2008–2024 pooled | 2.78% | 2.56% | 1.09 |
| Use 2024 only | 2.40% | 2.08% | 1.16 |
| Add women | 1.37% | 1.20% | 1.15 |
| **Include all arrival ages** | **0.82%** | **1.20%** | **0.69** |
| Only 5+ years in US | 0.87% | 1.20% | 0.73 |
| Only 10+ years in US | 1.00% | 1.20% | 0.83 |
| Only 15+ years in US | 1.06% | 1.20% | 0.89 |

### 6. Time in the US
Ages 18–54, men and women, all arrival ages, territory-born = US-born, 2021–2024 pooled

| Group | Incarceration rate |
|---|---|
| All immigrants | 0.437% |
| Illegal immigrants | 0.750% |
| Legal immigrants | 0.304% |
| US-born | 1.26% |
| US-born non-Hispanic white | 0.774% |

Immigrants with 30+ years in the US
| Group | Rate | Population per year | Share of group |
|---|---|---|---|
| All immigrants | 0.605% | ~4.6 million | 15.7% |
| Legal | 0.472% | ~4.0 million | 19.6% |
| Illegal | 1.59% | ~0.54 million | 6.3% |

- **Years in the US:** after year 0 (which includes ICE detention), the immigrant incarceration rate stays below the US-born rate, and below the US-born non-Hispanic white rate, at every length of residence. Most of the rise with years of residence comes from young arrivals growing up. Excluding immigrants who arrived before age 16 flattens it.
- **Age:** immigrants with 15+ years in the US have lower incarceration rates than the US-born at every age from 19 to 54.
- **Arrival cohorts:** following immigrants who arrived in 2003–2005 from 2006 onward, their incarceration rate does not rise with more time in the US. The same holds for other recent cohorts.

### 7. Illegal immigrants
- Illegal immigrants have a lower incarceration rate than the US-born overall, including long-term residents. Their rate exceeds the US-born rate only at 30+ years of residence, a small group (about 6% of illegal immigrants) made up largely of people who arrived before age 16 in 1994 or earlier.
- **Illegal immigrant cohorts (2008–2024):** illegal immigrants who arrived in the 1980s consistently have the highest incarceration rates, followed by those who arrived in the early 1990s and then the late 1990s. The 2005–2007 cohort does not rise toward the older cohorts' rates over time.
- Legalization of noncriminal illegal immigrants, much easier before 1996, likely also raises the measured incarceration rate of older illegal cohorts.