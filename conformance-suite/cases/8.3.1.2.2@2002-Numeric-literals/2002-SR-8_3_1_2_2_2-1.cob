      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_2-1
      *> rules: [2002-SR-8.3.1.2.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.2.2 SR1 (Numeric literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(3).
       01 N2 PIC 9V9.
       PROCEDURE DIVISION.
           COMPUTE N1 = 1.5E2
           DISPLAY N1
           COMPUTE N2 = 25.0E-1
           DISPLAY N2
           STOP RUN.
