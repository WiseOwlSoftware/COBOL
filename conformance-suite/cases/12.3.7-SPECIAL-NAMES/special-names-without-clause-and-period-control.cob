*>--- conformance-case
*> id: special-names-without-clause-and-period-control
*> rules: [SR-12.3.7.3-31, 2014-SR-12.3.6.2-31, 2002-SR-12.2.6.2-27]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of special-names-without-clause-and-period: one of the two periods is written.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ESNPK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
