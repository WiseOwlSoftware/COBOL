## Entry 4232 — 2026-12-01 06:26 PST — kb/Work PB6604: plan_wave dies when the census's BuildHost stops responding under gate load

Filed PB6604. A `plan_wave.py --cluster PB1754` run on 2026-12-01 failed with `CensusFailure`, because ArchCensus refused
when the Roslyn BuildHost stopped responding while two train gates ran on the same machine. The note names the sites and
three candidate root fixes.

