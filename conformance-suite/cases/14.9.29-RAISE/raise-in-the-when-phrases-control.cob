*>--- conformance-case
*> id: raise-in-the-when-phrases-control
*> rules: [SR-14.9.29.3-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of
*> raise-in-perform-when
*> raise-in-perform-when-other
*> raise-in-perform-when-common:
*> the same program with the violation removed. The RAISE statement of imperative-statement-1 is allowed; the
*> WHEN phrase of its condition is executed, then the WHEN COMMON phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. RSWHEN-C.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM
        DISPLAY "STATEMENT-1"
        RAISE EXCEPTION EC-USER-A
    WHEN EC-USER-A
        DISPLAY "WHEN"
    WHEN OTHER
        DISPLAY "OTHER"
    WHEN COMMON
        DISPLAY "COMMON"
    END-PERFORM
    DISPLAY "END"
    STOP RUN.
