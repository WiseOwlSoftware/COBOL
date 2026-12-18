      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_3_3-1
      *> rules: [2002-GR-8.3.1.2.3.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.3 GR1 (Boolean literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLSEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B1 PIC 1(4) VALUE B"0110".
       01  B2 PIC 1(3).
       PROCEDURE DIVISION.
           DISPLAY B1
           MOVE B"101" TO B2
           DISPLAY B2
           IF B2 = B"101"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
