## Entry 4208 — 2026-11-30 20:27 PST — PB6578 filed: review findings wait hours for a wave to plan their finisher

The owner: "we should not require 1-2 hours for each review and merge to main". Over 109 landings in 72 hours, DONE to
main had a median of 53 minutes and a p90 of 391. The tail is the review step: a FINDINGS verdict gets no finisher until
the next wave plans one (up to 35 hours waited), while the merge queue holds steady at about 18 minutes. PB6578 has the
review lane start the findings finisher itself, as it already does for a CONFLICT. It is filed in cluster PB6561 so the
campaign-only loop builds it first.

