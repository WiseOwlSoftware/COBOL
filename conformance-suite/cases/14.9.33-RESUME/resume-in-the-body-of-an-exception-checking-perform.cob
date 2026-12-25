*>--- conformance-case
*> id: resume-in-the-body-of-an-exception-checking-perform
*> rules: [SR-14.9.33.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: resume_in_the_when_phrase_only
*> requires: [A.4.12]
*> source-format: free
*>---
*> §2023:14.9.33.3 SR1: "The RESUME statement may be specified only in a
*> declarative or in an imperative statement in a WHEN phrase of an
*> exception-checking PERFORM statement."
*> The marked one stands in imperative-statement-1 of such a PERFORM.
*> Fails in a compiler that takes RESUME anywhere in the statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. RESBODY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM
        ADD 1 TO N
        RESUME NEXT STATEMENT *> <<
    WHEN EC-SIZE
        RESUME NEXT STATEMENT
    FINALLY
        ADD 1 TO N
        CONTINUE
    END-PERFORM
    IF N = 2 DISPLAY "BOTH ADDED" ELSE DISPLAY "WRONG" END-IF
    STOP RUN.
