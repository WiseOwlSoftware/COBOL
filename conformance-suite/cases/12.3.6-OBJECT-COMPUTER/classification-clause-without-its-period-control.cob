*>--- conformance-case
*> id: classification-clause-without-its-period-control
*> rules: [SR-12.3.6.3-4, 2014-SR-12.3.5.2-4, 2002-SR-12.2.5.2-4]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> The control of classification-clause-without-its-period: the same program with the period.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ECLPK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
