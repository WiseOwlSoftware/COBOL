      *>--- conformance-case
      *> id: 2002-GR-14_5_4-7
      *> rules: [2002-GR-14.5.4-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.4 GR7 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(8) VALUE "ABCDEFGH".
       01 N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           DISPLAY X(N:2)
           DISPLAY X(5:)
           MOVE "ZZ" TO X(2:2)
           DISPLAY X
           STOP RUN.
