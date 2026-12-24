      *>--- conformance-case
      *> id: SR-8_4_3_1_3-11
      *> rules: [SR-8.4.3.1.3-11, 2014-SR-8.4.2.1.2-11]
      *> accept: {from: 2014}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.1.3 SR11 (Identifier). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-A ASSIGN TO "LINQA.TXT".
           SELECT PRT-B ASSIGN TO "LINQB.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-A
           LINAGE IS 10 LINES.
       01  REC-A PIC X(20).
       FD  PRT-B
           LINAGE IS 20 LINES.
       01  REC-B PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9(4).
       01  WS-B PIC 9(4).
       01  WS-A-E PIC ZZZ9.
       01  WS-B-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-A PRT-B
           MOVE LINAGE-COUNTER OF PRT-A TO WS-A
           MOVE LINAGE-COUNTER IN PRT-B TO WS-B
           MOVE WS-A TO WS-A-E
           MOVE WS-B TO WS-B-E
           DISPLAY "A=" WS-A-E " B=" WS-B-E
           MOVE "LINE ONE" TO REC-A
           WRITE REC-A AFTER ADVANCING 3 LINES
           MOVE LINAGE-COUNTER OF PRT-A TO WS-A
           MOVE LINAGE-COUNTER IN PRT-B TO WS-B
           MOVE WS-A TO WS-A-E
           MOVE WS-B TO WS-B-E
           DISPLAY "A=" WS-A-E " B=" WS-B-E
           CLOSE PRT-A PRT-B
           STOP RUN.
