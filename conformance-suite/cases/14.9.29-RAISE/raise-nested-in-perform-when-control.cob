*>--- conformance-case
*> id: raise-nested-in-perform-when-control
*> rules: [SR-14.9.29.3-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of raise-nested-in-perform-when: a DISPLAY statement in the IF statement. The RAISE statement of
*> imperative-statement-1 is allowed; the WHEN phrase of its condition is executed.
IDENTIFICATION DIVISION.
PROGRAM-ID. RSNESTC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM
        RAISE EXCEPTION EC-USER-A
    WHEN EC-USER-A
        IF N = 0
            DISPLAY "WHEN"
        END-IF
    END-PERFORM
    DISPLAY "END"
    STOP RUN.
