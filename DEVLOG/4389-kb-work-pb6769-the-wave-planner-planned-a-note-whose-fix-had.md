## Entry 4389 — 2026-12-04 22:35 PST — kb/Work PB6769: the wave planner planned a note whose fix had just merged

Wave 20262325 planned PB6755 from a checkout at b53a87e252, three minutes after pull request #2399 landed its fix on origin/main. The one implementer found the fix already present and returned DISCHARGED. PB6769 records the gap: the planner reads note status from the checkout, and its staleness check compares the checkout with the commit the supervisor adopted, not with origin/main.

