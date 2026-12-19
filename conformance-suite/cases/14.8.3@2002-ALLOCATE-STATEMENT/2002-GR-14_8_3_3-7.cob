      *>--- conformance-case
      *> id: 2002-GR-14_8_3_3-7
      *> rules: [2002-GR-14.8.3.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.3.3 GR7 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Under GR7 the storage is set as if by INITIALIZE REC WITH
      *> FILLER ALL TO VALUE THEN TO DEFAULT, but the test DISPLAYs
      *> unedited numerics N, M and group REC, which holds them; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCINI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC BASED.
          05 G.
             10 A      PIC X(3) VALUE "ABC".
             10 FILLER PIC X(2) VALUE "ZZ".
             10 B      PIC X(2).
          05 N         PIC 9(3) VALUE 42.
          05 M         PIC 9(2).
       01 E            PIC -(3)9 VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ALLOCATE REC INITIALIZED.
           DISPLAY "[" G "]".
           DISPLAY "[" A "]".
           DISPLAY "[" B "]".
           MOVE N TO E.
           DISPLAY "[" E "]".
           MOVE M TO E.
           DISPLAY "[" E "]".
           STOP RUN.
