*>--- conformance-case
*> id: 2002-GR-14_8_1_3-16
*> rules: [2002-GR-14.8.1.3-16, 2002-GR-14.8.1.3-17, 2014-GR-14.9.1.3-16, GR-14.9.1.4-16, 2014-GR-14.9.1.3-17,
*>    GR-14.9.1.4-17, 2002-FMT-14.8.1.1, 2014-FMT-14.9.1.1, FMT-14.9.1.2, 2002-GR-14.8.1.3-15, 2014-GR-14.9.1.3-15,
*>    GR-14.9.1.4-15]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-14_8_1_3-16.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR16: "If the LINE phrase is not specified, the screen record starts on line 1." §2002:14.8.1.3
*> GR17: "If the COLUMN phrase is not specified, the screen record starts in column 1." The item is on line 2 and
*> column 3 of its record. The operator keys AB and the enter key in each of three ACCEPT statements, and the item of
*> the CURSOR clause then holds the column after AB. With COLUMN 11 alone the item is on line 2 of the screen from
*> column 13; with LINE 4 alone it is on line 5 from column 3; with neither it is on line 2 from column 3. A compiler
*> that starts the record elsewhere, at the cursor for example, shows another position. The standard input holds the
*> keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:14.9.1.3 GR16, §2023:14.9.1.4 GR16, §2014:14.9.1.3 GR17, §2023:14.9.1.4
*> GR17.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCSTART.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-A PIC X(4) VALUE "????".
01  P1 PIC X(6) VALUE "??????".
01  P2 PIC X(6) VALUE "??????".
01  P3 PIC X(6) VALUE "??????".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 3 PIC X(4) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 AT COLUMN 11 END-ACCEPT
    MOVE WS-CUR-X TO P1
    MOVE 0 TO WS-CUR
    ACCEPT S1 AT LINE 4 END-ACCEPT
    MOVE WS-CUR-X TO P2
    MOVE 0 TO WS-CUR
    ACCEPT S1 END-ACCEPT
    MOVE WS-CUR-X TO P3
    MOVE SPACES TO RESULT-LINE
    STRING "NO LINE PHRASE=" P1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO COLUMN PHRASE=" P2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEITHER PHRASE=" P3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
