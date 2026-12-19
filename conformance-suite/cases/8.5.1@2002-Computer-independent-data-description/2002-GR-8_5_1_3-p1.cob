      *>--- conformance-case
      *> id: 2002-GR-8_5_1_3-p1
      *> rules: [2002-GR-8.5.1.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.3 p1 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAT PIC N(3) VALUE N"ABC".
       01 WS-CNT PIC 99 VALUE 0.
       01  WS-CNT-E PIC Z9.
       PROCEDURE DIVISION.
           INSPECT WS-NAT TALLYING WS-CNT FOR CHARACTERS
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E
           IF WS-NAT(2:1) = N"B"
               DISPLAY "OK"
           ELSE
               DISPLAY "BAD"
           END-IF
           STOP RUN.
