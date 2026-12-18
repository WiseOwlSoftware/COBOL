      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1-2
      *> rules: [2002-SR-8.8.4.1.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1 SR2 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC A(3) VALUE "ABC".
       01  A2 PIC A(5) VALUE "ABC".
       01  A3 PIC A(3) VALUE "ABD".
       PROCEDURE DIVISION.
           IF A1 = A2
               DISPLAY "A1=A2 EQ"
           ELSE
               DISPLAY "A1=A2 NE"
           END-IF
           IF A1 = A3
               DISPLAY "A1=A3 EQ"
           ELSE
               DISPLAY "A1=A3 NE"
           END-IF
           IF A2 NOT = A3
               DISPLAY "A2-A3 NOT EQUAL"
           ELSE
               DISPLAY "A2-A3 EQUAL"
           END-IF
           STOP RUN.
