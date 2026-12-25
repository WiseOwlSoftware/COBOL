*>--- conformance-case
*> id: resume_in_the_when_phrase_only
*> rules: [SR-14.9.33.3-1]
*> accept: {from: 2023}
*> requires: [A.4.12]
*> source-format: free
*>---
*> The control of resume-in-the-body-of-an-exception-checking-perform and
*> resume-in-the-finally-phrase: RESUME stands in the WHEN phrases only
*> (§2023:14.9.33.3 SR1), the one that names a condition, WHEN OTHER and
*> WHEN COMMON, and CONTINUE at the two other places. Both ADD statements
*> are executed.
IDENTIFICATION DIVISION.
PROGRAM-ID. RESWHEN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM
        ADD 1 TO N
        CONTINUE
    WHEN EC-SIZE
        RESUME NEXT STATEMENT
    WHEN OTHER
        RESUME AT NEXT STATEMENT
    WHEN COMMON
        RESUME AT NEXT STATEMENT
    FINALLY
        ADD 1 TO N
        CONTINUE
    END-PERFORM
    IF N = 2 DISPLAY "BOTH ADDED" ELSE DISPLAY "WRONG" END-IF
    STOP RUN.
