*>--- conformance-case
*> id: 2002-SR-13_15_2-8
*> rules: [2002-SR-13.15.2-8, 2014-SR-13.17.2-8, SR-13.17.3-8]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-SR-13_15_2-8.in
*> source-format: free
*>---
*> §2002:13.15.2 SR8: "If the FULL clause is specified, the JUSTIFIED clause shall not be specified." The legal side:
*> one entry has the FULL clause and no JUSTIFIED clause, the next the JUSTIFIED clause and no FULL clause. The enter
*> key ends the ACCEPT with no other key. The first item is full, as its clause asks, and gives its content back. The
*> second gets AB at its right end, since its entry is JUSTIFIED (§2002:13.16.30.3 GR2), and gives the five
*> characters to its TO item (§2002:14.8.1.3 GR13, GR22). A compiler that refuses one of the clauses alone does not
*> translate the program, and one that ignores JUSTIFIED gives AB and three spaces.
*> The later texts have the same rule: §2014:13.17.2 SR8, §2023:13.17.3 SR8.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. FULLSCR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-NAME PIC X(5) VALUE "HELLO".
01  WS-FROM PIC X(2) VALUE "AB".
01  WS-TO PIC X(5) VALUE "?????".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(5) USING WS-NAME FULL.
    05  LINE 2 COLUMN 1 PIC X(5) FROM WS-FROM TO WS-TO JUSTIFIED.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "FULL ALONE=" WS-NAME "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "JUSTIFIED ALONE=" WS-TO "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
