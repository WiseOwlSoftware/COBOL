      *>--- conformance-case
      *> id: 2002-GR-14_5_7-p1
      *> rules: [2002-GR-14.5.7-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.7 p1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: ADD A TO A: A's
      *> prior content 5 is used (sending) and changed (receiving) to
      *> 10; MOVE A TO B leaves sending A at 10. But DISPLAY of unedited
      *> numeric A, B breaks portability; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNDS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 5.
       01 B PIC 99 VALUE 0.
       01 E PIC Z9.
       PROCEDURE DIVISION.
           ADD A TO A.
           MOVE A TO E.
           DISPLAY E.
           MOVE A TO B.
           MOVE A TO E.
           DISPLAY E.
           MOVE B TO E.
           DISPLAY E.
           STOP RUN.
