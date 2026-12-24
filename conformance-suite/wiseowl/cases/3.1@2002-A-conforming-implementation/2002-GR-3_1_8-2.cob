*>--- conformance-case
*> id: 2002-GR-3_1_8-2
*> rules: [2002-GR-3.1.8-2]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:3.1.8 GR2: "language elements defined in this International Standard for which different functionality is
*> implemented, where that language element is not required for conformance to this International Standard, and standard
*> support for that element is not claimed by the implementor;" WiseOwl COBOL's determination (docs/CONFORMANCE.md
*> 2002-DOC-B.3-10): the STANDARD-1 phrase of the RECORD DELIMITER clause is such an element: support is not claimed,
*> and the phrase is accepted, warned of (COBOL1778) and has no effect. The program names it for a file on disk, and the
*> records come back. The row is ruled implementor-only (conformance-suite/implementor-only.json); this test pins the
*> choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXTDIFF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "EXTDIFF.DAT"
        ORGANIZATION IS SEQUENTIAL
        RECORD DELIMITER IS STANDARD-1.
DATA DIVISION.
FILE SECTION.
FD  F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
    DEPENDING ON WS-LEN.
01  F-REC PIC X(20).
WORKING-STORAGE SECTION.
01  WS-LEN PIC 99.
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT F
    MOVE 3 TO WS-LEN MOVE "ABC" TO F-REC WRITE F-REC
    MOVE 5 TO WS-LEN MOVE "HELLO" TO F-REC WRITE F-REC
    CLOSE F
    OPEN INPUT F
    PERFORM 2 TIMES
        READ F AT END DISPLAY "NO RECORD" END-READ
        DISPLAY "[" F-REC (1:WS-LEN) "]"
    END-PERFORM
    CLOSE F
    STOP RUN.
