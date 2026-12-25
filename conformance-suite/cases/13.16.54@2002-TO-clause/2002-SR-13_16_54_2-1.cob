      *>--- conformance-case
      *> id: 2002-SR-13_16_54_2-1
      *> rules: [2002-SR-13.16.54.2-1, 2014-SR-13.18.56.2-1,
      *>    SR-13.18.56.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.54.2 SR1 (TO clause). An output test: the program
      *> must translate and run at 2002 where the implementor supports
      *> the screen facility, the optional module A.4.2, and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TOCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG    PIC X     VALUE "N".
       01 WS-SRC     PIC 9(3)  VALUE 42.
       01 WS-ED      PIC ZZZ9.
       01 WS-TXT     PIC X(5).
       01 RESULT-LINE PIC X(60).
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR.
          05 S-NUM LINE 1 COLUMN 1 PIC 9(3) TO WS-ED.
          05 S-TXT LINE 2 COLUMN 1 PIC X(5) TO WS-TXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               ACCEPT SCR
           END-IF
           MOVE WS-SRC TO WS-ED
           MOVE SPACES TO RESULT-LINE
           STRING "[" WS-ED "]" DELIMITED BY SIZE
               INTO RESULT-LINE
           DISPLAY RESULT-GAP
           DISPLAY RESULT-LINE
           MOVE "AB" TO WS-TXT
           MOVE SPACES TO RESULT-LINE
           STRING "[" WS-TXT "]" DELIMITED BY SIZE
               INTO RESULT-LINE
           DISPLAY RESULT-GAP
           DISPLAY RESULT-LINE
           STOP RUN.
