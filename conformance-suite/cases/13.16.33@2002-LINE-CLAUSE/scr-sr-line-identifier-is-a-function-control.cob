*>--- conformance-case
*> id: scr-sr-line-identifier-is-a-function-control
*> rules: [2002-SR-13.16.33.2-12, 2014-SR-13.18.35.2-12, SR-13.18.35.3-12]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.33.2 SR12: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an elementary unsigned integer data item." The legal side: the LINE clause has a data item that
*> the working-storage section describes as PIC 9 and that holds 3. The DISPLAY is successful and the NOT ON EXCEPTION
*> phrase is executed. A compiler that refuses an identifier in the clause fails.
*> The later texts have the same rule: §2014:13.18.35.2 SR12, §2023:13.18.35.3 SR12.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRXFNL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9 VALUE 3.
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE WS-N COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY RESULT-GAP
    DISPLAY R1
    STOP RUN.
