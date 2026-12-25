      *>--- conformance-case
      *> id: 2014-SR-13_18_43_2-5-legal
      *> rules: [2014-SR-13.18.43.2-5, 2002-SR-13.16.41.2-5,
      *>    SR-13.18.43.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.43.2 SR5 (RECORD clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 99 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "Q" USING L
           STOP RUN.
       END PROGRAM P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 20
           DEPENDING ON LK.
       01 F-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       LINKAGE SECTION.
       01 LK PIC 99.
       PROCEDURE DIVISION USING LK.
       MAIN-Q.
           OPEN OUTPUT F
           MOVE "ABCDEFGHIJKLMNOPQRST" TO F-REC
           WRITE F-REC
           CLOSE F
           MOVE 0 TO LK
           OPEN INPUT F
           READ F AT END CONTINUE END-READ
           CALL "R" USING LK
           CLOSE F
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC Z9.
       LINKAGE SECTION.
       01 X PIC 99.
       PROCEDURE DIVISION USING X.
       M.
           MOVE X TO E
           DISPLAY "LEN=" E
           GOBACK.
       END PROGRAM R.
       END PROGRAM Q.
