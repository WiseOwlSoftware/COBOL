## Entry 4375 — 2026-12-04 18:01 PST — PB6766 filed: MOD and REM past the wide form round to 34 digits

Account 1's round-2 review of PB6749 found that FUNCTION MOD (and REM) whose work passes 77 digits returns a
value rounded once to 34 digits: MOD (AP * AP * E, A * A2) stores zeros in a 31-digit receiver where the exact value's low
digits are 0000000099999899999999999000002 (§2023:15.64.4 RV1). Filed as kb/Work PB6766, a silent wrong answer, with the
repro and the fix (an exact MOD/REM body past the wide form).

