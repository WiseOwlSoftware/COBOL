      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-16
      *> rules: [2002-GR-14.8.1.3-16]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.3 GR16 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: How can a program show, in observable output with no
      *> interactive input, which screen line an ACCEPT screen-name
      *> without a LINE phrase starts on? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCLIN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN   PIC X(5) VALUE "ABCDE".
       01 WS-FLAG PIC 9 VALUE 0.
       01 RESULT-LINE PIC X(60).
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR.
          05 LINE 2 COLUMN 1 PIC X(5) USING WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               ACCEPT SCR
           END-IF
           MOVE SPACES TO RESULT-LINE
           STRING "WS-IN=" WS-IN DELIMITED BY SIZE
               INTO RESULT-LINE
           DISPLAY RESULT-GAP
           DISPLAY RESULT-LINE
           DISPLAY RESULT-GAP
           DISPLAY "DONE"
           STOP RUN.
