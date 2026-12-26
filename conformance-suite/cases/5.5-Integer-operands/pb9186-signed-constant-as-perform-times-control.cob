*>--- conformance-case
*> id: pb9186-signed-constant-as-perform-times-control
*> rules: [SR-5.5-1, 2014-SR-5.5-1, 2002-SR-5.4-1, SR-13.10.3-2, 2014-SR-13.10.2-2, 2002-SR-13.9.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb9186-signed-constant-as-perform-times: literal-1 of K is 2, without a sign, so there are two rounds.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9186IC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 2.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM K TIMES
        DISPLAY "ROUND"
    END-PERFORM
    STOP RUN.
