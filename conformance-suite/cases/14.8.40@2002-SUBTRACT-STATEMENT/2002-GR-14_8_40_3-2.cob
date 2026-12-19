      *>--- conformance-case
      *> id: 2002-GR-14_8_40_3-2
      *> rules: [2002-GR-14.8.40.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.40.3 GR2 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 5.
       01 B PIC 99 VALUE 4.
       01 C PIC 99 VALUE 20.
       01 R PIC 99 VALUE 0.
       01  R-E PIC Z9.
       01  C-E PIC Z9.
       01  A-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT 3 A B FROM C GIVING R
           MOVE R TO R-E
           DISPLAY R-E
           MOVE C TO C-E
           DISPLAY C-E
           SUBTRACT A FROM 50 GIVING R
           MOVE R TO R-E
           DISPLAY R-E
           SUBTRACT A B FROM C GIVING A
           MOVE A TO A-E
           DISPLAY A-E
           STOP RUN.
