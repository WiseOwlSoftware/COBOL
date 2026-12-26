*>--- conformance-case
*> id: alphabet-literals-control
*> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14, 2002-SR-12.2.6.2-14]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of the tests that write one refused literal in the clause: a literal of several characters without THROUGH and
*> ALSO, a range, and ordinal positions that are unsigned integers of the native set, the first of them 1.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12ALCT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS "XY" "A" THRU "D" 1 7 ALSO 8.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
