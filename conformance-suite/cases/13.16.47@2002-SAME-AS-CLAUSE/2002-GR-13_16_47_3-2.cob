      *>--- conformance-case
      *> id: 2002-GR-13_16_47_3-2
      *> rules: [GR-13.18.49.4-2, 2002-GR-13.16.47.3-2,
      *>    2014-GR-13.18.49.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.47.3 GR2 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR2
      *> a): subject is a group whose subordinate elements have the same
      *> names, descriptions, and hierarchy; but DISPLAY LEN-OUT shows
      *> an unedited numeric PIC 99; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:13.18.49.4 GR2 a) and b): INNER has the items, names and
      *> hierarchy of REC-A one level lower. Fails if one is missing or
      *> shares REC-A's storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A.
          05 A-NAME PIC X(5).
          05 A-SUB.
             10 A-CODE PIC X(3).
       01 WRAP.
          05 W-TAG PIC X(2).
          05 INNER SAME AS REC-A.
       01 LEN-OUT PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ALPHA" TO A-NAME OF REC-A
           MOVE "042" TO A-CODE OF A-SUB OF REC-A
           MOVE "W:" TO W-TAG
           MOVE REC-A TO INNER
           DISPLAY WRAP
           MOVE "BRAVO" TO A-NAME OF INNER
           MOVE "007" TO A-CODE OF A-SUB OF INNER
           DISPLAY A-SUB OF INNER
           DISPLAY WRAP
           MOVE FUNCTION LENGTH(INNER) TO LEN-OUT
           DISPLAY LEN-OUT
           DISPLAY REC-A
           STOP RUN.
