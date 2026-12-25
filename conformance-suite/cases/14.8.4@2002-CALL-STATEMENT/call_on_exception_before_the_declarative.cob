*>--- conformance-case
*> id: call_on_exception_before_the_declarative
*> rules: [2002-GR-14.8.4.3-3, 2014-GR-14.9.4.3-3, GR-14.9.4.4-3]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2002:14.8.4.3 GR3g.1 (§2014:14.9.4.3 GR3g.1): "If the exception condition is any of the EC-PROGRAM exception conditions and an
*> ON OVERFLOW or ON EXCEPTION phrase is specified in the CALL statement, control is transferred to imperative-statement-1."
*> Then "control is transferred to the end of the CALL statement and the NOT ON EXCEPTION phrase, if specified, is ignored."
*> GR3g.2 gives the condition to a declarative where "neither an ON OVERFLOW nor an ON EXCEPTION phrase is specified".
*> §2023:14.9.4.4 GR3h says the same without ON OVERFLOW.
*> No program CEBDNONE exists. The checking for the condition is on and a declarative names it. The first CALL has the
*> ON EXCEPTION phrase: ON EXCEPTION, then AFTER 1. The second has none: the declarative runs.
*> Fails if the declarative runs for the first CALL, before imperative-statement-1 or in place of it.
>>TURN EC-PROGRAM-NOT-FOUND CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. CEBDMAIN.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-PROGRAM-NOT-FOUND.
H-P.
    DISPLAY "DECLARATIVE"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    CALL "CEBDNONE"
        ON EXCEPTION DISPLAY "ON EXCEPTION"
        NOT ON EXCEPTION DISPLAY "NOT ON EXCEPTION"
    END-CALL
    DISPLAY "AFTER 1"
    CALL "CEBDNONE"
    DISPLAY "AFTER 2"
    STOP RUN.
END PROGRAM CEBDMAIN.
