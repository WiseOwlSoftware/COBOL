*>--- conformance-case
*> id: raise-nested-in-perform-when
*> rules: [SR-14.9.29.3-4]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: raise-nested-in-perform-when-control
*> source-format: free
*>---
*> §2023:14.9.29.3 SR4: "Within an exception-checking PERFORM statement, the RAISE statement shall not be specified in any
*> imperative statement other than imperative-statement-1." The marked RAISE statement stands in an IF statement of the
*> imperative statement of a WHEN phrase. Fails if only the statements directly in the WHEN phrase are checked.
IDENTIFICATION DIVISION.
PROGRAM-ID. RSNEST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM
        RAISE EXCEPTION EC-USER-A
    WHEN EC-USER-A
        IF N = 0
            RAISE EXCEPTION EC-USER-B *> <<
        END-IF
    END-PERFORM
    DISPLAY "END"
    STOP RUN.
