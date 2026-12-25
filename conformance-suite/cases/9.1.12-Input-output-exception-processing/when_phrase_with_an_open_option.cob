*>--- conformance-case
*> id: when_phrase_with_an_open_option
*> rules: [GR-9.1.12-1, GR-14.9.28.4-17]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-46]
*> source-format: free
*>---
*> §2023:9.1.12: the applicable exception processing statements are the "Statements in a WHEN phrase of an active
*> PERFORM statement where that WHEN phrase is specified with an exception-name, a file-name, or an open option as
*> specified in 14.9.28, PERFORM statement, General rule 17."
*> F is empty, so its first READ is the at end condition, which is not fatal. In each PERFORM the READ has no AT END
*> phrase. Checking of the condition is enabled by the TURN directive.
*>   A and C: the WHEN phrase names the mode F is open in, INPUT and then I-O. Its statements are executed and
*>     the USE procedure is not (§2023:14.9.28.4 GR17). "If the exception condition was nonfatal, execution continues
*>     with an implicit CONTINUE statement immediately following the statement in imperative-statement-1 in which the
*>     exception condition occurred" (§2023:14.9.28.4 GR20), so the DISPLAY after the READ is next.
*>   B: the WHEN phrase names another mode, OUTPUT. It does not apply, so item 2 does, the USE procedure of F, and its
*>     end goes on after the READ.
*> Fails if a WHEN phrase with an open option is never matched, or matches whatever the mode is.
>>TURN EC-I-O CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. WHENMODE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "whenmode.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
USE-P.
    DISPLAY "USE PROCEDURE " ST.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT F
    CLOSE F
    OPEN INPUT F
    PERFORM
        READ F
        DISPLAY "A AFTER THE READ"
    WHEN EXCEPTION INPUT
        DISPLAY "A WHEN INPUT " ST
    END-PERFORM
    CLOSE F
    OPEN INPUT F
    PERFORM
        READ F
        DISPLAY "B AFTER THE READ"
    WHEN EXCEPTION OUTPUT
        DISPLAY "B WHEN OUTPUT " ST
    END-PERFORM
    CLOSE F
    OPEN I-O F
    PERFORM
        READ F
        DISPLAY "C AFTER THE READ"
    WHEN EXCEPTION I-O
        DISPLAY "C WHEN I-O " ST
    END-PERFORM
    CLOSE F
    STOP RUN.
