# Manhattan Institute's "Better Way to Measure Immigrant Crime" Is Worse

Code and methodlogy for the Cato at Liberty post by David J. Bier, Alex Nowrasteh, and Carol Xu (December 15, 2026): [Manhattan Institute's "Better Way to Measure Immigrant Crime" Is Worse](https://www.cato.org/blog/manhattan-institutes-better-way-measure-immigrant-crime-worse)

The post responds to the Manhattan Institute's report [A Better Way to Measure Immigrant Crime Rates](https://manhattan.institute/article/a-better-way-to-measure-immigrant-crime-rates) (Lilley and VerBruggen, December 3, 2026).

## Repo structure
| Path | Contents |
|---|---|
| [`data-code/`](data-code/) | Cleaning scripts, including the residual method. Read the raw IPUMS extracts from `data/input/`, then write cleaned files to `data/output/` |
| [`analysis/illegals.R`](analysis/illegals.R) | MI replication, sample exclusions, corrected definitions, legal status, years of residence, and age |
| [`analysis/arrival.R`](analysis/arrival.R) | Arrival-cohort analysis: incarceration rates by survey year and year of arrival |
| [`results/`](results/) | Output tables (CSV) and figures (PNG) produced by the analysis scripts |
| `data/` | **Not included in this repository** |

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
The ACS does not ask about legal status, so we estimate it with a residual method similar to MI's. Legal status analyses start in 2008, the first ACS year with health insurance variables. The method is implemented in `data-code/`.

**Nativity.** People born in the US or a US territory (`bpl < 150`), born abroad to US citizen parents (`citizen == 1`), or coded by the Census as US-born (`citizen == 0`) are native-born citizens. All other foreign-born people (`citizen` 2 or 3) are immigrants.

**Legal immigrants.** An immigrant is coded as legal if any of the following apply:
- Naturalized citizen (`citizen == 2`)
- Arrived before 1982 (eligible for the 1986 amnesty)
- Receives Social Security (`incss`), Supplemental Security Income (`incsupp`), or public assistance income (`incwelfr`)
- Has Medicare (`hinscare`)
- Has Medicaid (`hinscaid`), **except** in states and years where Medicaid or a state-funded equivalent was available regardless of legal status:
  - California: children (2016), ages 19–25 (2020), ages 50+ (2022), all ages (2024)
  - DC: all ages, all years
  - Illinois: children (2006), ages 65+ (2020), ages 42+ (2022)
  - Washington: children (2007), all ages (2024)
  - New York: children (2014), ages 65+ (2024)
  - Oregon: children (2018), ages 19–25 and 55+ (2022), all ages (2023)
  - New Jersey: children (2023)
  - Connecticut: ages 12 and under (2023), ages 15 and under (2024)
  - Rhode Island, Vermont: children (2022)
  - Maine: under 21 (2022)
  - Massachusetts: children (2021)
  - Utah: children (2024)
- Veteran (`vetstat`)
- Federal, state, or local government employee, or in the armed forces (`classwkrd` 25–28)
- Works in an occupation that requires a license or lawful status, following Pew Research Center (2018): lawyers, police, physicians, registered nurses and other health care professionals, religious workers, athletes, artists and entertainers, and military (`occ2010`)
- Works in an occupation associated with temporary visa categories Pew names: postsecondary teachers (visiting scholars), computer occupations, and engineers (high-tech workers)
- Born in Cuba and arrived before 2017 (`bpld == 25000`)

**Household rules.** Using the indicators above:
- A married immigrant householder with a spouse present is coded legal if the spouse is a legal immigrant or a native-born citizen.
- An immigrant spouse, child, or grandchild of the householder is coded legal if the householder is a legal immigrant or a native-born citizen.

**Illegal immigrants.** All remaining immigrants are coded as illegal immigrants.

**Undercount adjustment.** Following DHS, the weights of people coded as illegal immigrants are multiplied by `1 + 0.13 × 0.925^(year − yrimmig)`, i.e., +13% at arrival, falling to about +6% after 10 years. All other weights are unchanged. Because the incarcerated population is fully counted, the adjustment slightly lowers the estimated illegal immigrant incarceration rate.

**Order of operations.** The residual method runs on the full ACS population, so household rules can use every household member. The sample is then restricted to ages 18–54.

**MI definition.** For replication, people born in US territories (`bpl` 100–120) are reclassified from native-born citizens to legal immigrants, matching MI's treatment of territory-born people as foreign-born.

Notes:
- The residual method runs on the **full ACS population** before restricting to ages 18–54, so household rules can use every member of the household.
- **Undercount adjustment:** following DHS, the weights of people coded as illegal immigrants are multiplied by `1 + 0.13 × 0.925^(year − yrimmig)`, i.e., +13% at arrival, declining with years in the US. All other weights are unchanged. Because the incarcerated population is fully counted, the adjustment lowers the estimated illegal immigrant incarceration rate slightly.
- Occupation is coded with `occ2010` for consistency across years.

### Arrival cohorts
`analysis/arrival/` follows groups of immigrants by year of arrival across survey years, to separate the effect of time in the US from differences between cohorts:
- All immigrants vs. US-born: 2006–2024
- By legal status: 2008–2024

