      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-2-legal
      *> rules: [2002-SR-13.16.61.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR2 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-SCALED  PIC 99PP VALUE 4500.
       01 B-RESULT  PIC 9(4).
       01 C-SIGNED  PIC S9V9 VALUE -1.5.
       01 D-EDITED  PIC -9.9.
       01 E-SMALL   PIC 999 VALUE 7.
       01 F-FRACT   PIC VPP9 VALUE .009.
       01 G-RESULT  PIC 9V999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE B-RESULT = A-SCALED + 1
           DISPLAY B-RESULT
           MOVE C-SIGNED TO D-EDITED
           DISPLAY D-EDITED
           DISPLAY E-SMALL
           MOVE F-FRACT TO G-RESULT
           DISPLAY G-RESULT
           STOP RUN.
