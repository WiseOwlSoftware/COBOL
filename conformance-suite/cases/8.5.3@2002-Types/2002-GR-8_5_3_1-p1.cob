      *>--- conformance-case
      *> id: 2002-GR-8_5_3_1-p1
      *> rules: [2002-GR-8.5.3.1-p1, 2014-GR-8.5.3.1-p1,
      *>    2002-GR-8.5.3-p1, 2014-GR-8.5.3-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.3.1 p1 (Types). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: 13.16.55.2 SR5:
      *> 'No group item to which the subject of the entry is subordinate
      *> shall contain a GROUP-USAGE, SIGN, or USAGE clause.' G's SIGN
      *> clause is illegal; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WEAKTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-NUM TYPEDEF PIC S9(3) SIGN LEADING SEPARATE.
       01  G.
           05  N TYPE T-NUM.
       01  E PIC -(3)9.
       PROCEDURE DIVISION.
           MOVE "-012" TO G
           IF N IS NUMERIC
               DISPLAY "LEADING"
               MOVE N TO E
               DISPLAY E
           ELSE
               DISPLAY "NOT LEADING"
           END-IF
           MOVE "012-" TO G
           IF N IS NUMERIC
               DISPLAY "TRAILING"
           ELSE
               DISPLAY "NOT TRAILING"
           END-IF
           STOP RUN.
