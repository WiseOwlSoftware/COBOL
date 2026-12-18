      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1-1
      *> rules: [2002-GR-8.8.1.3.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.3.1 GR1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDARIT2.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9V9(5) VALUE 7.12345.
       01 D PIC 9V99 VALUE 0.
       PROCEDURE DIVISION.
           IF (A = 1)
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           COMPUTE D = B
           DISPLAY D
           STOP RUN.
