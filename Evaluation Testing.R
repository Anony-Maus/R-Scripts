library(readxl)
library(dplyr)
library(lubridate)

core_df = read_excel("C:/Users/aoo7788/OneDrive - Avista Corporation/Working/Misc/Eval Testing.xlsx") %>%


core_df = core_df %>%
  mutate(
    Time = hour(Time)
  )

get_prior_dates <- function(data, event_date, n_days = 3) {
  data %>%
  distinct(Date) %>%
  filter(Date < event_date) %>%
  arrange(Date) %>%
  slice_tail(n = n_days) %>%
  pull(Date)
}

event_dates = c(as.Date("1/4/2025", format = "%m/%d/%Y"), as.Date("1/9/2025", format = "%m/%d/%Y")) %>%
                sort(decreasing = FALSE)

prior_dates = event_dates - 1

event_1_dates = get_prior_dates(core_df, event_dates[1], 3)
event_2_dates = get_prior_dates(core_df, event_dates[2], 3)

event_2_dates

event_dates[2]

prior_dates

new_df = core_df %>%
        mutate(
          Event = case_when(
            Date <= event_dates[1] ~ "Event 1",
            Date <= event_dates[2] ~ "Event 2",
            TRUE ~ "Exempt"),
          ) %>%
        filter(
          Date %in% c(event_1_dates,event_2_dates))