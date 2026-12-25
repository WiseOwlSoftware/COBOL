      *>--- conformance-case
      *> id: 2002-GR-13_16_60_3-6
      *> rules: [2002-GR-13.16.60.3-6, 2014-GR-13.18.62.3-1,
      *>    2014-GR-13.18.62.3-6, 2002-GR-13.16.60.3-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.3 GR6 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-INPUT          PIC X(3).
       01  WS-OTHER          PIC X(3).
       01  WS-STAT-A         PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR FOR WS-INPUT.
       01  WS-STAT-B         PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR FOR WS-OTHER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO WS-INPUT
           MOVE "XYZ" TO WS-OTHER
           MOVE "Z" TO WS-STAT-A
           MOVE "Z" TO WS-STAT-B
           VALIDATE WS-INPUT
           DISPLAY "A=[" WS-STAT-A "]"
           DISPLAY "B=[" WS-STAT-B "]"
           VALIDATE WS-OTHER
           DISPLAY "C=[" WS-STAT-B "]"
           STOP RUN.
