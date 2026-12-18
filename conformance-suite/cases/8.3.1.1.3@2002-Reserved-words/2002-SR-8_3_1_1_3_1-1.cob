      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3_1-1
      *> rules: [2002-SR-8.3.1.1.3.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.3.1 SR1 (Reserved words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 3.
       01 B PIC 99 VALUE 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF B IS GREATER THAN A
               DISPLAY "GT"
           ELSE
               DISPLAY "NOT GT"
           END-IF.
           IF B IS LESS THAN A
               DISPLAY "LT"
           ELSE
               DISPLAY "NOT LT"
           END-IF.
           STOP RUN.
