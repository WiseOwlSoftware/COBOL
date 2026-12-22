      *>--- conformance-case
      *> id: GR-13_18_43_4-18
      *> rules: [GR-13.18.43.4-18, 2014-SR-13.18.43.2-8,
      *>    2014-GR-13.18.43.3-18]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR18 (RECORD clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.43.4 GR18) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECSZDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD CONTAINS 10 TO 20 CHARACTERS.
       01 R-SHORT PIC X(10).
       01 R-LONG PIC X(20).
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(R-SHORT) TO N
           MOVE N TO N-E
           DISPLAY N-E
           MOVE FUNCTION LENGTH(R-LONG) TO N
           MOVE N TO N-E
           DISPLAY N-E
           OPEN OUTPUT F
           MOVE "SHORTREC10" TO R-SHORT
           WRITE R-SHORT
           MOVE "LONGRECORDTWENTYCHR!" TO R-LONG
           WRITE R-LONG
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "EOF1" END-READ
           DISPLAY R-SHORT
           READ F AT END DISPLAY "EOF2" END-READ
           DISPLAY R-LONG
           CLOSE F
           STOP RUN.
