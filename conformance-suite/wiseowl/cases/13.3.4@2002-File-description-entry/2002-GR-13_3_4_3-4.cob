*>--- conformance-case
*> id: 2002-GR-13_3_4_3-4
*> rules: [2002-GR-13.3.4.3-4, 2002-GR-13.16.12.3-1]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.3.4.3 GR4: "The report writer logical record structure of the file associated with file-name-1 is defined by
*> the implementor". §2002:13.16.12.3 GR1: "When the CODE clause is specified, literal-1 or identifier-1 is
*> automatically placed in the first characters of each logical record written to the report file for this report." How
*> a program can see those characters depends on that structure. WiseOwl COBOL's determination (docs/CONFORMANCE.md
*> 2002-DOC-B.1-126): the report file is a stream of characters in which a record starts at the start of a printed line
*> and a line advance is a line feed. The program reads the file of a report with CODE "AB" back byte by byte (/ a line
*> feed, ^ a form feed, . a space; a carriage return, which only some hosts write, is left out): AB stands first on each
*> printed line, before COLUMN 1. The row is ruled implementor-only (conformance-suite/implementor-only.json); this test
*> pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. RPTBYTES.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT-FILE ASSIGN TO "RPTBYTES.TXT".
    SELECT CHK ASSIGN TO "RPTBYTES.TXT".
DATA DIVISION.
FILE SECTION.
FD  RPT-FILE REPORT IS RPT.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01 WS-EOF PIC X.
01 WS-N PIC 999.
01 WS-LINE PIC X(200).
01 WS-NAME PIC X(5) VALUE "HELLO".
REPORT SECTION.
RD  RPT CODE "AB".
01  DTL TYPE DETAIL LINE PLUS 1.
    05 COLUMN 1 PIC X(5) SOURCE WS-NAME.
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT RPT-FILE
    INITIATE RPT
    GENERATE DTL
    MOVE "WORLD" TO WS-NAME
    GENERATE DTL
    TERMINATE RPT
    CLOSE RPT-FILE
    PERFORM DUMP-FILE
    STOP RUN.
DUMP-FILE.
    MOVE "N" TO WS-EOF MOVE 0 TO WS-N MOVE SPACES TO WS-LINE
    OPEN INPUT CHK
    PERFORM UNTIL WS-EOF = "Y"
        READ CHK
            AT END MOVE "Y" TO WS-EOF
            NOT AT END PERFORM TAKE-BYTE
        END-READ
    END-PERFORM
    CLOSE CHK
    DISPLAY "[" WS-LINE (1:WS-N) "]".
TAKE-BYTE.
    ADD 1 TO WS-N
    EVALUATE CHK-REC
        WHEN X"0A" MOVE "/" TO WS-LINE (WS-N:1)
        WHEN X"0D" SUBTRACT 1 FROM WS-N
        WHEN X"0C" MOVE "^" TO WS-LINE (WS-N:1)
        WHEN SPACE MOVE "." TO WS-LINE (WS-N:1)
        WHEN OTHER MOVE CHK-REC TO WS-LINE (WS-N:1)
    END-EVALUATE.
