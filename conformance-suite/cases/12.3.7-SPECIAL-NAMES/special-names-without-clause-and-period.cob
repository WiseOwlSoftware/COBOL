*>--- conformance-case
*> id: special-names-without-clause-and-period
*> rules: [SR-12.3.7.3-31, 2014-SR-12.3.6.2-31, 2002-SR-12.2.6.2-27]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: special-names-without-clause-and-period-control
*> source-format: free
*>---
*> §2023:12.3.7.3 SR31 (§2014:12.3.6.2 SR31, §2002:12.2.6.2 SR27): "One of the separator periods may be omitted if none of the clauses in
*> the SPECIAL-NAMES paragraph is specified."
*> No clause is specified and both periods are omitted. The next header stands on the same line, so that line is the place whatever a
*> compiler finds there. A compiler that takes each of the two periods as optional by itself accepts the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ESNP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES DATA DIVISION. *> <<
WORKING-STORAGE SECTION.
01 X PIC X.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
