*>--- conformance-case
*> id: 2002-GR-14_8_1_3-23
*> rules: [2002-GR-14.8.1.3-23, 2014-GR-14.9.1.3-23, GR-14.9.1.4-23]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-14_8_1_3-23.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR23: "the data item referenced in the CURSOR clause shall be updated during the execution of an
*> ACCEPT screen statement and prior to the execution of any imperative statement associated with any ON EXCEPTION or
*> NOT ON EXCEPTION clauses for that ACCEPT statement. It shall be updated to give the line and column position of
*> the cursor when the ACCEPT terminates." The item is on line 4 from column 6. The enter key after AB is pressed
*> with the cursor in column 8, and the NOT ON EXCEPTION phrase saves the item of the CURSOR clause. A compiler that
*> updates it after the phrase, or not at all, saves 000000. The standard input holds the keys of the operator; a
*> line end is the enter key.
*> The later texts have the same rule: §2014:14.9.1.3 GR23, §2023:14.9.1.4 GR23.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURUPD.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-SAVED PIC X(6) VALUE "??????".
01  WS-A PIC X(4) VALUE "????".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 4 COLUMN 6 PIC X(4) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO WS-SAVED
        NOT ON EXCEPTION MOVE WS-CUR-X TO WS-SAVED
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "IN THE PHRASE=" WS-SAVED DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "AFTER THE ACCEPT=" WS-CUR-X DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
