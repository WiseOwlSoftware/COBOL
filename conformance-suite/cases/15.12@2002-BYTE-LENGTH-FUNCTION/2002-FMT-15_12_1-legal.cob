      *>--- conformance-case
      *> id: 2002-FMT-15_12_1-legal
      *> rules: [2002-FMT-15.12.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.12.1 (BYTE-LENGTH function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A5  PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION BYTE-LENGTH ( A5 ) =
              FUNCTION BYTE-LENGTH ( A5 )
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
