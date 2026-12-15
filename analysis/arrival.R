## Preliminaries
if (!require("pacman")) install.packages("pacman")
pacman::p_load(matrixStats, tidyverse, ggthemes, readxl, data.table, gdata, ipumsr)

setwd("C:/Users/CarolXu/OneDrive - Cato Institute/Desktop/MI incarceration rates")

# new extract 2006-2024. No residual method before 2008!
ddi_acs = read_ipums_ddi("data/input/usa_00053.xml")
acs = read_ipums_micro(ddi_acs)

acs = acs %>%
    rename_with(tolower)

## Incarceration rate by survey year x arrival year, all immigrants vs US-born (2006-2024) 
acs = acs %>%
  rename_with(tolower) %>%
  haven::zap_labels() %>%
  filter(between(age, 18, 54)) %>%
  mutate(nativity_census = if_else(bpl <= 120 | citizen == 1, "US-born", "Foreign-born"),
         incarc  = as.integer(gq == 3),
         yrimmig = na_if(yrimmig, 0))

imm_by_arrival = acs %>%
  filter(nativity_census == "Foreign-born", !is.na(yrimmig)) %>%
  group_by(year, yrimmig) %>%
  summarise(population   = sum(perwt),
            incarcerated = sum(perwt * incarc),
            .groups = "drop") %>%
  mutate(rate_pct = 100 * incarcerated / population,
         group = "All immigrants")

us_by_year = acs %>%
  filter(nativity_census == "US-born") %>%
  group_by(year) %>%
  summarise(population   = sum(perwt),
            incarcerated = sum(perwt * incarc),
            .groups = "drop") %>%
  mutate(rate_pct = 100 * incarcerated / population,
         group = "US-born", yrimmig = NA)

rates_arrival_long_2006_2024 = bind_rows(us_by_year, imm_by_arrival)

write_csv(rates_arrival_long_2006_2024, "results/rate_by_year_x_arrival_nativity_long_2006_2024.csv")
