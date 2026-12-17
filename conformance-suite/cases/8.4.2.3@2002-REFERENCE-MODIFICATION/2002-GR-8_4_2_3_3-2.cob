      *>--- conformance-case
      *> id: 2002-GR-8_4_2_3_3-2
      *> rules: [2002-GR-8.4.2.3.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.3.3 GR2 (Reference-modification). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5) VALUE 12345.
       01 E PIC ZZ9.99.
       01 A PIC X(3).
       PROCEDURE DIVISION.
           MOVE 12.5 TO E.
           DISPLAY N(2:3).
           DISPLAY E(2:4).
           MOVE N(4:) TO A.
           DISPLAY A "|".
           STOP RUN.
