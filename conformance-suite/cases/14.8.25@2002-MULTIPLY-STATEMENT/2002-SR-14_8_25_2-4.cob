      *>--- conformance-case
      *> id: 2002-SR-14_8_25_2-4
      *> rules: [2002-SR-14.8.25.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.25.2 SR4 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(10) VALUE 3.
       01 B PIC V9(15) VALUE .5.
       01 C PIC 9(16)V9 VALUE 0.
       01 E PIC 9.9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY A BY B GIVING C
           MOVE C TO E
           DISPLAY E
           STOP RUN.
