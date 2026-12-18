      *>--- conformance-case
      *> id: 2002-GR-8_7_1-T1_4
      *> rules: [2002-GR-8.7.1-T1.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.1 Table 1 row 4 (Operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 84.
       01 B PIC 9(3) VALUE 4.
       01 C PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE C = A / B.
           DISPLAY C.
           COMPUTE C = 90 / 3.
           DISPLAY C.
           COMPUTE C = 100 / 5 / 2.
           DISPLAY C.
           STOP RUN.
