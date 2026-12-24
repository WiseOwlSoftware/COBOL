*>--- conformance-case
*> id: 2002-GR-13_16_32_3-8
*> rules: [2002-GR-13.16.32.3-8]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.32.3 GR8: "Each logical page is contiguous to the next with no additional spacing provided."
*> §2002:13.16.32.3 GR1: "There is not necessarily any relationship between the size of the logical page and the size of
*> a physical page", so the medium is the implementor's. WiseOwl COBOL's determination (docs/CONFORMANCE.md
*> 2002-DOC-B.3-21): the lines of the logical pages follow each other in the file as line feeds. The program writes
*> three lines on logical pages of a top margin of 1, a body of 2 and a bottom margin of 1, and reads the file back byte
*> by byte (/ a line feed, ^ a form feed, . a space; a carriage return, which only some hosts write, is left out):
*> between B, the last line of the first body, and C, the first of the second, stand the bottom margin and the top
*> margin and no more. The row is ruled implementor-only (conformance-suite/implementor-only.json); this test pins the
*> choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. LINBYTES.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT-FILE ASSIGN TO "LINBYTES.TXT" ORGANIZATION IS SEQUENTIAL.
    SELECT CHK ASSIGN TO "LINBYTES.TXT" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  PRT-FILE LINAGE IS 2 LINES LINES AT TOP 1 LINES AT BOTTOM 1.
01  PRT-REC PIC X.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01 WS-EOF PIC X.
01 WS-N PIC 999.
01 WS-LINE PIC X(200).
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT PRT-FILE
    MOVE "A" TO PRT-REC
    WRITE PRT-REC BEFORE ADVANCING 1 LINE
    MOVE "B" TO PRT-REC
    WRITE PRT-REC BEFORE ADVANCING 1 LINE
    MOVE "C" TO PRT-REC
    WRITE PRT-REC BEFORE ADVANCING 1 LINE
    CLOSE PRT-FILE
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
