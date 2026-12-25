*>--- conformance-case
*> id: raise-in-perform-when-common
*> rules: [SR-14.9.29.3-4]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: raise-in-the-when-phrases-control
*> source-format: free
*>---
*> §2023:14.9.29.3 SR4: "Within an exception-checking PERFORM statement, the RAISE statement shall not be
*> specified in any imperative statement other than imperative-statement-1." It stands in the imperative
*> statement of the WHEN COMMON phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. RSCOMMON.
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
        RAISE EXCEPTION EC-USER-B  *> <<
    END-PERFORM
    DISPLAY "END"
    STOP RUN.
