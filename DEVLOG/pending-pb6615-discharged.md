## PB6615 discharged: INITIALIZE of an unsubscripted dynamic table element is already refused

PB6615 asked whether `INITIALIZE WS-ROW` over an `OCCURS DYNAMIC` element is an extension or a refusal. PB6598 adjudicated it (a refusal under §2023:8.4.2.3.3 SR5) and landed the fix at 2c72b2070c. Re-probe on this tree at `--std 2023`: COBOL2270, exit 65. The note is retired as a duplicate of PB6598; no code changed.
