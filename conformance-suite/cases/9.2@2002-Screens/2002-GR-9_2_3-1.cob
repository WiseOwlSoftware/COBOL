*>--- conformance-case
*> id: 2002-GR-9_2_3-1
*> rules: [2002-GR-9.2.3-1, 2002-GR-9.2.3-p1, 2014-GR-9.2.3-1, GR-9.2.3-1, 2014-GR-9.2.3-p1, GR-9.2.3-p1,
*>    2002-GR-12.2.6.3-16, 2014-GR-12.3.6.3-16, GR-12.3.7.4-16]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-9_2_3-1.in
*> source-format: free
*>---
*> §2002:9.2.3 GR1: "Successful completion with normal termination. The input statement was successfully executed."
*> §2002:9.2.3 p1: the value is set "during the execution of an ACCEPT screen statement and prior to the execution of
*> any imperative statement associated with any ON EXCEPTION or NOT ON EXCEPTION clauses for that ACCEPT statement."
*> The status of a normal termination is 0000 (§2002:9.2.3 GRL2.1). The operator keys ABC and the enter key, and the
*> NOT ON EXCEPTION phrase saves the item of the CRT STATUS clause. A compiler that sets it after the phrase, or not
*> at all, saves the question marks. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:9.2.3 GR1, §2023:9.2.3 GR1, §2014:9.2.3 p1, §2023:9.2.3 p1.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRTNORM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-SAVED PIC X(4) VALUE "NONE".
01  WS-A PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO WS-SAVED
        NOT ON EXCEPTION MOVE WS-CRT TO WS-SAVED
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "CRT STATUS IN THE PHRASE=" WS-SAVED DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CRT STATUS AFTER THE ACCEPT=" WS-CRT DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
