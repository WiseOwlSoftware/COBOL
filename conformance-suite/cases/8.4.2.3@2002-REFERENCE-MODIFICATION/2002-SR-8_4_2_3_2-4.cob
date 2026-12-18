      *>--- conformance-case
      *> id: 2002-SR-8_4_2_3_2-4
      *> rules: [2002-SR-8.4.2.3.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.3.2 SR4 (Reference-modification). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMODEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(10) VALUE "ABCDEFGHIJ".
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           DISPLAY S(I + 1 : J * 2 - 1)
           DISPLAY S((I * 2) : (J - 1))
           DISPLAY S(J ** 2 - I : 10 / 5)
           STOP RUN.
