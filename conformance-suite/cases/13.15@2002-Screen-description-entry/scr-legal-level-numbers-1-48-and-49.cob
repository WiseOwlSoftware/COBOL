*>--- conformance-case
*> id: scr-legal-level-numbers-1-48-and-49
*> rules: [2002-SR-13.15.2-3, 2014-SR-13.17.2-3, SR-13.17.3-3, 2002-SR-13.16.31.2-6, 2014-SR-13.18.33.2-6,
*>    SR-13.18.33.3-6, 2002-SR-13.15.2-5, 2014-SR-13.17.2-5, SR-13.17.3-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-level-numbers-1-48-and-49.in
*> source-format: free
*>---
*> §2002:13.15.2 SR3, of a group screen item: "Level-number shall be a number from 1 through 48." §2002:13.16.31.2
*> SR6: "Screen description entries shall have level-numbers 1 through 49." The legal side: the two ends of each
*> range. S1 is a group of level 1 and S1-G a group of level 48; the item of S1-G is an elementary item of level 49,
*> and S2 is an elementary item of level 1. The second item of S1 is an elementary item of level 48.
*> The items hold spaces: in ACCEPT S1 the keys AB fill the item of level 49, whose AUTO clause moves the cursor on
*> (§2002:13.16.3.2 GR4), C goes to the item of level 48, and the enter key ends the statement; in ACCEPT S2 the key
*> D goes to the item of level 1. A compiler that ends a range before 48 or 49 does not translate the program, and
*> one that drops an entry with one of the level-numbers leaves its question marks.
*> §2002:13.15.2 SR5 (§2014:13.17.2 SR5, §2023:13.17.3 SR5) gives an elementary screen item the range 1 through 49:
*> S2 is one of level 1, and the item of S1-G one of level 49.
*> The later texts have the same rules: §2014:13.17.2 SR3, §2023:13.17.3 SR3; §2014:13.18.33.2 SR6, §2023:13.18.33.3
*> SR6.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGLVL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE "??".
01  WS-B PIC X(2) VALUE "??".
01  WS-C PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    48  S1-G.
        49  LINE 1 COLUMN 1 PIC X(2) TO WS-A AUTO.
    48  LINE 2 COLUMN 1 PIC X(2) TO WS-B.
01  S2 LINE 1 COLUMN 1 PIC X(2) TO WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    ACCEPT S2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "LEVEL 49 IN A GROUP OF LEVEL 48=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LEVEL 48, ELEMENTARY=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LEVEL 1, ELEMENTARY=" WS-C "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
