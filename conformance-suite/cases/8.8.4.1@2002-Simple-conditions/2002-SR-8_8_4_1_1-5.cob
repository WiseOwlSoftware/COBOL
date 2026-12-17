      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1-5
      *> rules: [2002-SR-8.8.4.1.1-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1 SR5 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(3) VALUE N"ABC".
       01 N2 PIC N(3) VALUE N"ABC".
       01 N3 PIC N(3) VALUE N"XYZ".
       PROCEDURE DIVISION.
           IF N1 = N2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF N1 = N3
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
