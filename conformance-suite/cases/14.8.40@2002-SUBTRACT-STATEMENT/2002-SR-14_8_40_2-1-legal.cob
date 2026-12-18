      *>--- conformance-case
      *> id: 2002-SR-14_8_40_2-1-legal
      *> rules: [2002-SR-14.8.40.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.40.2 SR1 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A           PIC 9(18) VALUE 5.
       01  B           PIC 9(18) VALUE 12.
       01  C           PIC 9V9(17) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT A FROM B GIVING C
           DISPLAY C
           STOP RUN.
