*>--- conformance-case
*> id: perform_retains_checking_turned_off_within
*> rules: [GR-14.9.28.4-22]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.28.4 GR22: "If there is a TURN directive within the range of the PERFORM statement, the checking for that
*> TURN directive is retained."
*> Checking for EC-USER-B is on before the PERFORM statement, which the first RAISE shows. OFF-P, which
*> imperative-statement-1 performs, has the directive that turns it off, and the paragraph after the PERFORM statement
*> stands behind that directive. The second RAISE runs no USE procedure.
*> Fails if the end of the PERFORM statement brings back the checking that was on before it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PRFTRNOW.
PROCEDURE DIVISION.
DECLARATIVES.
D-B SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-B.
D-B-P.
    DISPLAY "USE EC-USER-B".
END DECLARATIVES.
MAIN-S SECTION.
>>TURN EC-USER-B CHECKING ON
MAIN-P.
    RAISE EXCEPTION EC-USER-B
    DISPLAY "BEFORE"
    PERFORM
        PERFORM OFF-P
    WHEN EC-USER-A
        DISPLAY "WHEN A: WRONG"
    END-PERFORM
    GO TO LAST-P.
OFF-P.
>>TURN EC-USER-B CHECKING OFF
    DISPLAY "WITHIN".
LAST-P.
    RAISE EXCEPTION EC-USER-B
    DISPLAY "AFTER"
    STOP RUN.
