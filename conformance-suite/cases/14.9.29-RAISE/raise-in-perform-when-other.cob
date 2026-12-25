*>--- conformance-case
*> id: raise-in-perform-when-other
*> rules: [SR-14.9.29.3-4]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: raise-in-the-when-phrases-control
*> source-format: free
*>---
*> §2023:14.9.29.3 SR4: "Within an exception-checking PERFORM statement, the RAISE statement shall not be
*> specified in any imperative statement other than imperative-statement-1." It stands in the imperative
*> statement of the WHEN OTHER phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. RSOTHER.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM
        DISPLAY "STATEMENT-1"
        RAISE EXCEPTION EC-USER-A
    WHEN EC-USER-A
        DISPLAY "WHEN"
    WHEN OTHER
        RAISE EXCEPTION EC-USER-B  *> <<
    WHEN COMMON
        DISPLAY "COMMON"
    END-PERFORM
    DISPLAY "END"
    STOP RUN.
