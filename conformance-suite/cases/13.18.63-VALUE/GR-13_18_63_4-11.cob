      *>--- conformance-case
      *> id: GR-13_18_63_4-11
      *> rules: [GR-13.18.63.4-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.4 GR11 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.63.4 GR11) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1.
           05  E   PIC X(3) OCCURS 3 TIMES
                   VALUE "A" "BB" "CCC" FROM (1).
       01  T2.
           05  N   PIC 9(3) OCCURS 3 TIMES
                   VALUE 5 42 FROM (1).
       01  T3.
           05  J   PIC X(3) JUSTIFIED RIGHT OCCURS 2 TIMES
                   VALUE "Z" FROM (1).
       01  N-E1 PIC ZZ9.
       01  N-E2 PIC ZZ9.
       01  N-E3 PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY "[" E (1) "][" E (2) "][" E (3) "]"
           MOVE N (1) TO N-E1
           MOVE N (2) TO N-E2
           MOVE N (3) TO N-E3
           DISPLAY N-E1 " " N-E2 " " N-E3
           DISPLAY "[" J (1) "][" J (2) "]"
           STOP RUN.
