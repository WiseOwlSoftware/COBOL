      *>--- conformance-case
      *> id: 2002-GR-14_5_1-p4
      *> rules: [2002-GR-14.5.1-p4, 2014-GR-14.6.1-p4,
      *>    2014-GR-14.6.2.1.2.2-p1, 2002-GR-14.5.2.1.2.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.1 p4 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Portability
      *> rule: never DISPLAY an unedited numeric item. EXT-CNT is PIC
      *> 9(2), whose DISPLAY form the 2002 text leaves to the
      *> implementor (14.9.11.4 GR1). MOVE it first; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-CNT PIC 9(2) EXTERNAL.
       01 OUT-X PIC X(2) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE 3 TO EXT-CNT
           CALL "SUBPROG"
           MOVE EXT-CNT TO OUT-X
           DISPLAY OUT-X
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-CNT PIC 9(2) EXTERNAL.
       PROCEDURE DIVISION.
           ADD 4 TO EXT-CNT
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
