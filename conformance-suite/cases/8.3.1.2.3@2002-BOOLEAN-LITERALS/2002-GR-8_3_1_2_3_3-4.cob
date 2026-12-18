      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_3_3-4
      *> rules: [2002-GR-8.3.1.2.3.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.3 GR4 (Boolean literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BXTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B8  PIC 1(8).
       01 B64 PIC 1(64).
       PROCEDURE DIVISION.
           MOVE BX"A5" TO B8
           DISPLAY B8
           MOVE BX"0123456789ABCDEF" TO B64
           DISPLAY B64
           IF BX"E7" = B"11100111"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
