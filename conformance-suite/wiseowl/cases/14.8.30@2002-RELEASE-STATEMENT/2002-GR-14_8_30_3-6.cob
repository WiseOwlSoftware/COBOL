*>--- conformance-case
*> id: 2002-GR-14_8_30_3-6
*> rules: [2002-GR-14.8.30.3-6]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.30.3 GR6: "the content of the bytes that extend beyond the end of record-name-1 are undefined". WiseOwl
*> COBOL's determination (docs/CONFORMANCE.md D-WRT1): the bytes beyond the record are those of the record area, which
*> the record descriptions of the file share. RELEASE of the record of 5 characters sends 10, and the last 5 are those
*> the longer description put there. The row is ruled implementor-only (conformance-suite/implementor-only.json); this
*> test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. RELPAST.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SORT-FILE ASSIGN TO "SORTWK".
DATA DIVISION.
FILE SECTION.
SD  SORT-FILE RECORD CONTAINS 10 CHARACTERS.
01  SR-SHORT.
    05 SR-KEY PIC X(5).
01  SR-LONG PIC X(10).
WORKING-STORAGE SECTION.
01  WS-EOF PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-PARA.
    SORT SORT-FILE ON ASCENDING KEY SR-KEY
        INPUT PROCEDURE IS IN-PROC
        OUTPUT PROCEDURE IS OUT-PROC
    STOP RUN.
IN-PROC.
    MOVE "BBBBB12345" TO SR-LONG
    MOVE "BRAVO" TO SR-KEY
    RELEASE SR-SHORT
    MOVE "AAAAA67890" TO SR-LONG
    MOVE "ALPHA" TO SR-KEY
    RELEASE SR-SHORT.
OUT-PROC.
    PERFORM UNTIL WS-EOF = "Y"
        RETURN SORT-FILE
            AT END MOVE "Y" TO WS-EOF
            NOT AT END DISPLAY SR-LONG
        END-RETURN
    END-PERFORM.
