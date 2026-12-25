*>--- conformance-case
*> id: date_functions_return_character_values
*> rules: [2014-RV-15.34-T1.2, 2014-RV-15.35-T1.1, RV-15.39.1-T1.1,
*>    RV-15.21.1-p2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> FORMATTED-DATE with an alphanumeric format and CURRENT-DATE are
*> alphanumeric functions, so their value can be reference-modified
*> (§2023:8.4.3.3.3 SR1); a numeric one cannot. FORMATTED-CURRENT-DATE
*> with a national format is a national function: it is the argument of
*> DISPLAY-OF, which takes a national one alone. Day 32 from 1601-01-01
*> is 1601-02-01. The two current dates agree unless midnight comes
*> between them, so they are taken again until they agree.
IDENTIFICATION DIVISION.
PROGRAM-ID. DATECHR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC X(8).
01 C PIC X(8).
01 TRIES PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY FUNCTION FORMATTED-DATE("YYYY-MM-DD" 32)
    DISPLAY FUNCTION FORMATTED-DATE("YYYY-MM-DD" 32) (5:4)
    MOVE "A" TO C
    MOVE "B" TO D
    PERFORM UNTIL C = D OR TRIES = 3
        MOVE FUNCTION CURRENT-DATE (1:8) TO C
        MOVE FUNCTION DISPLAY-OF(
            FUNCTION FORMATTED-CURRENT-DATE(N"YYYYMMDDThhmmss")) TO D
        ADD 1 TO TRIES
    END-PERFORM
    IF C = D DISPLAY "THE CURRENT DATE"
    ELSE DISPLAY "ANOTHER DATE " C " " D END-IF
    STOP RUN.
