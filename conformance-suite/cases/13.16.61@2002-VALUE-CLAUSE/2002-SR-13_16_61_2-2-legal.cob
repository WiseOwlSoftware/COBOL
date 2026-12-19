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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the test DISPLAYs unedited numeric items
      *> B-RESULT, E-SMALL and G-RESULT, whose display form 14.9.11.4
      *> GR1 leaves to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-SCALED  PIC 99PP VALUE 4500.
       01 B-EDITED  PIC ZZZ9.
       01 C-SIGNED  PIC S9V9 VALUE -1.5.
       01 D-EDITED  PIC -9.9.
       01 E-SMALL   PIC 999 VALUE 7.
       01 E-EDITED  PIC 999.9.
       01 F-FRACT   PIC VPP9 VALUE .009.
       01 G-EDITED  PIC 9.999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE B-EDITED = A-SCALED + 1
           DISPLAY B-EDITED
           MOVE C-SIGNED TO D-EDITED
           DISPLAY D-EDITED
           MOVE E-SMALL TO E-EDITED
           DISPLAY E-EDITED
           MOVE F-FRACT TO G-EDITED
           DISPLAY G-EDITED
           STOP RUN.
