## Entry 4324 — 2026-12-03 09:41 PST — PB6739 filed: INTEGER of a 77-digit exact product falls to the 34-digit floor

Wave 20262305 B probed a wrong answer while deciding PB6257: `FUNCTION INTEGER (A * B * C)` returns a different value when an operand whose value is 1 is declared one digit wider, because `RenderWide` declines past `WideMaxDigits` and the call takes FloorDec (§2023:15.44.4 RV1). Filed as kb/Work PB6739 (wrong answer, silent).

