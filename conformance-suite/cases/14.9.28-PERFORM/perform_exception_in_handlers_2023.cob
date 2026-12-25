*>--- conformance-case
*> id: perform_exception_in_handlers_2023
*> rules: [GR-14.9.28.4-21, GR-14.9.28.4-17, FMT-14.9.28.2,
*>    GR-14.9.28.4-16, GR-14.9.28.4-18, GR-14.9.28.4-19]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.28.4 GR21: "Any exception conditions raised during the execution of imperative-statement-2,
*> imperative-statement-3, imperative-statement-4, or imperative-statement-5 will not cause transfer of control to any of these
*> imperative-statements. The results are as if these statements were specified in a format 2 PERFORM statement."
*> P1 divides by zero in the WHEN phrase of EC-USER-B (statement-2), in WHEN COMMON (statement-4) and in FINALLY
*> (statement-5), and has a WHEN phrase for EC-SIZE-ZERO-DIVIDE; P2 divides by zero in WHEN OTHER (statement-3). In a PERFORM of
*> format 2 the USE procedure of the condition is executed each time, and its RESUME goes on after the DIVIDE.
*> Checking is off after statement-1 (GR14) and no TURN directive may be written within the statement (§2023:7.3.25.3 SR5), so
*> the phrases perform DIVIDE-P, a paragraph of statements with checking on.
*> Fails if one of the four enters the WHEN phrase of the condition or WHEN OTHER, or does not execute the USE procedure.
IDENTIFICATION DIVISION.
PROGRAM-ID. PERFHAND23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Z PIC 9 VALUE 0.
01 Q PIC 9 VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
D-A SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
D-A-P.
    DISPLAY "USE".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    GO TO TEST-P.
    >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
DIVIDE-P.
    DIVIDE 1 BY Z GIVING Q.
    >>TURN EC-SIZE-ZERO-DIVIDE CHECKING OFF
TEST-P.
    PERFORM
        RAISE EXCEPTION EC-USER-B
    WHEN EC-SIZE-ZERO-DIVIDE
        DISPLAY "WHEN ZERO DIVIDE"
    WHEN EC-USER-B
        DISPLAY "WHEN B"
        PERFORM DIVIDE-P
        DISPLAY "WHEN B GOES ON"
    WHEN OTHER
        DISPLAY "WHEN OTHER"
    WHEN COMMON
        DISPLAY "COMMON"
        PERFORM DIVIDE-P
        DISPLAY "COMMON GOES ON"
    FINALLY
        DISPLAY "FINALLY"
        PERFORM DIVIDE-P
        DISPLAY "FINALLY GOES ON"
    END-PERFORM
    DISPLAY "P2"
    >>TURN EC-USER-B CHECKING ON
    PERFORM
        RAISE EXCEPTION EC-USER-B
    WHEN EC-SIZE-ZERO-DIVIDE
        DISPLAY "WHEN ZERO DIVIDE"
    WHEN OTHER
        DISPLAY "WHEN OTHER"
        PERFORM DIVIDE-P
        DISPLAY "WHEN OTHER GOES ON"
    END-PERFORM
    DISPLAY "END"
    STOP RUN.
