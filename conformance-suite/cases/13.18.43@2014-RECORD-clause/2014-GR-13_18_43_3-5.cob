      *>--- conformance-case
      *> id: 2014-GR-13_18_43_3-5
      *> rules: [2014-GR-13.18.43.3-5]
      *> accept: [2014]
      *> requires: [2014-A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:13.18.43.3 GR5 (RECORD clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "rmin.dat" ORGANIZATION SEQUENTIAL.
           SELECT F ASSIGN TO "rmin.dat" ORGANIZATION SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  GR PIC X DYNAMIC LENGTH.
       FD  F.
       01  FA.
           05 A1 PIC X(4).
           05 A2 PIC X DYNAMIC LENGTH LIMIT 5.
       01  FB PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT G.
           MOVE "ab" TO GR.
           WRITE GR.
           MOVE "abcd" TO GR.
           WRITE GR.
           MOVE "abcdefghi" TO GR.
           WRITE GR.
           MOVE "abcdefghijk" TO GR.
           WRITE GR.
           CLOSE G.
           OPEN INPUT F.
           PERFORM 4 TIMES
             READ F AT END DISPLAY "END" END-READ
             MOVE FUNCTION LENGTH(A2) TO N
             MOVE N TO N-E
             DISPLAY FS " " N-E
           END-PERFORM.
           CLOSE F.
           STOP RUN.
